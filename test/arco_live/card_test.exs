defmodule ArcoLive.CardTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.Card

  test "renders an article with a real heading, body, and header extra" do
    html =
      render_component(&Card.card/1,
        id: "overview",
        title: "Arco Card",
        extra: "More",
        hoverable: true,
        inner_block: text_slot(:inner_block, "Card body")
      )

    assert html =~ ~r/<article[^>]*id="overview"/
    assert html =~ ~s(aria-labelledby="overview-title")
    assert html =~ ~r/<h3[^>]*id="overview-title"[^>]*class="ar-card-title"/
    assert html =~ "Arco Card"
    assert html =~ ~s(class="ar-card-extra")
    assert html =~ "More"
    assert html =~ "Card body"
    assert html =~ ~s(data-hoverable="true")
    assert html =~ ~s(data-bordered="true")
  end

  test "supports rich regions, heading levels, cover, and native footer actions" do
    html =
      render_component(&Card.card/1,
        title_content: text_slot(:title_content, "Rich title"),
        extra_content: text_slot(:extra_content, "Rich extra"),
        heading_level: 5,
        cover: text_slot(:cover, "Cover media"),
        action: [
          text_slot(:action, "Edit"),
          text_slot(:action, "Delete")
        ],
        inner_block: text_slot(:inner_block, "Main content")
      )

    assert html =~ ~r/<h5[^>]*class="ar-card-title"/
    assert html =~ "Rich title"
    assert html =~ "Rich extra"
    assert html =~ "Cover media"
    assert html =~ ~r/<footer[^>]*class="ar-card-actions"/
    assert Enum.count(Regex.scan(~r/class="ar-card-actions-item"/, html)) == 2
    assert html =~ "Edit"
    assert html =~ "Delete"
  end

  test "allows content-only cards and hides the header" do
    html = render_component(&Card.card/1, inner_block: text_slot(:inner_block, "Only content"))

    assert html =~ "Only content"
    refute html =~ "ar-card-header"
    refute html =~ "ar-card-actions"
  end

  test "renders an accessible loading indicator without body content" do
    html =
      render_component(&Card.card/1,
        title: "Loading",
        loading: true,
        loading_label: "Loading results",
        cover: text_slot(:cover, "Cover"),
        action: text_slot(:action, "Retry"),
        inner_block: text_slot(:inner_block, "Hidden body")
      )

    assert html =~ ~r/<progress[^>]*aria-label="Loading results"/
    assert html =~ ~s(data-loading="true")
    assert html =~ "Cover"
    assert html =~ "Retry"
    refute html =~ "Hidden body"
  end

  test "supports small, borderless, and custom region styles" do
    html =
      render_component(&Card.card/1,
        title: "Small",
        size: "small",
        bordered: false,
        header_style: "border: 0",
        body_style: "padding: 8px",
        class: "custom-card",
        "data-test": "card"
      )

    assert html =~ ~s(data-size="small")
    assert html =~ ~s(data-bordered="false")
    assert html =~ ~r/<header[^>]*style="border: 0"/
    assert html =~ ~r/class="ar-card-body"[^>]*style="padding: 8px"/
    assert html =~ ~s(class="ar-card custom-card")
    assert html =~ ~s(data-test="card")
  end

  test "renders meta content with title, description, avatar, and actions" do
    html =
      render_component(&Card.card_meta/1,
        title: "Meta title",
        description: "Meta description",
        heading_level: 4,
        avatar: text_slot(:avatar, "Avatar"),
        action: text_slot(:action, "Open"),
        inner_block: text_slot(:inner_block, "Additional content")
      )

    assert html =~ ~r/<h4[^>]*class="ar-card-meta-title"/
    assert html =~ ~r/<p[^>]*class="ar-card-meta-description"/
    assert html =~ "Meta description"
    assert html =~ "Additional content"
    assert html =~ ~s(class="ar-card-meta-avatar")
    assert html =~ "Avatar"
    assert html =~ "Open"
  end

  test "supports rich meta content and footer-only actions" do
    html =
      render_component(&Card.card_meta/1,
        title_content: text_slot(:title_content, "Custom title"),
        description_content: text_slot(:description_content, "Custom description"),
        action: text_slot(:action, "Follow")
      )

    assert html =~ "Custom title"
    assert html =~ "Custom description"
    assert html =~ "Follow"
    refute html =~ "ar-card-meta-avatar"
  end

  test "renders hoverable grid regions with custom attributes" do
    html =
      render_component(&Card.card_grid/1,
        id: "grid",
        hoverable: true,
        style: "width: 25%",
        class: "custom-grid",
        inner_block: text_slot(:inner_block, "Grid content")
      )

    assert html =~ ~r/<section[^>]*id="grid"/
    assert html =~ ~s(data-hoverable="true")
    assert html =~ ~s(class="ar-card-grid custom-grid")
    assert html =~ ~s(style="width: 25%")
    assert html =~ "Grid content"
  end

  test "exposes public sizes and heading levels" do
    for size <- Card.card_sizes() do
      assert render_component(&Card.card/1, size: size) =~ ~s(data-size="#{size}")
    end

    for level <- Card.card_heading_levels() do
      assert render_component(&Card.card/1, title: "Title", heading_level: level) =~
               ~r/<h#{level}[^>]*class="ar-card-title"/
    end
  end

  defp text_slot(name, content) do
    [%{__slot__: name, inner_block: fn _, _ -> content end}]
  end
end
