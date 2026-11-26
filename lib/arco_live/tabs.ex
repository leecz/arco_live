defmodule ArcoLive.Tabs do
  @moduledoc """
  Renders Arco styled tabs with LiveView-owned content and accessible keyboard interaction.

  Define tabs and their panels with repeated `tab` slots. Selection follows focus by
  default; set `activation="manual"` when changing a panel has a noticeable cost.
  The `ArcoLiveTabs` hook provides immediate feedback and emits optional LiveView events.
  """

  use Phoenix.Component

  import ArcoLive.Icon, only: [icon: 1]

  @tabs_variants ~w(line card card-gutter text rounded capsule)
  @tabs_sizes ~w(mini small default large)
  @tabs_positions ~w(top bottom left right)
  @tabs_activations ~w(automatic manual)

  def tabs_variants, do: @tabs_variants
  def tabs_sizes, do: @tabs_sizes
  def tabs_positions, do: @tabs_positions
  def tabs_activations, do: @tabs_activations

  attr(:id, :string, required: true, doc: "Unique root ID used for tab and panel IDs.")
  attr(:label, :string, default: "标签页", doc: "Accessible name for the tab list.")

  attr(:active, :any,
    default: nil,
    doc: "Controlled active tab key. Nil allows local interaction and `default_active`."
  )

  attr(:default_active, :any,
    default: nil,
    doc: "Initial active tab key. Defaults to the first enabled tab."
  )

  attr(:variant, :string,
    values: @tabs_variants,
    default: "line",
    doc: "Controls line, card, card-gutter, text, rounded, or capsule styling."
  )

  attr(:size, :string,
    values: @tabs_sizes,
    default: "default",
    doc: "Controls tab height and text size."
  )

  attr(:position, :string,
    values: @tabs_positions,
    default: "top",
    doc: "Places the tab list above, below, left, or right of the panels."
  )

  attr(:activation, :string,
    values: @tabs_activations,
    default: "automatic",
    doc: "Selects on arrow-key focus automatically or only after explicit activation."
  )

  attr(:header_padding, :boolean,
    default: true,
    doc: "Adds horizontal padding before the first line or text tab."
  )

  attr(:editable, :boolean,
    default: false,
    doc: "Shows close controls and an add button for card and card-gutter variants."
  )

  attr(:show_add_button, :boolean,
    default: true,
    doc: "Shows the add button when `editable` is enabled."
  )

  attr(:close_label, :string,
    default: "关闭标签页",
    doc: "Accessible description of the Delete shortcut for closable tabs."
  )

  attr(:add_label, :string, default: "新增标签页", doc: "Accessible name for the add button.")
  attr(:on_change, :string, default: nil, doc: "LiveView event emitted with the active `key`.")

  attr(:on_tab_click, :string,
    default: nil,
    doc: "LiveView event emitted with each clicked `key`."
  )

  attr(:on_add, :string, default: nil, doc: "LiveView event emitted by the add button.")

  attr(:on_close, :string,
    default: nil,
    doc: "LiveView event emitted with the `key` of a tab closed by click or Delete."
  )

  attr(:rest, :global, doc: "Additional HTML attributes for the tabs container.")

  slot :tab, required: true do
    attr(:key, :any, required: true, doc: "Unique key used for selection and events.")
    attr(:title, :string, required: true, doc: "Visible tab title.")
    attr(:icon, :string, doc: "Built-in icon displayed before the title.")
    attr(:disabled, :boolean, doc: "Disables selection of this tab.")
    attr(:closable, :boolean, doc: "Controls whether this tab can be closed in editable mode.")
  end

  slot(:extra, doc: "Actions or other content displayed at the end of the header.")
  slot(:add_icon, doc: "Custom icon displayed in the add button.")

  def tabs(assigns) do
    {class, rest} = Map.pop(assigns.rest, :class)
    {custom_style, rest} = Map.pop(rest, :style)
    tabs = normalize_tabs(assigns.tab)
    active = active_key(tabs, assigns.active, assigns.default_active)
    editable = assigns.editable && assigns.variant in ["card", "card-gutter"]

    assigns =
      assigns
      |> assign(:rest, rest)
      |> assign(:class, ["ar-tabs", class])
      |> assign(:style, custom_style)
      |> assign(:tabs, tabs)
      |> assign(:active, active)
      |> assign(:editable, editable)

    ~H"""
    <div
      id={@id}
      class={@class}
      style={@style}
      data-variant={@variant}
      data-size={@size}
      data-position={@position}
      data-activation={@activation}
      data-header-padding={to_string(@header_padding)}
      data-active={@active}
      data-on-change={@on_change}
      data-on-tab-click={@on_tab_click}
      data-on-add={@on_add}
      data-on-close={@on_close}
      phx-hook="ArcoLiveTabs"
      {@rest}
    >
      <div class="ar-tabs-header" data-part="header">
        <div
          class="ar-tabs-tablist"
          role="tablist"
          aria-label={@label}
          aria-orientation={@position in ["left", "right"] && "vertical"}
          data-part="tablist"
        >
          <button
            :for={{tab, index} <- Enum.with_index(@tabs)}
            id={"#{@id}-tab-#{index}"}
            type="button"
            role="tab"
            class="ar-tabs-tab"
            disabled={tab.disabled}
            aria-selected={to_string(tab.key == @active)}
            aria-keyshortcuts={@editable && tab.closable && "Delete"}
            aria-description={@editable && tab.closable && @close_label}
            tabindex={(tab.key == @active && "0") || "-1"}
            data-part="tab"
            data-key={tab.key}
            data-disabled={tab.disabled}
            data-closable={@editable && tab.closable}
          >
            <.icon :if={tab.icon} name={tab.icon} />
            <span class="ar-tabs-title">{tab.title}</span>
            <span
              :if={@editable && tab.closable}
              class="ar-tabs-close"
              aria-hidden="true"
              data-part="close"
              data-key={tab.key}
            >
              <.icon name="close" />
            </span>
          </button>
        </div>
        <button
          :if={@editable && @show_add_button}
          type="button"
          class="ar-tabs-add"
          aria-label={@add_label}
          data-part="add"
        >
          <.icon :if={@add_icon == []} name="plus" />
          {if @add_icon != [], do: render_slot(@add_icon)}
        </button>
        <div :if={@extra != []} class="ar-tabs-extra">{render_slot(@extra)}</div>
      </div>
      <div class="ar-tabs-content" data-part="content">
        <div
          :for={{tab, index} <- Enum.with_index(@tabs)}
          id={"#{@id}-panel-#{index}"}
          class="ar-tabs-panel"
          role="tabpanel"
          aria-labelledby={"#{@id}-tab-#{index}"}
          tabindex={tab.key == @active && "0"}
          hidden={tab.key != @active && "until-found"}
          data-part="panel"
          data-key={tab.key}
        >
          <div class="ar-tabs-panel-body">{render_slot(tab)}</div>
        </div>
      </div>
    </div>
    """
  end

  defp normalize_tabs(tabs) do
    normalized =
      Enum.map(tabs, fn tab ->
        %{
          key: to_string(tab.key),
          title: tab.title,
          icon: Map.get(tab, :icon),
          disabled: Map.get(tab, :disabled, false) == true,
          closable: Map.get(tab, :closable, true) != false,
          inner_block: tab.inner_block
        }
      end)

    keys = Enum.map(normalized, & &1.key)

    if Enum.uniq(keys) != keys do
      raise ArgumentError, "ArcoLive.Tabs tab keys must be unique"
    end

    normalized
  end

  defp active_key(tabs, active, default_active) do
    requested = active || default_active
    enabled = Enum.reject(tabs, & &1.disabled)
    requested = if is_nil(requested), do: nil, else: to_string(requested)

    cond do
      requested && Enum.any?(enabled, &(&1.key == requested)) -> requested
      true -> List.first(enabled, %{})[:key]
    end
  end
end
