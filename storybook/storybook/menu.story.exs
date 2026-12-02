defmodule ArcoLive.Storybook.Menu do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_menu/1
  def container, do: {:div, class: "ar-storybook-menu-catalog"}

  def variations do
    [
      %Variation{
        id: :basic,
        attributes: %{
          label: "Main navigation",
          items: items(),
          default_open_keys: ["workspace"],
          default_selected_keys: ["guides"],
          on_select: "select",
          on_open_change: "open"
        }
      },
      %Variation{
        id: :horizontal,
        description: "水平顶级菜单，子菜单向下展开，方向键可进入子菜单",
        attributes: %{
          label: "Top navigation",
          items: items(),
          mode: "horizontal",
          default_selected_keys: ["home"],
          on_select: "select",
          on_open_change: "open"
        }
      },
      %Variation{
        id: :dark,
        attributes: %{
          label: "Dark navigation",
          items: items(),
          theme: "dark",
          default_open_keys: ["workspace"],
          default_selected_keys: ["guides"]
        }
      },
      %Variation{
        id: :auto_open,
        attributes: %{label: "Automatically open menu", items: items(), auto_open: true}
      },
      %Variation{
        id: :accordion,
        description: "展开一个子菜单时收起同级子菜单",
        attributes: %{
          label: "Accordion navigation",
          items: items() ++ more_items(),
          accordion: true,
          default_open_keys: ["workspace"],
          on_open_change: "open"
        }
      },
      %Variation{
        id: :collapsed,
        description: "折叠后保留图标，子菜单改为向右弹出",
        attributes: %{
          label: "Collapsible navigation",
          items: items(),
          collapse: true,
          show_collapse_button: true,
          default_selected_keys: ["guides"],
          on_collapse_change: "collapse",
          on_open_change: "open"
        }
      },
      %Variation{
        id: :collapse_toggle,
        attributes: %{
          label: "Collapse toggle",
          items: items(),
          show_collapse_button: true,
          default_open_keys: ["workspace"],
          on_collapse_change: "collapse"
        }
      },
      %Variation{
        id: :groups_and_links,
        attributes: %{
          label: "Workspace links",
          items: [
            %{key: "home", label: "Home", icon: "home", href: "#home"},
            %{type: "separator", key: "home-separator"},
            %{
              type: "group",
              key: "workspace-group",
              label: "Workspace",
              children: [
                %{key: "guides", label: "Guides", icon: "file", href: "#guides"},
                %{key: "settings", label: "Settings", icon: "settings", href: "#settings"}
              ]
            }
          ]
        }
      },
      %Variation{
        id: :disabled,
        attributes: %{
          label: "Disabled menu items",
          items: [
            %{key: "available", label: "Available", icon: "check"},
            %{key: "disabled", label: "Disabled", icon: "close", disabled: true},
            %{
              key: "disabled-submenu",
              label: "Disabled submenu",
              icon: "folder",
              disabled: true,
              children: [%{key: "hidden", label: "Hidden"}]
            }
          ]
        }
      },
      %Variation{
        id: :custom_indent,
        attributes: %{
          label: "Custom indentation",
          items: items(),
          default_open_keys: ["workspace"],
          level_indent: 12
        }
      }
    ]
  end

  defp items do
    [
      %{key: "home", label: "Home", icon: "home"},
      %{
        key: "workspace",
        label: "Workspace",
        icon: "folder",
        children: [
          %{key: "guides", label: "Guides", icon: "file"},
          %{key: "projects", label: "Projects", icon: "file"},
          %{key: "disabled", label: "Disabled", icon: "close", disabled: true}
        ]
      },
      %{key: "settings", label: "Settings", icon: "settings"}
    ]
  end

  defp more_items do
    [
      %{
        key: "reports",
        label: "Reports",
        icon: "file",
        children: [
          %{key: "daily", label: "Daily"},
          %{key: "monthly", label: "Monthly"}
        ]
      }
    ]
  end
end
