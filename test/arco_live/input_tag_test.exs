defmodule ArcoLive.InputTagTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.InputTag
  alias Phoenix.HTML.FormField

  test "renders selected tags, repeated hidden values, and native text input" do
    html =
      render_component(&InputTag.input_tag/1,
        id: "frameworks",
        name: "frameworks",
        label: "Frameworks",
        value: ["phoenix", "liveview"],
        allow_clear: true,
        required: true,
        on_change: "changed",
        on_add: "added",
        on_remove: "removed"
      )

    assert html =~ ~s(phx-hook="ArcoLiveInputTag")
    assert Enum.count(Regex.scan(~r/type="hidden" name="frameworks\[\]" value="/, html)) == 2
    assert html =~ ~s(value="phoenix")
    assert html =~ ~s(value="liveview")
    assert html =~ ~s(type="text")
    assert html =~ ~s(aria-label="请输入")
    assert html =~ ~s(data-on-change="changed")
    assert html =~ ~s(data-on-add="added")
    assert html =~ ~s(data-on-remove="removed")
    assert html =~ ~s(data-required="true")
  end

  test "normalizes tag maps and closable options" do
    html =
      render_component(&InputTag.input_tag/1,
        id: "tags",
        value: [
          %{value: "required", label: "Required", closable: false},
          %{value: "removable", label: "Removable"}
        ]
      )

    assert html =~ "Required"
    assert html =~ "Removable"
    assert html =~ ~s(aria-label="删除标签 Removable")
    assert Enum.count(Regex.scan(~r/data-part="close"/, html)) == 1
  end

  test "renders collapsed tags and expander" do
    html =
      render_component(&InputTag.input_tag/1,
        id: "collapsed",
        value: ~w(one two three four),
        max_tag_count: 2,
        expand_label: "Show all",
        collapse_label: "Show less"
      )

    assert Enum.count(Regex.scan(~r/data-collapsed="true"/, html)) == 2
    assert html =~ "+2"
    assert html =~ ~s(aria-label="Show all")
    assert html =~ ~s(data-collapse-label="Show less")
  end

  test "forwards uniqueness, limits, separators, and event names" do
    html =
      render_component(&InputTag.input_tag/1,
        id: "settings",
        unique: true,
        max_tags: 5,
        token_separators: [",", ";"],
        add_on_blur: false,
        split: false,
        on_clear: "clear",
        on_input_change: "typing"
      )

    assert html =~ ~s(data-unique="true")
    assert html =~ ~s(data-max-tags="5")
    assert html =~ ~s(data-add-on-blur="false")
    assert html =~ ~s(data-split="false")
    assert html =~ ~s(data-on-clear="clear")
    assert html =~ ~s(data-on-input-change="typing")
  end

  test "derives assigns from a Phoenix form field" do
    field = %FormField{
      id: "user_skills",
      name: "user[skills]",
      value: ["elixir"],
      errors: [{"is invalid", []}],
      field: :skills,
      form: nil
    }

    html = render_component(&InputTag.input_tag/1, field: field, label: "Skills")
    assert html =~ ~s(id="user_skills")
    assert html =~ ~s(name="user[skills][]")
    assert html =~ ~s(data-status="error")
    assert html =~ "is invalid"
  end

  test "supports sizes, statuses, prefix, suffix, and global attributes" do
    for size <- InputTag.input_tag_sizes() do
      assert render_component(&InputTag.input_tag/1, id: "tags", size: size) =~
               ~s(data-size="#{size}")
    end

    for status <- InputTag.input_tag_statuses() do
      assert render_component(&InputTag.input_tag/1, id: "tags", status: status) =~
               ~s(data-status="#{status}")
    end

    html =
      render_component(&InputTag.input_tag/1,
        id: "custom",
        prefix: text_slot(:prefix, "Prefix"),
        suffix: text_slot(:suffix, "Suffix"),
        class: "custom-tags",
        "data-test": "tags"
      )

    assert html =~ "Prefix"
    assert html =~ "Suffix"
    assert html =~ ~s(class="ar-input-tag custom-tags")
    assert html =~ ~s(data-test="tags")
  end

  test "validates tag limits" do
    assert_raise ArgumentError, ~r/max_tags must be a positive integer/, fn ->
      render_component(&InputTag.input_tag/1, id: "tags", max_tags: 0)
    end

    assert_raise ArgumentError, ~r/max_tag_count must be a positive integer/, fn ->
      render_component(&InputTag.input_tag/1, id: "tags", max_tag_count: 0)
    end
  end

  defp text_slot(name, content) do
    [%{__slot__: name, inner_block: fn _, _ -> content end}]
  end
end
