defmodule ArcoLive.Storybook.Tabs do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_tabs/1
  def layout, do: :one_column
  def container, do: {:div, class: "ar-storybook-tabs-catalog"}
  def imports, do: [{ArcoLive, [ar_button: 1]}]

  def variations do
    [
      %Variation{
        id: :basic,
        attributes: %{
          label: "Account settings",
          default_active: "general",
          on_change: "change",
          on_tab_click: "tab_click"
        },
        slots: [basic_tabs()]
      },
      %VariationGroup{
        id: :variants,
        description: "line、card、card-gutter、text、rounded、capsule",
        variations:
          for variant <- ArcoLive.Tabs.tabs_variants() do
            %Variation{
              id: String.to_atom(variant),
              attributes: %{label: "#{variant} tabs", variant: variant},
              slots: [basic_tabs()]
            }
          end
      },
      %VariationGroup{
        id: :sizes,
        description: "mini、small、default、large",
        variations:
          for size <- ArcoLive.Tabs.tabs_sizes() do
            %Variation{
              id: String.to_atom(size),
              attributes: %{label: "#{size} tabs", size: size},
              slots: [basic_tabs()]
            }
          end
      },
      %VariationGroup{
        id: :positions,
        description: "top、bottom、left、right；纵向页签使用上下方向键",
        variations:
          for position <- ArcoLive.Tabs.tabs_positions() do
            %Variation{
              id: String.to_atom(position),
              attributes: %{label: "#{position} tabs", position: position},
              slots: [basic_tabs()]
            }
          end
      },
      %Variation{
        id: :icons,
        attributes: %{label: "Settings with icons"},
        slots: [
          """
          <:tab key="home" title="Home" icon="home">Home page settings.</:tab>
          <:tab key="profile" title="Profile" icon="user">Profile settings.</:tab>
          <:tab key="preferences" title="Preferences" icon="settings">Preference settings.</:tab>
          """
        ]
      },
      %Variation{
        id: :disabled,
        description: "禁用页签不可选中，方向键会跳过",
        attributes: %{label: "Tabs with a disabled item"},
        slots: [
          """
          <:tab key="general" title="General">General settings.</:tab>
          <:tab key="security" title="Security" disabled>Security settings.</:tab>
          <:tab key="notifications" title="Notifications">Notification settings.</:tab>
          """
        ]
      },
      %Variation{
        id: :controlled,
        description: "active 由 LiveView 管理，切换时发送 change 事件",
        attributes: %{
          label: "Controlled tabs",
          active: "security",
          on_change: "change"
        },
        slots: [basic_tabs()]
      },
      %Variation{
        id: :manual,
        description: "方向键仅移动焦点，Enter 或 Space 才激活页签",
        attributes: %{
          label: "Manually activated tabs",
          activation: "manual",
          on_change: "change"
        },
        slots: [basic_tabs()]
      },
      %Variation{
        id: :editable,
        description: "点击关闭图标或按 Delete 发送 close；新增按钮发送 add",
        attributes: %{
          label: "Editable documents",
          variant: "card-gutter",
          editable: true,
          active: "two",
          on_change: "change",
          on_close: "close",
          on_add: "add"
        },
        slots: [
          """
          <:tab key="one" title="Document 1">Document one.</:tab>
          <:tab key="two" title="Document 2">Document two.</:tab>
          <:tab key="three" title="Permanent" closable={false}>This tab cannot be closed.</:tab>
          """
        ]
      },
      %Variation{
        id: :extra,
        attributes: %{label: "Tabs with extra actions"},
        slots: [
          basic_tabs(),
          """
          <:extra><.ar_button size="small" label="Action" /></:extra>
          """
        ]
      },
      %Variation{
        id: :without_header_padding,
        attributes: %{label: "Flush tabs", header_padding: false},
        slots: [basic_tabs()]
      },
      %Variation{
        id: :overflow,
        description: "页签保持单行并支持横向滚动，选中项自动进入可见区域",
        attributes: %{label: "Overflowing tabs", class: "ar-storybook-tabs-overflow"},
        slots: [overflow_tabs()]
      }
    ]
  end

  defp basic_tabs do
    """
    <:tab key="general" title="General">General account settings.</:tab>
    <:tab key="security" title="Security">Password and security settings.</:tab>
    <:tab key="notifications" title="Notifications">Notification preferences.</:tab>
    """
  end

  defp overflow_tabs do
    for index <- 1..12, into: "" do
      ~s(<:tab key="tab-#{index}" title="Tab #{index}">Content for tab #{index}.</:tab>\n)
    end
  end
end
