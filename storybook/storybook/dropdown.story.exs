defmodule ArcoLive.Storybook.Dropdown do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_dropdown/1
  def container, do: {:div, class: "ar-storybook-dropdown-catalog"}
  def imports, do: [{ArcoLive, [ar_button: 1]}]

  def variations do
    [
      %Variation{
        id: :basic,
        attributes: %{
          label: "Actions",
          items: items(),
          trigger: "click",
          on_select: "select",
          on_open_change: "open"
        }
      },
      %Variation{
        id: :hover,
        attributes: %{label: "Hover actions", items: items(), trigger: "hover"}
      },
      %VariationGroup{
        id: :placements,
        description: "bl、bottom、br、tl、top、tr，默认展开用于检查方位",
        variations:
          for placement <- ArcoLive.Dropdown.dropdown_placements() do
            %Variation{
              id: String.to_atom(placement),
              attributes: %{
                label: placement,
                items: items(),
                trigger: "click",
                placement: placement,
                default_open: true
              }
            }
          end
      },
      %Variation{
        id: :icon_only,
        attributes: %{label: "More actions", items: items(), icon_only: true, trigger: "click"}
      },
      %Variation{
        id: :custom_trigger,
        attributes: %{label: "Custom trigger", items: items(), trigger: "click"},
        slots: ["<:trigger_content><strong>Custom trigger</strong></:trigger_content>"]
      },
      %Variation{
        id: :footer,
        attributes: %{label: "With footer", items: items(), trigger: "click"},
        slots: [
          "<:footer><.ar_button size=\"small\" variant=\"text\" label=\"Create item\" /></:footer>"
        ]
      },
      %Variation{
        id: :keep_open,
        attributes: %{
          label: "Keep open after selection",
          items: items(),
          trigger: "click",
          close_on_select: false
        }
      },
      %Variation{
        id: :dark,
        attributes: %{label: "Dark menu", items: items(), theme: "dark", trigger: "click"}
      },
      %Variation{
        id: :disabled,
        attributes: %{label: "Disabled", items: items(), disabled: true}
      }
    ]
  end

  defp items do
    [
      %{key: "edit", label: "Edit", icon: "edit"},
      %{key: "duplicate", label: "Duplicate", icon: "file"},
      %{type: "separator", key: "separator"},
      %{key: "delete", label: "Delete", disabled: true}
    ]
  end
end
