defmodule ArcoLive.VerificationCodeTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.VerificationCode
  alias Phoenix.HTML.FormField

  test "renders one native OTP input with segmented cells and constraints" do
    html =
      render_component(&VerificationCode.verification_code/1,
        id: "code",
        name: "code",
        label: "Verification code",
        hint: "Enter the 6-digit code",
        value: "012",
        required: true,
        on_change: "change",
        on_finish: "finish"
      )

    assert Enum.count(Regex.scan(~r/<input\b/, html)) == 1
    assert Enum.count(Regex.scan(~r/data-part="cell"/, html)) == 6
    assert html =~ ~s(id="code-input")
    assert html =~ ~s(type="text")
    assert html =~ ~s(name="code")
    assert html =~ ~s(value="012")
    assert html =~ ~s(inputmode="numeric")
    assert html =~ ~s(autocomplete="one-time-code")
    assert html =~ ~s(autocorrect="off")
    assert html =~ ~s(autocapitalize="none")
    assert html =~ ~s(maxlength="6")
    assert html =~ ~s(minlength="6")
    assert html =~ ~s(pattern="[0-9]*")
    assert html =~ ~s(phx-hook="ArcoLiveVerificationCode")
    assert html =~ ~s(data-on-change="change")
    assert html =~ ~s(data-on-finish="finish")
    assert html =~ ~r/<label[^>]*for="code-input"/
    assert html =~ ~s(aria-describedby="code-input-hint")
    assert html =~ ~s(aria-hidden="true")
  end

  test "normalizes values without losing leading zeroes" do
    assert VerificationCode.normalize_value(" 01-23ab456 ", 6, "numeric") == "012345"
    assert VerificationCode.normalize_value(" a b-1C2! ", 6, "alphanumeric") == "ab1C2"
    assert VerificationCode.normalize_value(" A B 好 C ", 4, "text") == "AB好C"
    assert VerificationCode.normalize_value(nil, 6, "numeric") == ""
  end

  test "supports standalone controls and format defaults" do
    html =
      render_component(&VerificationCode.verification_code/1,
        id: "standalone",
        format: "alphanumeric",
        length: 4
      )

    refute html =~ ~r/<input[^>]*name=/
    assert html =~ ~s(aria-label="验证码")
    assert html =~ ~s(inputmode="text")
    assert html =~ ~s(pattern="[A-Za-z0-9]*")
    assert Enum.count(Regex.scan(~r/data-part="cell"/, html)) == 4
  end

  test "derives assigns and errors from a Phoenix form field" do
    field = %FormField{
      id: "login_code",
      name: "login[code]",
      value: "012345",
      errors: [{"is invalid", []}],
      field: :code,
      form: nil
    }

    html = render_component(&VerificationCode.verification_code/1, field: field, label: "Code")

    assert html =~ ~s(id="login_code-input")
    assert html =~ ~s(name="login[code]")
    assert html =~ ~s(value="012345")
    assert html =~ "is invalid"
    assert html =~ ~s(data-status="error")
    assert html =~ ~s(aria-describedby="login_code-input-error")
  end

  test "renders masked cells and grouped separators" do
    html =
      render_component(&VerificationCode.verification_code/1,
        id: "grouped",
        value: "123456789",
        length: 9,
        masked: true,
        separator: "-",
        separator_every: 3
      )

    assert Enum.count(Regex.scan(~r/>•</, html)) == 9
    assert Enum.count(Regex.scan(~r/data-part="separator"/, html)) == 2
    assert html =~ ~s(data-masked="true")
    assert html =~ ~s(value="123456789")
  end

  test "supports public enums, custom native hints, and input attributes" do
    for format <- VerificationCode.verification_code_formats() do
      assert render_component(&VerificationCode.verification_code/1, id: "code", format: format) =~
               ~s(data-format="#{format}")
    end

    for size <- VerificationCode.verification_code_sizes() do
      assert render_component(&VerificationCode.verification_code/1, id: "code", size: size) =~
               ~s(data-size="#{size}")
    end

    for status <- VerificationCode.verification_code_statuses() do
      assert render_component(&VerificationCode.verification_code/1, id: "code", status: status) =~
               ~s(data-status="#{status}")
    end

    html =
      render_component(&VerificationCode.verification_code/1,
        id: "custom",
        class: "custom-code",
        input_mode: "text",
        pattern: "[A-F0-9]*",
        autocomplete: "off",
        spellcheck: "true",
        "data-test": "code"
      )

    assert html =~ ~s(class="ar-verification-code custom-code")
    assert html =~ ~s(inputmode="text")
    assert html =~ ~s(pattern="[A-F0-9]*")
    assert html =~ ~s(autocomplete="off")
    assert html =~ ~s(spellcheck="true")
    assert html =~ ~s(data-test="code")
  end

  test "renders disabled and readonly states" do
    disabled = render_component(&VerificationCode.verification_code/1, id: "code", disabled: true)
    readonly = render_component(&VerificationCode.verification_code/1, id: "code", readonly: true)

    assert disabled =~ ~s(data-disabled="true")
    assert disabled =~ ~r/<input[^>]*disabled/
    assert readonly =~ ~s(data-readonly="true")
    assert readonly =~ ~r/<input[^>]*readonly/
  end

  test "validates length and separator groups" do
    assert_raise ArgumentError, ~r/length must be a positive integer/, fn ->
      render_component(&VerificationCode.verification_code/1, id: "code", length: 0)
    end

    assert_raise ArgumentError, ~r/separator_every must be a positive integer/, fn ->
      render_component(&VerificationCode.verification_code/1,
        id: "code",
        separator: "-",
        separator_every: 0
      )
    end
  end
end
