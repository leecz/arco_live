defmodule ArcoLive.InputTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.Input
  alias Phoenix.HTML.FormField

  test "renders native defaults and derives a stable ID from the name" do
    html = render_component(&Input.input/1, name: "username")

    assert html =~ ~s(id="ar-input-username-root")
    assert html =~ ~s(id="ar-input-username")
    assert html =~ ~s(class="ar-input")
    assert html =~ ~s(type="text")
    assert html =~ ~s(name="username")
    assert html =~ ~s(value="")
    assert html =~ ~s(data-size="default")
    assert html =~ ~s(data-status="default")
    refute html =~ "phx-hook"
  end

  test "requires a name or form field" do
    assert_raise ArgumentError, ~r/requires a name/, fn ->
      render_component(&Input.input/1, %{})
    end
  end

  test "allows a nameless input in standalone mode" do
    html = render_component(&Input.input/1, id: "query", standalone: true)

    assert html =~ ~s(id="query")
    refute html =~ ~r/<input[^>]*name=/
  end

  test "associates label, required indicator, sublabel, and hint" do
    html =
      render_component(&Input.input/1,
        id: "email",
        name: "email",
        label: "Email",
        sublabel: "Work address",
        hint: "We will never share it.",
        required: true
      )

    assert html =~ ~r/<label[^>]*for="email"[^>]*>/
    assert html =~ "Email"
    assert html =~ "Work address"
    assert html =~ ~s(class="ar-input-required")
    assert html =~ "required"
    assert html =~ ~s(aria-describedby="email-hint")
    assert html =~ ~s(id="email-hint")
  end

  test "derives assigns and errors from a Phoenix form field" do
    field = %FormField{
      id: "user_email",
      name: "user[email]",
      value: "jane@example.com",
      errors: [{"is invalid", []}],
      field: :email,
      form: nil
    }

    html = render_component(&Input.input/1, field: field, label: "Email")

    assert html =~ ~s(id="user_email")
    assert html =~ ~s(name="user[email]")
    assert html =~ ~s(value="jane@example.com")
    assert html =~ "is invalid"
    assert html =~ ~s(data-status="error")
    assert html =~ ~s(aria-invalid="true")
    assert html =~ ~s(aria-describedby="user_email-error")
  end

  test "prioritizes an explicit error and can hide its message" do
    assigns = [
      name: "username",
      hint: "Use letters and numbers.",
      error: "Already taken",
      errors: ["Too short"]
    ]

    html = render_component(&Input.input/1, assigns)
    assert html =~ "Already taken"
    refute html =~ "Too short"
    refute html =~ "Use letters and numbers."
    assert html =~ ~s(role="alert")

    html = render_component(&Input.input/1, Keyword.put(assigns, :show_error_message, false))
    refute html =~ "Already taken"
    assert html =~ "Use letters and numbers."
    assert html =~ ~s(data-status="error")
  end

  test "supports every size and status" do
    for size <- Input.input_sizes() do
      assert render_component(&Input.input/1, name: "field", size: size) =~
               ~s(data-size="#{size}")
    end

    for status <- Input.input_statuses() do
      assert render_component(&Input.input/1, name: "field", status: status) =~
               ~s(data-status="#{status}")
    end
  end

  test "renders disabled and readonly states" do
    html =
      render_component(&Input.input/1,
        name: "username",
        value: "Jane",
        disabled: true,
        readonly: true,
        allow_clear: true,
        type: "password"
      )

    assert html =~ "disabled"
    assert html =~ "readonly"
    assert html =~ ~s(data-disabled)
    assert html =~ ~s(data-readonly)
    refute html =~ "data-input-clear"
    refute html =~ "data-input-password-toggle"
  end

  test "renders prefix, suffix, and attached addons" do
    html =
      render_component(&Input.input/1,
        name: "host",
        prefix: text_slot(:prefix, "www."),
        suffix: text_slot(:suffix, ".com"),
        addon_before: text_slot(:addon_before, "https://"),
        addon_after: text_slot(:addon_after, "Search")
      )

    assert html =~ ~s(class="ar-input-prefix")
    assert html =~ ~s(class="ar-input-suffix")
    assert html =~ "www."
    assert html =~ ".com"
    assert html =~ "https://"
    assert html =~ "Search"
  end

  test "renders local and server-controlled clear buttons" do
    html = render_component(&Input.input/1, name: "query", value: "Arco", allow_clear: true)

    assert html =~ ~s(phx-hook="ArcoLiveInput")
    assert html =~ ~s(data-clear-local)
    assert html =~ ~s(aria-label="清除输入")
    assert html =~ ~s(data-input-clear)
    refute html =~ ~r/<button[^>]*data-input-clear[^>]*hidden/

    empty = render_component(&Input.input/1, name: "query", allow_clear: true)
    assert empty =~ ~r/<button[^>]*hidden[^>]*data-input-clear/

    controlled =
      render_component(&Input.input/1,
        name: "query",
        value: "Arco",
        allow_clear: true,
        clear_event: "clear-query"
      )

    assert controlled =~ ~s(phx-click="clear-query")
    assert controlled =~ ~s(phx-value-value="")
    refute controlled =~ ~s(data-clear-local)
  end

  test "shows a Unicode-aware word count and native maxlength" do
    html =
      render_component(&Input.input/1,
        id: "bio",
        name: "bio",
        value: "A😀中",
        max_length: 10,
        show_word_limit: true
      )

    assert html =~ ~s(maxlength="10")
    assert html =~ ~s(id="bio-limit")
    assert html =~ ~s(aria-describedby="bio-limit")
    assert html =~ ~r/data-input-current-count[^>]*>3</
    assert html =~ "/10"
    assert html =~ ~s(phx-hook="ArcoLiveInput")
  end

  test "renders an accessible password visibility toggle" do
    html = render_component(&Input.input/1, name: "password", type: "password")

    assert html =~ ~s(type="password")
    assert html =~ ~s(aria-label="显示密码")
    assert html =~ ~s(aria-pressed="false")
    assert html =~ ~s(data-input-password-toggle)
    assert html =~ ~s(data-password-visible="false")

    visible =
      render_component(&Input.input/1,
        name: "password",
        type: "password",
        visibility: true,
        dir: "rtl"
      )

    assert visible =~ ~s(type="text")
    assert visible =~ ~s(aria-label="隐藏密码")
    assert visible =~ ~s(aria-pressed="true")
    assert visible =~ ~s(data-password-visible="true")
  end

  test "can disable the password visibility toggle" do
    html =
      render_component(&Input.input/1,
        name: "password",
        type: "password",
        visibility_toggle: false
      )

    refute html =~ "data-input-password-toggle"
    refute html =~ "phx-hook"
  end

  test "renders loading without replacing the value" do
    html = render_component(&Input.input/1, name: "query", value: "Arco", loading: true)
    assert html =~ "ar-input-spinner"
    assert html =~ ~s(value="Arco")
  end

  test "forwards native input attributes and LiveView bindings" do
    html =
      render_component(&Input.input/1,
        name: "email",
        type: "email",
        autocomplete: "email",
        inputmode: "email",
        autocorrect: "off",
        enterkeyhint: "done",
        dir: "rtl",
        "phx-change": "validate",
        "phx-debounce": "300"
      )

    assert html =~ ~s(autocomplete="email")
    assert html =~ ~s(inputmode="email")
    assert html =~ ~s(autocorrect="off")
    assert html =~ ~s(enterkeyhint="done")
    assert html =~ ~s(dir="rtl")
    assert html =~ ~s(phx-change="validate")
    assert html =~ ~s(phx-debounce="300")
  end

  test "merges root classes, styles, and custom height" do
    html =
      render_component(&Input.input/1,
        name: "username",
        class: "account-input",
        style: "margin:0",
        height: 42
      )

    assert html =~ ~s(class="ar-input-field account-input")
    assert html =~ "--ar-input-height:42px"
    assert html =~ "margin:0"
  end

  test "exposes public enums" do
    assert Input.input_sizes() == ~w(mini small default large)
    assert Input.input_statuses() == ~w(error warning)
    assert Input.input_types() == ~w(text email password search tel url number)
  end

  defp text_slot(name, content) do
    [%{__slot__: name, inner_block: fn _, _ -> content end}]
  end
end
