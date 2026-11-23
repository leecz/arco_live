defmodule ArcoLive.RadioTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.Radio
  alias Phoenix.HTML.FormField

  test "renders a native radio with an associated label" do
    html =
      render_component(&Radio.radio/1,
        id: "public",
        name: "visibility",
        value: "public",
        label: "Public"
      )

    assert html =~ ~r/<label[^>]*for="public"/
    assert html =~ ~s(type="radio")
    assert html =~ ~s(name="visibility")
    assert html =~ ~s(value="public")
    assert html =~ "Public"
    assert html =~ ~s(data-variant="radio")
  end

  test "renders checked, disabled, required, and error states" do
    html =
      render_component(&Radio.radio/1,
        name: "visibility",
        value: "private",
        checked: true,
        disabled: true,
        required: true,
        status: "error",
        description: "Only you can see this"
      )

    assert html =~ "checked"
    assert html =~ "disabled"
    assert html =~ "required"
    assert html =~ "ar-radio-required"
    assert html =~ ~s(data-status="error")
    assert html =~ ~s(aria-invalid="true")
    assert html =~ "Only you can see this"
  end

  test "renders rich labels and a button-style radio" do
    html =
      render_component(&Radio.radio/1,
        name: "style",
        value: "button",
        variant: "button",
        size: "large",
        inner_block: text_slot(:inner_block, "Button label")
      )

    assert html =~ ~s(data-variant="button")
    assert html =~ ~s(data-size="large")
    assert html =~ "Button label"
  end

  test "derives group assigns and errors from a Phoenix form field" do
    field = %FormField{
      id: "user_visibility",
      name: "user[visibility]",
      value: "private",
      errors: [{"is invalid", []}],
      field: :visibility,
      form: nil
    }

    html =
      render_component(&Radio.radio_group/1,
        field: field,
        options: ["public", "private"]
      )

    assert html =~ ~s(id="user_visibility")
    assert html =~ ~s(name="user[visibility]")
    assert html =~ ~s(value="private" checked)
    assert html =~ "is invalid"
    assert html =~ ~s(data-status="error")
    assert html =~ ~s(aria-describedby="user_visibility-error")
  end

  test "renders a controlled horizontal group with selected option" do
    html =
      render_component(&Radio.radio_group/1,
        id: "visibility",
        name: "visibility",
        label: "Visibility",
        value: "private",
        options: ["public", "private"],
        change_event: "visibility-changed"
      )

    assert html =~ ~r/<fieldset[^>]*id="visibility"/
    assert html =~ "Visibility"
    assert html =~ ~s(data-direction="horizontal")
    assert html =~ ~s(phx-change="visibility-changed")
    assert Enum.count(Regex.scan(~r/type="radio"/, html)) == 2
    assert html =~ ~s(value="private" checked)
  end

  test "supports vertical groups, disabled options, and option descriptions" do
    html =
      render_component(&Radio.radio_group/1,
        id: "features",
        name: "features",
        direction: "vertical",
        options: [
          %{label: "Comments", value: "comments", description: "Allow replies"},
          %{label: "Sharing", value: "sharing", disabled: true}
        ],
        disabled: true
      )

    assert html =~ ~s(data-direction="vertical")
    assert html =~ "Allow replies"
    assert html =~ "disabled"
  end

  test "renders button groups with every size and direction" do
    for size <- Radio.radio_sizes() do
      assert render_component(&Radio.radio_group/1,
               id: "size",
               options: ["a"],
               variant: "button",
               size: size
             ) =~ ~s(data-size="#{size}")
    end

    for direction <- Radio.radio_directions() do
      assert render_component(&Radio.radio_group/1,
               id: "direction",
               options: ["a"],
               direction: direction
             ) =~ ~s(data-direction="#{direction}")
    end
  end

  test "renders radio slots" do
    html =
      render_component(&Radio.radio_group/1,
        id: "letters",
        name: "letters",
        value: "a",
        radio: [
          %{
            __slot__: :radio,
            value: "a",
            label: "Letter A",
            inner_block: fn _, _ -> "Letter A" end
          }
        ]
      )

    assert html =~ "Letter A"
    assert html =~ "checked"
  end

  test "renders group hint and can hide error message" do
    html =
      render_component(&Radio.radio_group/1,
        id: "visibility",
        hint: "Choose one",
        error: "Required",
        show_error_message: false,
        options: ["public"]
      )

    assert html =~ "Choose one"
    refute html =~ ~s(role="alert")
    assert html =~ ~s(data-status="error")
    assert html =~ ~s(aria-describedby="visibility-hint")
  end

  test "supports string-keyed option maps" do
    html =
      render_component(&Radio.radio_group/1,
        id: "letters",
        value: "a",
        options: [%{"label" => "Letter A", "value" => "a"}]
      )

    assert html =~ "Letter A"
    assert html =~ "checked"
  end

  test "forwards root presentation attributes" do
    html =
      render_component(&Radio.radio_group/1,
        id: "visibility",
        class: "visibility-group",
        style: "margin:0",
        dir: "rtl",
        options: ["public"]
      )

    assert html =~ ~s(class="ar-radio-group visibility-group")
    assert html =~ "margin:0"
    assert html =~ ~s(dir="rtl")
  end

  test "exposes public enums" do
    assert Radio.radio_sizes() == ~w(mini small default large)
    assert Radio.radio_directions() == ~w(horizontal vertical)
    assert Radio.radio_variants() == ~w(radio button)
    assert Radio.radio_statuses() == ~w(error)
  end

  defp text_slot(name, content) do
    [%{__slot__: name, inner_block: fn _, _ -> content end}]
  end
end
