defmodule ArcoLive.CheckboxTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.Checkbox
  alias Phoenix.HTML.FormField

  test "renders a standalone native checkbox with an associated label" do
    html =
      render_component(&Checkbox.checkbox/1,
        id: "notifications",
        label: "Enable notifications"
      )

    assert html =~ ~s(id="notifications-root")
    assert html =~ ~r/<label[^>]*for="notifications"/
    assert html =~ ~s(type="checkbox")
    assert html =~ "Enable notifications"
    assert html =~ ~s(phx-hook="ArcoLiveCheckbox")
    refute html =~ ~s(type="hidden")
  end

  test "renders checked and indeterminate states accessibly" do
    checked = render_component(&Checkbox.checkbox/1, label: "Checked", checked: true)
    assert checked =~ "checked"

    html =
      render_component(&Checkbox.checkbox/1,
        id: "partial",
        label: "Partially selected",
        checked: true,
        indeterminate: true
      )

    assert html =~ ~s(data-indeterminate)
    assert html =~ ~s(aria-checked="mixed")
    refute html =~ ~r/<input[^>]*type="checkbox"[^>]*\schecked[\s>]/
  end

  test "links descriptions and errors, and supports hidden error messages" do
    assigns = [
      id: "terms",
      label: "Accept terms",
      description: "Read the terms first",
      error: "Required for registration"
    ]

    html = render_component(&Checkbox.checkbox/1, assigns)
    assert html =~ ~s(data-status="error")
    assert html =~ ~s(aria-invalid="true")
    assert html =~ ~s(aria-describedby="terms-description terms-error")
    assert html =~ "Read the terms first"
    assert html =~ "Required for registration"

    html =
      render_component(&Checkbox.checkbox/1, Keyword.put(assigns, :show_error_message, false))

    refute html =~ "Required for registration"
    assert html =~ ~s(aria-describedby="terms-description")
  end

  test "renders required indicators and disabled state" do
    html =
      render_component(&Checkbox.checkbox/1,
        label: "Required checkbox",
        required: true,
        disabled: true
      )

    assert html =~ "required"
    assert html =~ "disabled"
    assert html =~ "ar-checkbox-required"
    assert html =~ ~s(data-disabled)
  end

  test "can hide the required indicator" do
    html =
      render_component(&Checkbox.checkbox/1,
        label: "Required checkbox",
        required: true,
        show_required: false
      )

    refute html =~ "ar-checkbox-required"
  end

  test "renders rich labels and a custom checked icon" do
    html =
      render_component(&Checkbox.checkbox/1,
        label: nil,
        checked: true,
        inner_block: text_slot(:inner_block, "Custom label"),
        icon: text_slot(:icon, "✓")
      )

    assert html =~ "Custom label"
    assert html =~ ~s(data-custom-icon)
    assert html =~ ~s(class="ar-checkbox-custom-icon")
    assert html =~ "✓"
  end

  test "derives form field assigns and submits false while unchecked" do
    field = %FormField{
      id: "user_terms",
      name: "user[terms]",
      value: "true",
      errors: [{"must be accepted", []}],
      field: :terms,
      form: nil
    }

    html = render_component(&Checkbox.checkbox/1, field: field, label: "Terms")

    assert html =~ ~s(id="user_terms")
    assert html =~ ~s(type="hidden" name="user[terms]" value="false")
    assert html =~ ~s(name="user[terms]")
    assert html =~ "checked"
    assert html =~ "must be accepted"
    assert html =~ ~s(data-status="error")
  end

  test "uses array names without a hidden unchecked value for multiple fields" do
    field = %FormField{
      id: "user_roles_editor",
      name: "user[roles]",
      value: ["editor"],
      errors: [],
      field: :roles,
      form: nil
    }

    html =
      render_component(&Checkbox.checkbox/1,
        field: field,
        multiple: true,
        value: "editor",
        label: "Editor"
      )

    assert html =~ ~s(name="user[roles][]")
    refute html =~ ~s(type="hidden")
  end

  test "forwards native bindings and root presentation attributes" do
    html =
      render_component(&Checkbox.checkbox/1,
        name: "remember",
        class: "remember-field",
        style: "margin:0",
        dir: "rtl",
        form: "login",
        "phx-change": "toggle"
      )

    assert html =~ ~s(class="ar-checkbox remember-field")
    assert html =~ "margin:0"
    assert html =~ ~s(dir="rtl")
    assert html =~ ~s(form="login")
    assert html =~ ~s(phx-change="toggle")
  end

  test "renders a controlled group with selected values and shared names" do
    html =
      render_component(&Checkbox.checkbox_group/1,
        id: "permissions",
        name: "permissions",
        label: "Permissions",
        value: ["read", "write"],
        options: ["read", "write", "delete"],
        change_event: "permissions-changed"
      )

    assert html =~ ~r/<fieldset[^>]*id="permissions"/
    assert html =~ "Permissions"
    assert html =~ ~s(data-direction="horizontal")
    assert html =~ ~s(name="permissions[]")
    assert html =~ ~s(phx-change="permissions-changed")
    assert Enum.count(Regex.scan(~r/type="checkbox"/, html)) == 3
    assert Enum.count(Regex.scan(~r/checked/, html)) >= 2
    assert html =~ "permissions-option-0"
    assert html =~ "permissions-option-1"
    assert html =~ "permissions-option-2"
  end

  test "supports vertical groups, disabled options, and option descriptions" do
    html =
      render_component(&Checkbox.checkbox_group/1,
        id: "features",
        name: "features",
        direction: "vertical",
        value: [],
        options: [
          %{label: "Comments", value: "comments", description: "Allow replies"},
          %{label: "Sharing", value: "sharing", disabled: true}
        ],
        disabled: true,
        status: "error"
      )

    assert html =~ ~s(data-direction="vertical")
    assert html =~ ~s(data-status="error")
    assert html =~ "Allow replies"
    assert html =~ "disabled"
  end

  test "supports string-keyed group option maps" do
    html =
      render_component(&Checkbox.checkbox_group/1,
        id: "letters",
        value: ["a"],
        options: [%{"label" => "Letter A", "value" => "a", "id" => "letter-a"}]
      )

    assert html =~ ~s(id="letter-a")
    assert html =~ "Letter A"
  end

  test "exposes public enums" do
    assert Checkbox.checkbox_statuses() == ~w(error)
    assert Checkbox.checkbox_group_directions() == ~w(horizontal vertical)
  end

  defp text_slot(name, content) do
    [%{__slot__: name, inner_block: fn _, _ -> content end}]
  end
end
