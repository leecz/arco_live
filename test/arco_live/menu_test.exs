defmodule ArcoLive.MenuTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.Menu

  test "renders semantic vertical menu with icons, selection, and open submenus" do
    html =
      render_component(&Menu.menu/1,
        id: "main",
        label: "Main navigation",
        items: items(),
        default_selected_keys: ["guides"],
        default_open_keys: ["workspace"]
      )

    assert html =~ ~r/<nav[^>]*aria-label="Main navigation"/
    assert html =~ ~s(phx-hook="ArcoLiveMenu")
    assert html =~ ~s(role="menu")
    assert html =~ ~s(role="menuitem")
    assert html =~ ~s(aria-current="true")
    assert html =~ ~s(aria-expanded="true")
    assert html =~ ~s(aria-controls="main-item-1-submenu")
    assert html =~ ~s(id="main-item-1-submenu")
    assert html =~ "Guides"
    assert html =~ ~s(data-selected-keys="guides")
    refute html =~ ~s(id="main-item-1-submenu" hidden)
  end

  test "renders groups, separators, native links, and disabled commands" do
    html =
      render_component(&Menu.menu/1,
        id: "links",
        items: [
          %{key: "home", label: "Home", href: "/home"},
          %{type: "separator", key: "after-home"},
          %{
            type: "group",
            key: "group",
            label: "Workspace",
            children: [
              %{key: "settings", label: "Settings", navigate: "/settings"},
              %{key: "disabled", label: "Disabled", disabled: true}
            ]
          }
        ]
      )

    assert html =~ ~s(href="/home")
    assert html =~ ~s(href="/settings" data-phx-link="redirect")
    assert html =~ ~s(role="group")
    assert html =~ ~s(class="ar-menu-separator")
    assert html =~ ~s(disabled)
    refute html =~ ~s(<a id="links-item-2-1-control")
  end

  test "supports horizontal, dark, collapsed, accordion, and auto-open states" do
    for mode <- Menu.menu_modes() do
      assert render_component(&Menu.menu/1, id: "menu", mode: mode, items: items()) =~
               ~s(data-mode="#{mode}")
    end

    for theme <- Menu.menu_themes() do
      assert render_component(&Menu.menu/1, id: "menu", theme: theme, items: []) =~
               ~s(data-theme="#{theme}")
    end

    html =
      render_component(&Menu.menu/1,
        id: "collapsed",
        items: items(),
        collapse: true,
        show_collapse_button: true,
        accordion: true,
        on_collapse_change: "collapse"
      )

    assert html =~ ~s(data-collapsed="true")
    assert html =~ ~s(data-accordion="true")
    assert html =~ ~s(aria-label="展开菜单")
    assert html =~ ~s(data-on-collapse-change)

    auto_open = render_component(&Menu.menu/1, id: "open", items: items(), auto_open: true)
    assert auto_open =~ ~s(data-open-keys="workspace")
  end

  test "encodes key paths and exposes event configuration" do
    html =
      render_component(&Menu.menu/1,
        id: "events",
        items: items(),
        selected_keys: ["guides"],
        on_select: "select",
        on_open_change: "open",
        on_collapse_change: "collapse",
        show_collapse_button: true,
        class: "custom-menu",
        style: "max-width:16rem",
        "data-test": "menu"
      )

    assert html =~ ~s(data-key-path="workspace,guides")
    assert html =~ ~s(data-on-select="select")
    assert html =~ ~s(data-on-open-change="open")
    assert html =~ ~s(data-on-collapse-change="collapse")
    assert html =~ ~s(class="ar-menu custom-menu")
    assert html =~ ~s(style="max-width:16rem")
    assert html =~ ~s(data-test="menu")
  end

  test "supports string-keyed item maps" do
    html =
      render_component(&Menu.menu/1,
        id: "strings",
        items: [%{"key" => "home", "label" => "Home", "icon" => "home"}]
      )

    assert html =~ "Home"
    assert html =~ ~s(data-key="home")
  end

  test "rejects duplicate keys" do
    assert_raise ArgumentError, "ArcoLive.Menu item keys must be unique", fn ->
      render_component(&Menu.menu/1,
        id: "duplicates",
        items: [%{key: "same", label: "One"}, %{key: "same", label: "Two"}]
      )
    end
  end

  defp items do
    [
      %{key: "home", label: "Home", icon: "home"},
      %{
        key: "workspace",
        label: "Workspace",
        icon: "folder",
        children: [
          %{key: "guides", label: "Guides", icon: "file"},
          %{key: "disabled", label: "Disabled", disabled: true}
        ]
      }
    ]
  end
end
