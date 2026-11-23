defmodule ArcoLive.Storybook.Form do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_form/1
  def container, do: {:div, class: "ar-storybook-form-catalog"}

  def imports do
    [{ArcoLive, [ar_form_item: 1, ar_input: 1, ar_button: 1]}]
  end

  def variations do
    [
      %VariationGroup{
        id: :layouts,
        description: "vertical、horizontal、inline 三种布局",
        variations:
          for layout <- ArcoLive.Form.form_layouts() do
            %Variation{
              id: String.to_atom(layout),
              attributes: %{
                "aria-label" => "#{String.capitalize(layout)} profile form",
                "phx-change" => "validate",
                "phx-submit" => "save",
                for: %{},
                layout: layout
              },
              slots: [fields(layout)]
            }
          end
      },
      %Variation{
        id: :validation,
        description: "必填、提示与错误状态",
        attributes: %{"aria-label" => "Validation example", for: %{}},
        slots: [
          """
          <.ar_form_item label="Name" for="validation-name" required>
            <.ar_input id="validation-name" name="name" placeholder="Your name" required />
          </.ar_form_item>
          <.ar_form_item
            label="Email"
            for="validation-email"
            error="Enter a valid email address"
          >
            <.ar_input
              id="validation-email"
              name="email"
              type="email"
              value="invalid"
              status="error"
            />
          </.ar_form_item>
          <.ar_form_item><.ar_button type="submit" label="Save" /></.ar_form_item>
          """
        ]
      },
      %Variation{
        id: :horizontal_options,
        description: "自定义标签宽度、左对齐并隐藏必填符号",
        attributes: %{
          "aria-label" => "Horizontal options form",
          for: %{},
          layout: "horizontal",
          label_align: "left",
          label_width: "120px",
          required_symbol: false
        },
        slots: [
          """
          <.ar_form_item label="Display name" for="horizontal-name" required>
            <.ar_input id="horizontal-name" name="display_name" required />
          </.ar_form_item>
          <.ar_form_item><.ar_button type="submit" label="Update" /></.ar_form_item>
          """
        ]
      },
      %Variation{
        id: :rtl,
        description: "RTL 横向布局",
        attributes: %{
          "aria-label" => "نموذج الملف الشخصي",
          for: %{},
          layout: "horizontal",
          dir: "rtl"
        },
        slots: [
          """
          <.ar_form_item label="الاسم" for="rtl-name" required>
            <.ar_input id="rtl-name" name="name" required />
          </.ar_form_item>
          <.ar_form_item label="البريد الإلكتروني" for="rtl-email" hint="لن نشارك بريدك الإلكتروني">
            <.ar_input id="rtl-email" name="email" type="email" />
          </.ar_form_item>
          <.ar_form_item><.ar_button type="submit" label="حفظ" /></.ar_form_item>
          """
        ]
      }
    ]
  end

  defp fields(layout) do
    """
    <.ar_form_item label="Name" for="#{layout}-name" required hint="Use your full name">
      <.ar_input id="#{layout}-name" name="name" placeholder="Your name" required />
    </.ar_form_item>
    <.ar_form_item label="Email" for="#{layout}-email">
      <.ar_input id="#{layout}-email" name="email" type="email" placeholder="you@example.com" />
    </.ar_form_item>
    <.ar_form_item><.ar_button type="submit" label="Save" /></.ar_form_item>
    """
  end
end
