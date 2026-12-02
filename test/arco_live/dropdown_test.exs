defmodule ArcoLive.DropdownTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.Dropdown

  test "renders a Button trigger and a reused Menu with native links" do
    html =
      render_component(&Dropdown.dropdown/1,
        id: "actions",
        label: "Actions",
        items: items(),
        on_select: "select",
        on_open_change: "open"
      )

    assert html =~ ~s(class="ar-button ar-dropdown-trigger")
    assert html =~ ~s(aria-haspopup="menu")
    assert html =~ ~s(aria-controls="actions-menu")
    assert html =~ ~s(aria-expanded="false")
    assert html =~ ~s(data-part="positioner" data-placement="bl" hidden)
    assert html =~ ~s(phx-hook="ArcoLiveMenu")
    assert html =~ ~s(phx-hook="ArcoLiveDropdown")
    assert html =~ ~s(href="/edit")
    assert html =~ ~s(data-on-open-change="open")
  end

  test "supports default and controlled open states" do
    default =
      render_component(&Dropdown.dropdown/1, id: "default", items: items(), default_open: true)

    assert default =~ ~s(data-open="true")
    assert default =~ ~s(data-state="open")

    controlled =
      render_component(&Dropdown.dropdown/1, id: "controlled", items: items(), open: false)

    assert controlled =~ ~s(data-open="false")
    assert controlled =~ ~s(data-state="closed")
  end

  test "supports every public trigger and placement" do
    for trigger <- Dropdown.dropdown_triggers() do
      assert render_component(&Dropdown.dropdown/1, id: "dropdown", items: [], trigger: trigger) =~
               ~s(data-trigger="#{trigger}")
    end

    for placement <- Dropdown.dropdown_placements() do
      assert render_component(&Dropdown.dropdown/1,
               id: "dropdown",
               items: [],
               placement: placement
             ) =~
               ~s(data-placement="#{placement}")
    end
  end

  test "renders icon-only trigger, custom content, icon, and footer" do
    html =
      render_component(&Dropdown.dropdown/1,
        id: "custom",
        label: "More actions",
        icon_only: true,
        show_arrow: false,
        items: items(),
        trigger_content: text_slot(:trigger_content, "Custom trigger"),
        trigger_icon: text_slot(:trigger_icon, "Icon"),
        footer: text_slot(:footer, "Footer action")
      )

    assert html =~ ~s(aria-label="More actions")
    assert html =~ ~s(data-icon-only)
    assert html =~ "Icon"
    assert html =~ "Footer action"
    refute html =~ ~s(class="ar-dropdown-arrow")
    refute html =~ "Custom trigger"
  end

  test "renders custom content for a non-icon-only trigger" do
    html =
      render_component(&Dropdown.dropdown/1,
        id: "custom-content",
        items: items(),
        trigger_content: text_slot(:trigger_content, "Custom trigger")
      )

    assert html =~ "Custom trigger"
    refute html =~ ~s(data-icon-only)
  end

  test "supports dark menu and disabled trigger" do
    for theme <- Dropdown.dropdown_themes() do
      assert render_component(&Dropdown.dropdown/1, id: "theme", items: [], theme: theme) =~
               ~s(data-theme="#{theme}")
    end

    html = render_component(&Dropdown.dropdown/1, id: "disabled", items: items(), disabled: true)
    assert html =~ ~s(data-disabled)
    assert html =~ ~s(disabled)
  end

  test "forwards variant, size, close policy, class, style, and global attributes" do
    html =
      render_component(&Dropdown.dropdown/1,
        id: "custom",
        items: items(),
        variant: "primary",
        size: "small",
        close_on_select: false,
        class: "custom-dropdown",
        style: "margin:0",
        "data-test": "dropdown"
      )

    assert html =~ ~s(data-variant="primary")
    assert html =~ ~s(data-size="small")
    assert html =~ ~s(data-close-on-select="false")
    assert html =~ ~s(class="ar-dropdown custom-dropdown")
    assert html =~ "margin:0"
    assert html =~ ~s(data-test="dropdown")
  end

  defp items do
    [
      %{key: "edit", label: "Edit", href: "/edit", icon: "edit"},
      %{type: "separator", key: "separator"},
      %{key: "delete", label: "Delete", disabled: true}
    ]
  end

  defp text_slot(name, content) do
    [%{__slot__: name, inner_block: fn _, _ -> content end}]
  end
end
