defmodule ArcoLive.Storybook.AutoComplete do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_auto_complete/1
  def container, do: {:iframe, style: "height: 420px"}
  def imports, do: [{ArcoLive, [ar_icon: 1]}]

  def variations do
    [
      %Variation{
        id: :basic,
        description: "输入时过滤建议，也可以使用方向键和 Enter 选择",
        attributes: %{
          name: "language",
          label: "Language",
          options: languages(),
          placeholder: "Type a programming language",
          hint: "Free-form text is allowed.",
          on_search: "search",
          on_select: "select",
          on_change: "change"
        }
      },
      %Variation{
        id: :clearable,
        description: "复用 Input 的本地清空按钮，并同步清空建议筛选",
        attributes: %{
          name: "clearable_language",
          label: "Clearable",
          options: languages(),
          value: "Elixir",
          allow_clear: true,
          on_search: "search",
          on_change: "change",
          on_clear: "clear"
        }
      },
      %VariationGroup{
        id: :filtering,
        description: "默认大小写不敏感；strict 启用大小写敏感匹配",
        variations: [
          %Variation{
            id: :case_insensitive,
            attributes: %{
              name: "insensitive",
              label: "Case insensitive",
              options: languages(),
              placeholder: "Try lowercase elixir"
            }
          },
          %Variation{
            id: :strict,
            attributes: %{
              name: "strict",
              label: "Strict",
              options: languages(),
              placeholder: "Try lowercase elixir",
              strict: true
            }
          },
          %Variation{
            id: :unfiltered,
            attributes: %{
              name: "unfiltered",
              label: "Always show all options",
              options: languages(),
              filter_option: false
            }
          }
        ]
      },
      %Variation{
        id: :rich_options,
        description: "选项可包含图标、说明和独立禁用状态",
        attributes: %{
          name: "framework",
          label: "Framework",
          options: [
            %{
              value: "phoenix",
              label: "Phoenix",
              description: "Elixir web framework",
              icon: "public"
            },
            %{
              value: "liveview",
              label: "LiveView",
              description: "Real-time server-rendered UI",
              icon: "code"
            },
            %{value: "ecto", label: "Ecto", description: "Database wrapper", icon: "apps"},
            %{value: "legacy", label: "Legacy", description: "Unavailable", disabled: true}
          ],
          on_select: "select"
        }
      },
      %VariationGroup{
        id: :sizes,
        description: "mini、small、default、large",
        variations:
          for size <- ArcoLive.AutoComplete.auto_complete_sizes() do
            %Variation{
              id: String.to_atom(size),
              attributes: %{
                name: "size_#{size}",
                label: String.capitalize(size),
                options: languages(),
                value: "Elixir",
                size: size
              }
            }
          end
      },
      %VariationGroup{
        id: :states,
        description: "禁用、只读、加载、必填和错误状态",
        variations: [
          %Variation{
            id: :disabled,
            attributes: %{
              name: "disabled",
              label: "Disabled",
              options: languages(),
              value: "Elixir",
              disabled: true
            }
          },
          %Variation{
            id: :readonly,
            attributes: %{
              name: "readonly",
              label: "Readonly",
              options: languages(),
              value: "Elixir",
              readonly: true
            }
          },
          %Variation{
            id: :loading,
            attributes: %{
              name: "loading",
              label: "Loading suggestions",
              options: languages(),
              loading: true
            }
          },
          %Variation{
            id: :required,
            attributes: %{
              name: "required",
              label: "Required",
              options: languages(),
              required: true
            }
          },
          %Variation{
            id: :error,
            attributes: %{
              name: "error",
              label: "Language",
              options: languages(),
              error: "Select a supported language."
            }
          }
        ]
      },
      %Variation{
        id: :default_open,
        description: "初始展开并默认高亮第一个可用选项",
        attributes: %{
          name: "default_open",
          label: "Initially open",
          options: languages(),
          default_open: true
        }
      },
      %Variation{
        id: :no_default_active,
        description: "打开时不自动高亮首项，按方向键后开始导航",
        attributes: %{
          name: "no_default_active",
          label: "No default active option",
          options: languages(),
          default_active_first_option: false,
          default_open: true
        }
      },
      %Variation{
        id: :keep_open,
        description: "选择后保留下拉列表",
        attributes: %{
          name: "keep_open",
          label: "Keep open after selection",
          options: languages(),
          close_on_select: false,
          default_open: true
        }
      },
      %Variation{
        id: :empty,
        attributes: %{
          name: "empty",
          label: "No suggestions",
          options: [],
          empty_text: "No matching languages",
          default_open: true
        }
      },
      %Variation{
        id: :prefix,
        attributes: %{
          name: "prefix",
          label: "With prefix and suffix",
          options: languages()
        },
        slots: [
          "<:prefix><.ar_icon name=\"search\" /></:prefix>",
          "<:suffix><.ar_icon name=\"down\" /></:suffix>"
        ]
      }
    ]
  end

  defp languages do
    ["Elixir", "Erlang", "JavaScript", "TypeScript", "Python", "Ruby"]
  end
end
