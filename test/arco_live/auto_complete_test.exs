defmodule ArcoLive.AutoCompleteTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.AutoComplete
  alias Phoenix.HTML.FormField

  test "renders a native combobox with listbox options and input states" do
    html =
      render_component(&AutoComplete.auto_complete/1,
        id: "language",
        name: "language",
        label: "Language",
        hint: "Choose a suggestion or enter custom text",
        value: "eli",
        options: [
          %{value: "elixir", label: "Elixir", icon: "code"},
          %{value: "erlang", label: "Erlang", description: "Beam ecosystem"},
          %{value: "java", label: "Java", disabled: true}
        ],
        required: true,
        allow_clear: true,
        on_search: "search",
        on_select: "select",
        on_change: "change"
      )

    assert html =~ ~s(id="language")
    assert html =~ ~s(phx-hook="ArcoLiveAutoComplete")
    assert html =~ ~s(id="language-input")
    assert html =~ ~s(type="text")
    assert html =~ ~s(name="language")
    assert html =~ ~s(role="combobox")
    assert html =~ ~s(aria-autocomplete="list")
    assert html =~ ~s(aria-controls="language-listbox")
    assert html =~ ~s(role="listbox")
    assert Enum.count(Regex.scan(~r/role="option"/, html)) == 3
    assert html =~ ~s(data-value="elixir")
    assert html =~ "Elixir"
    assert html =~ "Beam ecosystem"
    assert html =~ ~s(data-disabled)
    assert html =~ ~s(data-on-search="search")
    assert html =~ ~s(data-on-select="select")
    assert html =~ ~s(data-on-change="change")
    assert html =~ ~s(phx-hook="ArcoLiveInput")
    assert html =~ ~r/<label[^>]*for="language-input"/
    assert html =~ ~s(aria-describedby="language-input-hint")
  end

  test "supports standalone inputs and normalizes string options" do
    html =
      render_component(&AutoComplete.auto_complete/1,
        id: "query",
        options: ["alpha", "beta"]
      )

    assert html =~ ~s(id="query-input")
    refute html =~ ~r/<input[^>]*name=/
    assert html =~ ~s(data-value="alpha")
    assert html =~ ~s(data-label="alpha")
  end

  test "derives assigns and errors from a Phoenix form field" do
    field = %FormField{
      id: "user_language",
      name: "user[language]",
      value: "elixir",
      errors: [{"is invalid", []}],
      field: :language,
      form: nil
    }

    html = render_component(&AutoComplete.auto_complete/1, field: field, label: "Language")

    assert html =~ ~s(id="user_language-input")
    assert html =~ ~s(name="user[language]")
    assert html =~ ~s(value="elixir")
    assert html =~ "is invalid"
    assert html =~ ~s(data-status="error")
    assert html =~ ~s(aria-describedby="user_language-input-error")
  end

  test "forwards filtering, visibility, and event configuration" do
    html =
      render_component(&AutoComplete.auto_complete/1,
        id: "settings",
        filter_option: false,
        strict: true,
        default_active_first_option: false,
        open_on_focus: false,
        close_on_select: false,
        open: true,
        on_open_change: "visibility",
        on_clear: "clear",
        options: []
      )

    assert html =~ ~s(data-filter-option="false")
    assert html =~ ~s(data-strict="true")
    assert html =~ ~s(data-default-active-first-option="false")
    assert html =~ ~s(data-open-on-focus="false")
    assert html =~ ~s(data-close-on-select="false")
    assert html =~ ~s(data-open="true")
    assert html =~ ~s(aria-expanded="true")
    assert html =~ ~s(data-on-open-change="visibility")
    assert html =~ ~s(data-on-clear="clear")
    refute html =~ ~s(data-part="empty" hidden)
  end

  test "supports sizes, statuses, slots, and native input attributes" do
    for size <- AutoComplete.auto_complete_sizes() do
      assert render_component(&AutoComplete.auto_complete/1, id: "query", size: size) =~
               ~s(data-size="#{size}")
    end

    for status <- AutoComplete.auto_complete_statuses() do
      assert render_component(&AutoComplete.auto_complete/1, id: "query", status: status) =~
               ~s(data-status="#{status}")
    end

    html =
      render_component(&AutoComplete.auto_complete/1,
        id: "custom",
        class: "custom-complete",
        prefix: text_slot(:prefix, "Prefix"),
        suffix: text_slot(:suffix, "Suffix"),
        addon_before: text_slot(:addon_before, "Before"),
        addon_after: text_slot(:addon_after, "After"),
        inputmode: "search",
        "data-test": "autocomplete"
      )

    assert html =~ ~s(class="ar-auto-complete custom-complete")
    assert html =~ "Prefix"
    assert html =~ "Suffix"
    assert html =~ "Before"
    assert html =~ "After"
    assert html =~ ~s(inputmode="search")
    assert html =~ ~s(data-test="autocomplete")
  end

  defp text_slot(name, content) do
    [%{__slot__: name, inner_block: fn _, _ -> content end}]
  end
end
