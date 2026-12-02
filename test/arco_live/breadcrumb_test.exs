defmodule ArcoLive.BreadcrumbTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.Breadcrumb

  test "renders an ordered navigation trail with native links and current page" do
    html =
      render_component(&Breadcrumb.breadcrumb/1,
        id: "pages",
        label: "Documentation breadcrumb",
        items: [
          %{label: "Home", href: "/", icon: "home"},
          %{label: "Components", href: "/components"},
          %{label: "Breadcrumb", patch: "/components/breadcrumb"}
        ]
      )

    assert html =~ ~r/<nav[^>]*aria-label="Documentation breadcrumb"/
    assert html =~ ~r/<ol class="ar-breadcrumb-list">/
    assert html =~ ~s(href="/")
    assert html =~ ~s(data-phx-link="patch")
    assert html =~ ~s(aria-current="page")
    assert html =~ ~s(phx-hook="ArcoLiveBreadcrumb")
    assert html =~ ~s(--ar-breadcrumb-separator: &quot;/&quot;)
  end

  test "keeps the current page as a link when no destination is supplied" do
    html =
      render_component(&Breadcrumb.breadcrumb/1,
        id: "current",
        items: [%{label: "Home"}, %{label: "Current"}]
      )

    assert html =~ ~r/<a href=""[^>]*aria-current="page"/
    assert html =~ ~s(<span class="ar-breadcrumb-item")
  end

  test "renders custom text and decorative icon separators" do
    text =
      render_component(&Breadcrumb.breadcrumb/1,
        id: "text",
        separator: "›",
        items: items()
      )

    assert text =~ ~s(--ar-breadcrumb-separator: &quot;›&quot;)

    icon =
      render_component(&Breadcrumb.breadcrumb/1,
        id: "icon",
        items: items(),
        separator_icon: text_slot(:separator_icon, "Next")
      )

    assert icon =~ ~s(class="ar-breadcrumb-separator-icon")
    assert icon =~ ~s(aria-hidden="true")
    assert icon =~ "Next"
  end

  test "collapses long trails and puts hidden links into a reused Menu" do
    html =
      render_component(&Breadcrumb.breadcrumb/1,
        id: "long",
        max_count: 3,
        more_label: "More pages",
        on_select: "select",
        items: long_items()
      )

    assert html =~ ~s(data-key="__breadcrumb_ellipsis__")
    assert html =~ ~s(aria-label="More pages")
    assert html =~ ~s(aria-controls="long-item-0-ellipsis-menu")
    assert html =~ ~s(id="long-item-0-ellipsis-menu")
    assert html =~ ~s(phx-hook="ArcoLiveMenu")
    assert html =~ ~s(href="/components")
    assert html =~ ~s(href="/guides")
    assert html =~ ~s(href="/news")
    assert length(Regex.scan(~r/data-part="link"/, html)) == 3
    assert length(Regex.scan(~r/data-part="item"/, html)) == 2
  end

  test "renders sibling menus without nesting the toggle inside a link" do
    html =
      render_component(&Breadcrumb.breadcrumb/1,
        id: "siblings",
        items: [
          %{label: "Home", href: "/"},
          %{
            label: "Components",
            href: "/components",
            children: [
              %{label: "Guides", href: "/guides"},
              %{label: "Patterns", href: "/patterns"}
            ]
          },
          %{label: "Current"}
        ],
        on_open_change: "open"
      )

    assert html =~ ~s(aria-label="Components 的同级页面")
    assert html =~ ~s(data-on-open-change="open")
    assert html =~ ~s(href="/guides")
    assert html =~ ~s(href="/patterns")
    assert html =~ ~s(data-part="trigger")
    assert html =~ ~s(data-part="menu" hidden)
  end

  test "supports Arco route field aliases and string-keyed maps" do
    html =
      render_component(&Breadcrumb.breadcrumb/1,
        id: "aliases",
        items: [
          %{"breadcrumb_name" => "Home", "href" => "/"},
          %{"breadcrumb_name" => "Current"}
        ]
      )

    assert html =~ "Home"
    assert html =~ "Current"
  end

  test "forwards classes, styles, and global attributes" do
    html =
      render_component(&Breadcrumb.breadcrumb/1,
        id: "custom",
        items: items(),
        class: "custom-breadcrumb",
        style: "font-size:12px",
        "data-test": "breadcrumb"
      )

    assert html =~ ~s(class="ar-breadcrumb custom-breadcrumb")
    assert html =~ "font-size:12px"
    assert html =~ ~s(data-test="breadcrumb")
  end

  test "rejects invalid max_count" do
    assert_raise ArgumentError, ~r/max_count must be a positive integer/, fn ->
      render_component(&Breadcrumb.breadcrumb/1, id: "invalid", items: items(), max_count: 0)
    end
  end

  defp items do
    [%{label: "Home", href: "/"}, %{label: "Current"}]
  end

  defp long_items do
    [
      %{label: "Home", href: "/"},
      %{label: "Components", href: "/components"},
      %{label: "Guides", href: "/guides"},
      %{label: "Patterns", href: "/patterns"},
      %{label: "News", href: "/news"}
    ]
  end

  defp text_slot(name, content) do
    [%{__slot__: name, inner_block: fn _, _ -> content end}]
  end
end
