defmodule ArcoLive.Storybook.ColorPicker do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_color_picker/1
  def container, do: {:iframe, style: "height: 540px"}
  def imports, do: [{ArcoLive, [ar_button: 1]}]

  def variations do
    [
      %Variation{
        id: :basic,
        attributes: %{
          label: "Brand color",
          name: "brand_color",
          value: "#165DFF",
          default_open: true,
          on_change: "change",
          on_open_change: "open"
        }
      },
      %VariationGroup{
        id: :formats,
        description: "HEX、RGB、HSB",
        variations:
          for format <- ArcoLive.ColorPicker.color_picker_formats() do
            %Variation{
              id: String.to_atom(format),
              attributes: %{
                label: String.upcase(format),
                value: "#165DFF",
                format: format
              }
            }
          end
      },
      %VariationGroup{
        id: :sizes,
        description: "mini、small、default、large",
        variations:
          for size <- ArcoLive.ColorPicker.color_picker_sizes() do
            %Variation{
              id: String.to_atom(size),
              attributes: %{
                label: String.capitalize(size),
                value: "#00B42A",
                size: size
              }
            }
          end
      },
      %Variation{
        id: :alpha,
        attributes: %{
          label: "Alpha channel",
          value: "rgba(22, 93, 255, 0.5)",
          format: "rgb",
          show_alpha: true
        }
      },
      %Variation{
        id: :presets,
        attributes: %{
          label: "Preset colors",
          value: "#722ED1",
          presets: ["#165DFF", "#00B42A", "#FF7D00", "#F53F3F", "#722ED1", "#F5319D", "#86909C"]
        }
      },
      %Variation{
        id: :without_text,
        attributes: %{
          label: "Swatch only",
          value: "#FF7D00",
          show_text: false
        }
      },
      %Variation{
        id: :disabled,
        attributes: %{
          label: "Disabled",
          value: "#86909C",
          disabled: true
        }
      },
      %Variation{
        id: :custom_trigger,
        attributes: %{label: "Custom trigger", value: "#F53F3F"},
        slots: ["<:trigger><span>Choose accent</span></:trigger>"]
      },
      %Variation{
        id: :footer,
        attributes: %{label: "Custom footer", value: "#165DFF"},
        slots: [
          "<:footer><.ar_button size=\"small\" variant=\"text\" label=\"Reset to brand color\" /></:footer>"
        ]
      }
    ]
  end
end
