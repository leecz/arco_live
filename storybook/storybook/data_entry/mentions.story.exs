defmodule ArcoLive.Storybook.Mentions do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_mentions/1
  def container, do: {:iframe, style: "height: 520px"}

  def variations do
    [
      %Variation{
        id: :basic,
        description: "输入 @ 唤起成员建议，支持方向键、Enter 和鼠标选择",
        attributes: %{
          name: "comment",
          label: "Comment",
          options: teammates(),
          placeholder: "Type @ to mention a teammate",
          hint: "Selecting a suggestion only replaces the active mention.",
          on_search: "search",
          on_select: "select",
          on_change: "change",
          on_open_change: "visibility"
        }
      },
      %Variation{
        id: :multiple_prefixes,
        description: "使用 @ 或 # 触发候选列表",
        attributes: %{
          name: "message",
          label: "People and topics",
          options: teammates() ++ topics(),
          prefix: ["@", "#"],
          placeholder: "Try @al or #ph",
          on_search: "search",
          on_select: "select"
        }
      },
      %Variation{
        id: :multiline,
        description: "在正文中提及，保留前后文本并允许垂直调整输入框高度",
        attributes: %{
          name: "review",
          label: "Review",
          value: "Hello @alice\nPlease review the latest changes.",
          options: teammates(),
          rows: 4,
          resize: "vertical"
        }
      },
      %Variation{
        id: :rich_options,
        description: "候选项支持图标、说明和独立禁用状态",
        attributes: %{
          name: "assignee",
          label: "Assignee",
          options: [
            %{value: "alice", label: "Alice Chen", description: "Product design", icon: "user"},
            %{value: "alex", label: "Alex Wong", description: "Engineering", icon: "user"},
            %{value: "bob", label: "Bob Smith", description: "Quality assurance", icon: "user"},
            %{
              value: "carol",
              label: "Carol Jones",
              description: "Currently unavailable",
              disabled: true
            }
          ],
          placeholder: "Mention someone with @"
        }
      },
      %Variation{
        id: :clearable_word_limit,
        description: "复用一致的清空按钮和原生 maxlength 约束",
        attributes: %{
          name: "clearable",
          label: "Clearable with word limit",
          value: "Hello @alice",
          options: teammates(),
          allow_clear: true,
          max_length: 120,
          show_word_limit: true,
          rows: 3,
          on_change: "change",
          on_clear: "clear"
        }
      },
      %VariationGroup{
        id: :filtering,
        description: "默认大小写不敏感，可启用严格匹配或关闭本地过滤",
        variations: [
          %Variation{
            id: :case_insensitive,
            attributes: %{
              name: "insensitive",
              label: "Case insensitive",
              options: teammates(),
              placeholder: "Try @AL"
            }
          },
          %Variation{
            id: :strict,
            attributes: %{
              name: "strict",
              label: "Strict",
              options: teammates(),
              placeholder: "Try @AL",
              strict: true
            }
          },
          %Variation{
            id: :unfiltered,
            attributes: %{
              name: "unfiltered",
              label: "Always show all options",
              options: teammates(),
              filter_option: false,
              placeholder: "Type @ followed by anything"
            }
          }
        ]
      },
      %VariationGroup{
        id: :sizes,
        description: "mini、small、default、large",
        variations:
          for size <- ArcoLive.Mentions.mentions_sizes() do
            %Variation{
              id: String.to_atom(size),
              attributes: %{
                name: "size_#{size}",
                label: String.capitalize(size),
                options: teammates(),
                value: "Hello @alice",
                size: size
              }
            }
          end
      },
      %VariationGroup{
        id: :states,
        description: "禁用、只读、加载、必填、警告和错误状态",
        variations: [
          %Variation{
            id: :disabled,
            attributes: %{
              name: "disabled",
              label: "Disabled",
              options: teammates(),
              value: "Hello @alice",
              disabled: true
            }
          },
          %Variation{
            id: :readonly,
            attributes: %{
              name: "readonly",
              label: "Readonly",
              options: teammates(),
              value: "Hello @alice",
              readonly: true
            }
          },
          %Variation{
            id: :loading,
            attributes: %{
              name: "loading",
              label: "Loading suggestions",
              options: teammates(),
              loading: true
            }
          },
          %Variation{
            id: :required,
            attributes: %{
              name: "required",
              label: "Required",
              options: teammates(),
              required: true
            }
          },
          %Variation{
            id: :warning,
            attributes: %{
              name: "warning",
              label: "Warning",
              options: teammates(),
              status: "warning"
            }
          },
          %Variation{
            id: :error,
            attributes: %{
              name: "error",
              label: "Comment",
              options: teammates(),
              error: "Enter a comment before submitting."
            }
          }
        ]
      },
      %Variation{
        id: :custom_split,
        description: "使用逗号作为选中项与相邻正文之间的分隔符",
        attributes: %{
          name: "custom_split",
          label: "Custom separator",
          options: teammates(),
          split: ",",
          placeholder: "Type @al and select a person"
        }
      },
      %Variation{
        id: :no_default_active,
        description: "不自动高亮首项，此时 Enter 保留原生换行行为",
        attributes: %{
          name: "no_default_active",
          label: "No default active option",
          options: teammates(),
          default_active_first_option: false,
          rows: 2
        }
      },
      %Variation{
        id: :top_position,
        description: "向上展开、右对齐且不与输入框等宽",
        attributes: %{
          name: "top_position",
          label: "Top end",
          options: teammates(),
          position: "tr",
          align_textarea: false,
          style: "margin-block-start: 260px"
        }
      },
      %Variation{
        id: :empty,
        description: "输入 @ 后展示自定义无结果内容",
        attributes: %{
          name: "empty",
          label: "No suggestions",
          options: [],
          empty_text: "No teammates found"
        }
      }
    ]
  end

  defp teammates do
    ["alice", "alex", "bob", "carol", "david"]
  end

  defp topics do
    ["phoenix", "liveview", "elixir", "ecto"]
  end
end
