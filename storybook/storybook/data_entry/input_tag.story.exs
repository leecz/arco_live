defmodule ArcoLive.Storybook.InputTag do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_input_tag/1
  def container, do: {:div, class: "ar-storybook-input-tag-catalog"}

  def variations do
    [
      %Variation{
        id: :basic,
        attributes: %{
          name: "frameworks",
          label: "Frameworks",
          value: ["Phoenix", "LiveView"],
          allow_clear: true,
          on_change: "change",
          on_add: "add",
          on_remove: "remove"
        }
      },
      %Variation{
        id: :empty,
        attributes: %{
          name: "skills",
          label: "Skills",
          placeholder: "Enter a skill and press Enter",
          hint: "Press Enter, comma, or blur to add."
        }
      },
      %VariationGroup{
        id: :sizes,
        description: "mini、small、default、large",
        variations:
          for size <- ArcoLive.InputTag.input_tag_sizes() do
            %Variation{
              id: String.to_atom(size),
              attributes: %{
                name: "size_#{size}",
                label: String.capitalize(size),
                value: [size],
                size: size
              }
            }
          end
      },
      %Variation{
        id: :unique,
        attributes: %{
          name: "unique",
          label: "Unique tags",
          value: ["Elixir", "Phoenix"],
          unique: true
        }
      },
      %Variation{
        id: :max_tags,
        attributes: %{
          name: "max_tags",
          label: "Maximum 3 tags",
          value: ["One", "Two"],
          max_tags: 3
        }
      },
      %Variation{
        id: :collapsed,
        attributes: %{
          name: "collapsed",
          label: "Collapsed after 2 tags",
          value: ["One", "Two", "Three", "Four"],
          max_tag_count: 2
        }
      },
      %Variation{
        id: :paste,
        attributes: %{
          name: "paste",
          label: "Paste tags",
          placeholder: "Paste one,two,three",
          token_separators: [",", ";"]
        }
      },
      %Variation{
        id: :no_blur_add,
        attributes: %{
          name: "no_blur_add",
          label: "Only add with Enter",
          add_on_blur: false,
          hint: "Pending text is kept on blur."
        }
      },
      %VariationGroup{
        id: :states,
        variations: [
          %Variation{
            id: :disabled,
            attributes: %{name: "disabled", label: "Disabled", value: ["Locked"], disabled: true}
          },
          %Variation{
            id: :readonly,
            attributes: %{
              name: "readonly",
              label: "Readonly",
              value: ["Read only"],
              readonly: true
            }
          },
          %Variation{
            id: :warning,
            attributes: %{name: "warning", label: "Warning", status: "warning"}
          },
          %Variation{
            id: :error,
            attributes: %{
              name: "error",
              label: "Error",
              required: true,
              error: "Add at least one tag."
            }
          }
        ]
      }
    ]
  end
end
