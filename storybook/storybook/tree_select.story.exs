defmodule ArcoLive.Storybook.TreeSelect do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_tree_select/1
  def container, do: {:div, class: "ar-storybook-tree-select-catalog"}

  def variations do
    [
      %Variation{
        id: :basic,
        attributes: %{
          name: "category",
          label: "分类",
          nodes: nodes(),
          value: "guides",
          expanded_keys: ["documents"],
          default_open: true,
          allow_clear: true,
          on_value_change: "change"
        }
      },
      %Variation{
        id: :multiple,
        description: "多选节点以标签显示，弹层保持展开",
        attributes: %{
          name: "categories",
          label: "分类",
          nodes: nodes(),
          mode: "multiple",
          value: ["guides", "downloads"],
          expanded_keys: ["documents"],
          allow_clear: true,
          on_value_change: "change"
        }
      },
      %Variation{
        id: :searchable,
        description: "本地搜索保留匹配节点及其祖先，并发送搜索事件",
        attributes: %{
          name: "search_category",
          label: "搜索分类",
          nodes: nodes(),
          show_search: true,
          expanded_keys: ["documents"],
          on_search: "search",
          on_input_value_change: "input_change"
        }
      },
      %Variation{
        id: :checkable,
        description: "父子级联复选，事件和表单仅返回叶子节点",
        attributes: %{
          name: "check_categories",
          label: "复选分类",
          nodes: nodes(),
          mode: "multiple",
          tree_checkable: true,
          tree_checked_strategy: "child",
          expanded_keys: ["documents"],
          on_value_change: "change"
        }
      },
      %Variation{
        id: :max_tags,
        description: "最多显示一个标签，其余折叠为 +N，标签可单独删除",
        attributes: %{
          name: "limited_categories",
          label: "分类",
          nodes: nodes(),
          mode: "multiple",
          value: ["guides", "downloads"],
          max_tag_count: 1,
          on_value_change: "change",
          on_deselect: "deselect"
        }
      },
      %Variation{
        id: :label_in_value,
        description: "事件值包含 value 和 label，自定义节点与底部内容",
        attributes: %{
          name: "label_category",
          label: "分类",
          nodes: nodes(),
          value: %{value: "guides", label: "指南"},
          label_in_value: true,
          expanded_keys: ["documents"],
          on_value_change: "change"
        },
        slots: [
          "<:node :let={node}>{node.label} · L{node.level}</:node>",
          "<:footer>自定义下拉底部</:footer>"
        ]
      },
      %Variation{
        id: :remote,
        description: "远程节点加载状态及加载事件",
        attributes: %{
          name: "remote",
          label: "远程分类",
          nodes: [%{key: "remote", label: "远程节点", is_leaf: false}],
          loading_keys: [],
          on_load_more: "load"
        }
      },
      %Variation{
        id: :controlled_open,
        description: "由 open 控制弹层，并监听可见性变化",
        attributes: %{
          name: "controlled",
          label: "受控弹层",
          nodes: nodes(),
          open: false,
          on_visible_change: "visible_change"
        }
      },
      %VariationGroup{
        id: :sizes,
        description: "mini、small、default、large",
        variations:
          for size <- ArcoLive.TreeSelect.tree_select_sizes() do
            %Variation{
              id: String.to_atom(size),
              attributes: %{
                name: "category_#{size}",
                label: String.capitalize(size),
                nodes: nodes(),
                value: "guides",
                expanded_keys: ["documents"],
                size: size
              }
            }
          end
      },
      %VariationGroup{
        id: :statuses,
        description: "warning、error、loading 和错误消息",
        variations: [
          %Variation{
            id: :warning,
            attributes: %{name: "warning", label: "Warning", nodes: nodes(), status: "warning"}
          },
          %Variation{
            id: :error,
            attributes: %{name: "error", label: "Error", nodes: nodes(), status: "error"}
          },
          %Variation{
            id: :loading,
            attributes: %{name: "loading", label: "Loading", nodes: nodes(), loading: true}
          },
          %Variation{
            id: :error_message,
            attributes: %{
              name: "required_category",
              label: "Required category",
              nodes: nodes(),
              error: "请选择分类",
              required: true
            }
          }
        ]
      },
      %Variation{
        id: :empty,
        attributes: %{name: "empty", label: "Empty", nodes: []}
      },
      %Variation{
        id: :disabled,
        attributes: %{
          name: "disabled",
          label: "Disabled",
          nodes: nodes(),
          value: "guides",
          disabled: true
        }
      },
      %Variation{
        id: :rtl,
        attributes: %{
          name: "rtl",
          label: "分类",
          nodes: nodes(),
          value: "guides",
          expanded_keys: ["documents"],
          dir: "rtl"
        }
      }
    ]
  end

  defp nodes do
    [
      %{
        key: "documents",
        label: "文档",
        icon: "folder",
        children: [%{key: "guides", label: "指南", icon: "file"}]
      },
      %{key: "downloads", label: "下载", icon: "folder"}
    ]
  end
end
