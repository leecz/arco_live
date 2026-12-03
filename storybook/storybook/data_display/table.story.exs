defmodule ArcoLive.Storybook.Table do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_table/1
  def layout, do: :one_column
  def imports, do: [{ArcoLive, [ar_button: 1, ar_icon: 1]}]

  def variations do
    [
      %Variation{
        id: :basic,
        attributes: %{rows: rows(), caption: "Member list"},
        slots: [basic_columns()]
      },
      %VariationGroup{
        id: :sizes,
        description: "default、middle、small、mini",
        variations:
          for size <- ArcoLive.Table.table_sizes() do
            %Variation{
              id: String.to_atom(size),
              attributes: %{rows: Enum.take(rows(), 3), size: size},
              slots: [basic_columns()]
            }
          end
      },
      %VariationGroup{
        id: :appearance,
        description: "边框、斑马纹、悬浮反馈和固定布局",
        variations: [
          %Variation{
            id: :borderless,
            attributes: %{rows: rows(), border: false},
            slots: [basic_columns()]
          },
          %Variation{
            id: :cell_borders,
            attributes: %{rows: rows(), border_cell: true},
            slots: [basic_columns()]
          },
          %Variation{
            id: :header_borders,
            attributes: %{rows: rows(), border: [wrapper: true, header_cell: true]},
            slots: [basic_columns()]
          },
          %Variation{
            id: :stripe,
            attributes: %{rows: rows(), stripe: true},
            slots: [basic_columns()]
          },
          %Variation{
            id: :no_hover,
            attributes: %{rows: rows(), hover: false},
            slots: [basic_columns()]
          },
          %Variation{
            id: :no_header,
            attributes: %{rows: Enum.take(rows(), 2), show_header: false},
            slots: [basic_columns()]
          }
        ]
      },
      %Variation{
        id: :alignment_and_ellipsis,
        description: "列宽、对齐和长文本省略",
        attributes: %{rows: rows(), table_layout_fixed: true},
        slots: [
          """
          <:col :let={row} label="Name" width={140}>{row.name}</:col>
          <:col :let={row} label="Salary" width={120} align="right">{row.salary}</:col>
          <:col :let={row} label="Address" ellipsis>{row.address}, with additional long content</:col>
          <:col :let={row} label="Email" ellipsis>{row.email}</:col>
          """
        ]
      },
      %Variation{
        id: :sorting,
        description: "排序事件包含列 key 和下一个 direction；由 LiveView 更新 rows 与 sort_order",
        attributes: %{rows: rows()},
        slots: [
          """
          <:col :let={row} label="Name" key="name" sort="sort" sort_order="ascend">{row.name}</:col>
          <:col :let={row} label="Salary" key="salary" sort="sort" align="right">{row.salary}</:col>
          <:col :let={row} label="Address">{row.address}</:col>
          <:col :let={row} label="Email">{row.email}</:col>
          """
        ]
      },
      %VariationGroup{
        id: :selection,
        description: "复选框和单选框；select_event 携带 key 与 selected",
        variations: [
          %Variation{
            id: :checkbox,
            attributes: %{
              rows: rows(),
              selection: "checkbox",
              selected_rows: ["2"],
              select_event: "select"
            },
            slots: [basic_columns()]
          },
          %Variation{
            id: :radio,
            attributes: %{
              rows: rows(),
              selection: "radio",
              selected_rows: ["3"],
              select_event: "select"
            },
            slots: [basic_columns()]
          },
          %Variation{
            id: :disabled_row,
            attributes: %{
              rows: rows(),
              selection: "checkbox",
              select_event: "select",
              row_selectable: {:eval, ~s|fn row -> row.id != "4" end|}
            },
            slots: [basic_columns()]
          }
        ]
      },
      %Variation{
        id: :expandable,
        description: "点击展开按钮即时切换；也可通过 row_toggle 改为服务端受控",
        attributes: %{
          rows: rows(),
          expanded_rows: ["1"],
          row_expandable: {:eval, ~s|fn row -> row.id != "4" end|}
        },
        slots: [
          basic_columns(),
          """
          <:expanded_content :let={row}>
            <div>More information about {row.name}: {row.address}, {row.email}</div>
          </:expanded_content>
          """
        ]
      },
      %Variation{
        id: :scroll_and_fixed_columns,
        description: "横向/纵向滚动、粘性表头和左右固定列",
        attributes: %{rows: rows(), scroll: [x: 1200, y: 240]},
        slots: [
          """
          <:col :let={row} label="Name" width={140} fixed="left">{row.name}</:col>
          <:col :let={row} label="Address" width={320}>{row.address}</:col>
          <:col :let={row} label="Email" width={260}>{row.email}</:col>
          <:col :let={row} label="Department" width={180}>Design</:col>
          <:col :let={row} label="Location" width={180}>London</:col>
          <:col :let={row} label="Salary" width={120} fixed="right" align="right">{row.salary}</:col>
          """
        ]
      },
      %VariationGroup{
        id: :states,
        description: "空数据、定制空状态和加载状态",
        variations: [
          %Variation{id: :empty, attributes: %{rows: []}, slots: [basic_columns()]},
          %Variation{
            id: :custom_empty,
            attributes: %{rows: []},
            slots: [
              basic_columns(),
              """
              <:empty>
                <div style="padding: 32px; text-align: center;">
                  <.ar_icon name="empty" size={40} />
                  <div>No matching members</div>
                </div>
              </:empty>
              """
            ]
          },
          %Variation{
            id: :loading,
            attributes: %{rows: rows(), loading: true, loading_text: "Loading members"},
            slots: [basic_columns()]
          }
        ]
      },
      %Variation{
        id: :summary_and_footer,
        attributes: %{rows: rows()},
        slots: [
          basic_columns(),
          "<:summary :let={rows}>Total: {length(rows)} members</:summary>",
          "<:footer>Data updated today</:footer>"
        ]
      },
      %Variation{
        id: :actions,
        attributes: %{rows: Enum.take(rows(), 3)},
        slots: [
          """
          <:col :let={row} label="Name">{row.name}</:col>
          <:col :let={row} label="Email">{row.email}</:col>
          <:col :let={row} label="Actions" align="right">
            <.ar_button variant="text" size="small" aria-label={"Edit \#{row.name}"}>Edit</.ar_button>
            <.ar_button variant="text" size="small" status="danger" aria-label={"Delete \#{row.name}"}>Delete</.ar_button>
          </:col>
          """
        ]
      },
      %Variation{
        id: :rtl,
        attributes: %{rows: Enum.take(rows(), 3), dir: "rtl"},
        slots: [basic_columns()]
      }
    ]
  end

  defp rows do
    [
      %{
        id: "1",
        name: "Jane Doe",
        salary: 23000,
        address: "32 Park Road, London",
        email: "jane.doe@example.com"
      },
      %{
        id: "2",
        name: "Alisa Ross",
        salary: 25000,
        address: "35 Park Road, London",
        email: "alisa.ross@example.com"
      },
      %{
        id: "3",
        name: "Kevin Sandra",
        salary: 22000,
        address: "31 Park Road, London",
        email: "kevin.sandra@example.com"
      },
      %{
        id: "4",
        name: "Ed Hellen",
        salary: 17000,
        address: "42 Park Road, London",
        email: "ed.hellen@example.com"
      },
      %{
        id: "5",
        name: "William Smith",
        salary: 27000,
        address: "62 Park Road, London",
        email: "william.smith@example.com"
      }
    ]
  end

  defp basic_columns do
    """
    <:col :let={row} label="Name">{row.name}</:col>
    <:col :let={row} label="Salary" align="right">{row.salary}</:col>
    <:col :let={row} label="Address">{row.address}</:col>
    <:col :let={row} label="Email">{row.email}</:col>
    """
  end
end
