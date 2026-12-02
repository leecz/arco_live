defmodule ArcoLive.InputTag do
  @moduledoc """
  Renders an Arco styled multi-value tag input using `ArcoLive.Tag`.

  Native text input handles token creation and paste splitting. Repeated hidden
  inputs preserve form submission while the hook manages local values, removal,
  clear, keyboard interaction, collapsed tags, and LiveView synchronization.
  """

  use Phoenix.Component

  import ArcoLive.Icon, only: [icon: 1]
  import ArcoLive.Tag, only: [tag: 1]

  alias Phoenix.HTML.FormField

  @input_tag_sizes ~w(mini small default large)
  @input_tag_statuses ~w(error warning)

  def input_tag_sizes, do: @input_tag_sizes
  def input_tag_statuses, do: @input_tag_statuses

  attr(:id, :string, required: true, doc: "Unique input ID used for labels and the hook.")
  attr(:field, FormField, default: nil, doc: "A Phoenix form field used to derive input assigns.")

  attr(:name, :string,
    default: nil,
    doc: "Hidden input name. Values are submitted as a repeated list."
  )

  attr(:value, :list, default: [], doc: "Selected string tags or maps with value/label/closable.")
  attr(:label, :string, default: nil, doc: "Visible label associated with the text input.")
  attr(:placeholder, :string, default: "请输入", doc: "Text shown when no tag is selected.")
  attr(:hint, :string, default: nil, doc: "Persistent helper text linked to the input.")
  attr(:error, :string, default: nil, doc: "Error message displayed below the input.")
  attr(:errors, :list, default: nil, doc: "Error messages, typically derived from a form field.")
  attr(:show_error_message, :boolean, default: true, doc: "Shows the first error message.")

  attr(:size, :string,
    values: @input_tag_sizes,
    default: "default",
    doc: "Controls wrapper height, padding, and tag dimensions."
  )

  attr(:status, :string,
    values: ["default" | @input_tag_statuses],
    default: "default",
    doc: "Applies error or warning styling."
  )

  attr(:disabled, :boolean, default: false, doc: "Disables all input and tag actions.")
  attr(:readonly, :boolean, default: false, doc: "Prevents editing without disabling focus.")
  attr(:required, :boolean, default: false, doc: "Requires at least one tag on form submission.")

  attr(:show_required, :boolean,
    default: true,
    doc: "Shows a required indicator next to the label."
  )

  attr(:allow_clear, :boolean, default: false, doc: "Shows a button that removes all tags.")
  attr(:clear_label, :string, default: "清除全部标签", doc: "Accessible clear-all button label.")
  attr(:unique, :boolean, default: false, doc: "Prevents adding duplicate tags.")
  attr(:max_tags, :integer, default: nil, doc: "Maximum number of tags allowed.")

  attr(:max_tag_count, :integer,
    default: nil,
    doc: "Maximum tags shown before collapsing the remainder behind a count button."
  )

  attr(:add_on_blur, :boolean, default: true, doc: "Adds the pending text as a tag on blur.")
  attr(:split, :boolean, default: true, doc: "Splits pasted text using `token_separators`.")

  attr(:token_separators, :list,
    default: [","],
    doc: "Strings that split pasted or typed text into tags."
  )

  attr(:expand_label, :string, default: "展开全部", doc: "Accessible expand button label.")
  attr(:collapse_label, :string, default: "收起", doc: "Accessible collapse button label.")
  attr(:on_change, :string, default: nil, doc: "LiveView event with `value` and `reason`.")
  attr(:on_add, :string, default: nil, doc: "LiveView event with the added tag `value`.")
  attr(:on_remove, :string, default: nil, doc: "LiveView event with removed `value` and `index`.")

  attr(:on_clear, :string,
    default: nil,
    doc: "LiveView event emitted after all tags are cleared."
  )

  attr(:on_input_change, :string,
    default: nil,
    doc: "LiveView event with the current input text."
  )

  attr(:rest, :global, doc: "Additional HTML attributes for the input container.")

  slot(:prefix, doc: "Icon or text rendered inside the wrapper before the tags.")
  slot(:suffix, doc: "Icon or text rendered inside the wrapper after the input.")

  def input_tag(%{field: %FormField{} = field} = assigns) do
    assigns
    |> assign(:field, nil)
    |> assign(:id, Map.get(assigns, :id) || field.id)
    |> assign(:name, assigns.name || field.name)
    |> assign(:value, assigns.value || field.value || [])
    |> assign(:errors, Enum.map(field.errors, fn {message, _opts} -> message end))
    |> input_tag()
  end

  def input_tag(assigns) do
    validate_count!(assigns.max_tags, "max_tags")
    validate_count!(assigns.max_tag_count, "max_tag_count")

    {class, rest} = Map.pop(assigns.rest, :class)
    {custom_style, rest} = Map.pop(rest, :style)
    {direction, rest} = Map.pop(rest, :dir)
    tags = Enum.map(assigns.value, &normalize_tag/1)
    values = Enum.map(tags, & &1.value)
    errors = assigns.errors || []
    message = assigns.error || List.first(errors)
    show_message = not is_nil(message) && assigns.show_error_message
    status = if message, do: "error", else: assigns.status

    describedby =
      [
        assigns.hint && !show_message && "#{assigns.id}-hint",
        show_message && "#{assigns.id}-error"
      ]
      |> Enum.filter(& &1)
      |> Enum.join(" ")

    assigns =
      assigns
      |> assign(:rest, rest)
      |> assign(:class, ["ar-input-tag", class])
      |> assign(:style, custom_style)
      |> assign(:direction, direction)
      |> assign(:tags, tags)
      |> assign(:values, values)
      |> assign(:encoded_value, encode_values(values))
      |> assign(:form_name, form_name(assigns.name))
      |> assign(:message, message)
      |> assign(:show_message, show_message)
      |> assign(:status, status)
      |> assign(:describedby, if(describedby == "", do: nil, else: describedby))
      |> assign(:clear_hidden, values == [] || assigns.disabled || assigns.readonly)

    ~H"""
    <div
      id={@id}
      class={@class}
      style={@style}
      dir={@direction}
      data-size={@size}
      data-status={@status}
      data-disabled={to_string(@disabled)}
      data-readonly={to_string(@readonly)}
      data-required={to_string(@required)}
      data-value={@encoded_value}
      data-name={@form_name}
      data-unique={to_string(@unique)}
      data-max-tags={@max_tags}
      data-max-tag-count={@max_tag_count}
      data-add-on-blur={to_string(@add_on_blur)}
      data-split={to_string(@split)}
      data-token-separators={
        @token_separators |> Enum.map(&URI.encode_www_form/1) |> Enum.join("\u001F")
      }
      data-expand-label={@expand_label}
      data-collapse-label={@collapse_label}
      data-on-change={@on_change}
      data-on-add={@on_add}
      data-on-remove={@on_remove}
      data-on-clear={@on_clear}
      data-on-input-change={@on_input_change}
      phx-hook="ArcoLiveInputTag"
      {@rest}
    >
      <label :if={@label} for={"#{@id}-input"} class="ar-input-tag-label">
        <span>{@label}</span>
        <span :if={@required && @show_required} class="ar-input-tag-required" aria-hidden="true">*</span>
      </label>
      <div :if={@hint && !@show_message} id={"#{@id}-hint"} class="ar-input-tag-hint">{@hint}</div>
      <div :for={value <- @values} :if={@form_name} hidden>
        <input type="hidden" name={@form_name} value={value} data-part="hidden-input" />
      </div>
      <div class="ar-input-tag-control" data-part="control">
        <span :if={@prefix != []} class="ar-input-tag-prefix">{render_slot(@prefix)}</span>
        <div class="ar-input-tag-tags" data-part="tags">
          <.tag
            :for={{tag, index} <- Enum.with_index(@tags)}
            id={"#{@id}-tag-#{index}"}
            label={tag.label}
            size="small"
            bordered={true}
            closable={tag.closable && !@disabled && !@readonly}
            close_label={"删除标签 #{tag.label}"}
            data-index={index}
            data-tag-value={tag.value}
            data-collapsed={to_string(@max_tag_count && index >= @max_tag_count)}
          />
          <button
            :if={@max_tag_count && length(@tags) > @max_tag_count}
            type="button"
            class="ar-input-tag-expander"
            aria-label={@expand_label}
            data-part="expander"
          >
            +{length(@tags) - @max_tag_count}
          </button>
          <input
            id={"#{@id}-input"}
            class="ar-input-tag-input"
            type="text"
            placeholder={if @values == [], do: @placeholder}
            required={@required && @values == []}
            disabled={@disabled}
            readonly={@readonly}
            aria-invalid={@status == "error" && "true"}
            aria-describedby={@describedby}
            aria-label={@placeholder}
            autocomplete="off"
            data-part="input"
          />
        </div>
        <span :if={@suffix != []} class="ar-input-tag-suffix">{render_slot(@suffix)}</span>
        <button
          :if={@allow_clear && !@disabled && !@readonly}
          type="button"
          class="ar-input-tag-clear"
          aria-label={@clear_label}
          hidden={@clear_hidden}
          data-part="clear"
        >
          <.icon name="close_circle_fill" />
        </button>
      </div>
      <div
        :if={@show_message}
        id={"#{@id}-error"}
        class="ar-input-tag-message ar-input-tag-error-message"
        role="alert"
      >
        {@message}
      </div>
    </div>
    """
  end

  defp normalize_tag(value) when is_binary(value),
    do: %{value: value, label: value, closable: true}

  defp normalize_tag(%{value: value} = tag) do
    %{
      value: to_string(value),
      label: to_string(Map.get(tag, :label, value)),
      closable: Map.get(tag, :closable, true)
    }
  end

  defp normalize_tag(value),
    do: %{value: to_string(value), label: to_string(value), closable: true}

  defp encode_values(values) do
    Enum.map_join(values, "\u001F", &URI.encode_www_form/1)
  end

  defp form_name(nil), do: nil
  defp form_name(name), do: if(String.ends_with?(name, "[]"), do: name, else: name <> "[]")

  defp validate_count!(nil, _attribute), do: :ok

  defp validate_count!(value, attribute) when not is_integer(value) or value <= 0 do
    raise ArgumentError, "ArcoLive.InputTag #{attribute} must be a positive integer"
  end

  defp validate_count!(_value, _attribute), do: :ok
end
