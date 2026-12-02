defmodule ArcoLive.Storybook.InputNumber do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_input_number/1
  def container, do: {:div, class: "ar-storybook-input-number-catalog"}
  def imports, do: [{ArcoLive, [ar_icon: 1]}]

  def variations do
    [
      %Variation{
        id: :basic,
        attributes: %{
          name: "quantity",
          label: "Quantity",
          value: 2,
          min: 0,
          max: 10,
          on_change: "change",
          on_input: "input"
        }
      },
      %VariationGroup{
        id: :modes,
        description: "embed 内嵌模式、button 左右按钮模式",
        variations:
          for mode <- ArcoLive.InputNumber.input_number_modes() do
            %Variation{
              id: String.to_atom(mode),
              attributes: %{name: "mode_#{mode}", label: mode, value: 5, mode: mode}
            }
          end
      },
      %VariationGroup{
        id: :sizes,
        description: "mini、small、default、large",
        variations:
          for size <- ArcoLive.InputNumber.input_number_sizes() do
            %Variation{
              id: String.to_atom(size),
              attributes: %{
                name: "size_#{size}",
                label: String.capitalize(size),
                value: 8,
                size: size,
                mode: "button"
              }
            }
          end
      },
      %Variation{
        id: :precision,
        attributes: %{
          name: "price",
          label: "Price",
          value: 19.9,
          min: 0,
          step: 0.01,
          precision: 2
        },
        slots: ["<:suffix>CNY</:suffix>"]
      },
      %Variation{
        id: :decimal_step,
        attributes: %{
          name: "ratio",
          label: "Decimal step",
          value: 0.2,
          min: 0,
          max: 1,
          step: 0.1,
          precision: 1
        }
      },
      %Variation{
        id: :range,
        attributes: %{
          name: "percentage",
          label: "Percentage",
          value: 50,
          min: 0,
          max: 100,
          hint: "Use the arrows or enter a value from 0 to 100."
        },
        slots: ["<:suffix>%</:suffix>"]
      },
      %Variation{
        id: :without_controls,
        attributes: %{
          name: "without_controls",
          label: "Without controls",
          value: 20,
          hide_controls: true
        }
      },
      %VariationGroup{
        id: :states,
        variations: [
          %Variation{
            id: :disabled,
            attributes: %{name: "disabled", label: "Disabled", value: 5, disabled: true}
          },
          %Variation{
            id: :readonly,
            attributes: %{name: "readonly", label: "Readonly", value: 5, readonly: true}
          },
          %Variation{
            id: :loading,
            attributes: %{name: "loading", label: "Loading", value: 5, loading: true}
          },
          %Variation{
            id: :error,
            attributes: %{
              name: "error",
              label: "Error",
              value: 120,
              min: 0,
              max: 100,
              error: "Enter a value from 0 to 100."
            }
          }
        ]
      },
      %Variation{
        id: :custom_icons,
        attributes: %{
          name: "custom",
          label: "Prefix and suffix",
          value: 24
        },
        slots: [
          "<:prefix><.ar_icon name=\"plus\" /></:prefix>",
          "<:suffix><.ar_icon name=\"info_circle\" /></:suffix>"
        ]
      }
    ]
  end
end
