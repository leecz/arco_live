defmodule ArcoLive.Storybook.Select do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_select/1
  def container, do: {:div, class: "ar-storybook-select-catalog"}
  def imports, do: [{ArcoLive, [ar_icon: 1]}]

  def variations do
    [
      %Variation{
        id: :basic,
        attributes: %{
          name: "country",
          label: "Country",
          options: countries(),
          hint: "Choose your country"
        }
      },
      %Variation{
        id: :selected,
        attributes: %{
          name: "selected_country",
          label: "Selected country",
          options: countries(),
          value: "ca"
        }
      },
      %Variation{
        id: :multiple,
        description: "多选标签、取消选中与全部清除",
        attributes: %{
          name: "countries",
          label: "Countries",
          options: countries(),
          mode: "multiple",
          value: ["us", "ca"],
          allow_clear: true,
          on_value_change: "change"
        }
      },
      %VariationGroup{
        id: :sizes,
        description: "mini、small、default、large",
        variations:
          for size <- ArcoLive.Select.select_sizes() do
            %Variation{
              id: String.to_atom(size),
              attributes: %{
                name: "size_#{size}",
                label: String.capitalize(size),
                options: countries(),
                value: "us",
                size: size
              }
            }
          end
      },
      %VariationGroup{
        id: :statuses,
        description: "warning、error 和错误消息",
        variations: [
          %Variation{
            id: :warning,
            attributes: %{
              name: "warning",
              label: "Warning",
              options: countries(),
              status: "warning"
            }
          },
          %Variation{
            id: :error,
            attributes: %{name: "error", label: "Error", options: countries(), status: "error"}
          },
          %Variation{
            id: :error_message,
            attributes: %{
              name: "country_error",
              label: "Country",
              options: countries(),
              error: "Select a valid country"
            }
          }
        ]
      },
      %VariationGroup{
        id: :states,
        description: "禁用、加载和必填状态",
        variations: [
          %Variation{
            id: :disabled,
            attributes: %{
              name: "disabled",
              label: "Disabled",
              options: countries(),
              value: "us",
              disabled: true
            }
          },
          %Variation{
            id: :loading,
            attributes: %{
              name: "loading",
              label: "Loading",
              options: countries(),
              loading: true
            }
          },
          %Variation{
            id: :required,
            attributes: %{
              name: "required",
              label: "Required",
              options: countries(),
              required: true
            }
          }
        ]
      },
      %Variation{
        id: :clearable,
        description: "清除后恢复 placeholder，隐藏表单值同步为空",
        attributes: %{
          name: "clearable",
          label: "Clearable",
          options: countries(),
          value: "ca",
          allow_clear: true,
          on_value_change: "change"
        }
      },
      %Variation{
        id: :disabled_option,
        attributes: %{
          name: "disabled_option",
          label: "Disabled option",
          options: [
            %{label: "United States", value: "us"},
            %{label: "Canada", value: "ca", disabled: true},
            %{label: "United Kingdom", value: "uk"}
          ]
        }
      },
      %Variation{
        id: :prefix,
        attributes: %{name: "prefix", label: "Prefix", options: countries()},
        slots: ["<:prefix><.ar_icon name=\"public\" /></:prefix>"]
      },
      %Variation{
        id: :default_open,
        description: "初始展开选项列表",
        attributes: %{
          name: "default_open",
          label: "Initially open",
          options: countries(),
          default_open: true
        }
      },
      %Variation{
        id: :empty,
        attributes: %{name: "empty", label: "Empty", options: [], empty_text: "No countries"}
      },
      %Variation{
        id: :rtl,
        attributes: %{
          name: "rtl",
          label: "الدولة",
          options: ["الولايات المتحدة", "كندا", "المملكة المتحدة"],
          dir: "rtl"
        }
      }
    ]
  end

  defp countries do
    [
      %{label: "United States", value: "us", icon: "public"},
      %{label: "Canada", value: "ca", icon: "public"},
      %{label: "United Kingdom", value: "uk", icon: "public"}
    ]
  end
end
