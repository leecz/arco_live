defmodule ArcoLive.MentionsTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.Mentions
  alias Phoenix.HTML.FormField

  test "renders a native textarea combobox with suggestions and form states" do
    html =
      render_component(&Mentions.mentions/1,
        id: "comment",
        name: "comment",
        label: "Comment",
        sublabel: "Public",
        hint: "Type @ to mention a teammate",
        value: "Hello @al",
        options: [
          %{value: "alice", label: "Alice", icon: "user"},
          %{value: "alex", label: "Alex", description: "Engineering"},
          %{value: "bob", label: "Bob", disabled: true}
        ],
        required: true,
        allow_clear: true,
        max_length: 200,
        show_word_limit: true,
        on_search: "search",
        on_select: "select",
        on_change: "change"
      )

    assert html =~ ~s(id="comment")
    assert html =~ ~s(phx-hook="ArcoLiveMentions")
    assert html =~ ~s(id="comment-input")
    assert html =~ ~r/<textarea[^>]*name="comment"/
    assert html =~ "Hello @al"
    assert html =~ ~s(role="combobox")
    assert html =~ ~s(aria-autocomplete="list")
    assert html =~ ~s(aria-controls="comment-listbox")
    assert html =~ ~s(role="listbox")
    assert Enum.count(Regex.scan(~r/role="option"/, html)) == 3
    assert html =~ "Alice"
    assert html =~ "Engineering"
    assert html =~ ~s(data-disabled)
    assert html =~ ~s(data-on-search="search")
    assert html =~ ~s(data-on-select="select")
    assert html =~ ~s(data-on-change="change")
    assert html =~ ~r/<label[^>]*for="comment-input"/
    assert html =~ "Public"
    assert html =~ ~s(aria-describedby="comment-input-hint comment-limit")
    assert html =~ ~s(data-part="current-count">9</span>/200)
  end

  test "supports standalone controls and normalizes string options" do
    html = render_component(&Mentions.mentions/1, id: "message", options: ["alice", "bob"])

    assert html =~ ~s(id="message-input")
    refute html =~ ~r/<textarea[^>]*name=/
    assert html =~ ~s(data-value="alice")
    assert html =~ ~s(data-label="alice")
  end

  test "derives assigns and errors from a Phoenix form field" do
    field = %FormField{
      id: "post_comment",
      name: "post[comment]",
      value: "Hello @alice",
      errors: [{"is invalid", []}],
      field: :comment,
      form: nil
    }

    html = render_component(&Mentions.mentions/1, field: field, label: "Comment")

    assert html =~ ~s(id="post_comment-input")
    assert html =~ ~s(name="post[comment]")
    assert html =~ "Hello @alice"
    assert html =~ "is invalid"
    assert html =~ ~s(data-status="error")
    assert html =~ ~s(aria-describedby="post_comment-input-error")
  end

  test "forwards prefixes, separators, placement, filtering, and event configuration" do
    html =
      render_component(&Mentions.mentions/1,
        id: "settings",
        prefix: ["@", "#"],
        split: ",",
        filter_option: false,
        strict: true,
        default_active_first_option: false,
        position: "tr",
        align_textarea: false,
        rows: 4,
        resize: "both",
        on_open_change: "visibility",
        on_clear: "clear"
      )

    assert html =~ ~s(data-prefixes="%40)
    assert html =~ "%23"
    assert html =~ ~s(data-split=",")
    assert html =~ ~s(data-filter-option="false")
    assert html =~ ~s(data-strict="true")
    assert html =~ ~s(data-default-active-first-option="false")
    assert html =~ ~s(data-position="tr")
    assert html =~ ~s(data-placement="top")
    assert html =~ ~s(data-align="false")
    assert html =~ ~s(rows="4")
    assert html =~ ~s(data-resize="both")
    assert html =~ ~s(data-on-open-change="visibility")
    assert html =~ ~s(data-on-clear="clear")
  end

  test "supports every size, status, position, and resize value" do
    for size <- Mentions.mentions_sizes() do
      assert render_component(&Mentions.mentions/1, id: "comment", size: size) =~
               ~s(data-size="#{size}")
    end

    for status <- Mentions.mentions_statuses() do
      assert render_component(&Mentions.mentions/1, id: "comment", status: status) =~
               ~s(data-status="#{status}")
    end

    for position <- Mentions.mentions_positions() do
      assert render_component(&Mentions.mentions/1, id: "comment", position: position) =~
               ~s(data-position="#{position}")
    end

    for resize <- Mentions.mentions_resize() do
      assert render_component(&Mentions.mentions/1, id: "comment", resize: resize) =~
               ~s(data-resize="#{resize}")
    end
  end

  test "supports native attributes, custom classes, loading, and readonly state" do
    html =
      render_component(&Mentions.mentions/1,
        id: "custom",
        class: "custom-mentions",
        value: "Read only",
        readonly: true,
        loading: true,
        spellcheck: "false",
        "data-test": "mentions"
      )

    assert html =~ ~s(class="ar-mentions custom-mentions")
    assert html =~ ~s(spellcheck="false")
    assert html =~ ~s(data-test="mentions")
    assert html =~ ~s(readonly)
    assert html =~ ~s(class="ar-mentions-spinner")
    refute html =~ ~s(data-part="clear")
  end

  test "validates rows" do
    assert_raise ArgumentError, ~r/rows must be a positive integer/, fn ->
      render_component(&Mentions.mentions/1, id: "comment", rows: 0)
    end
  end
end
