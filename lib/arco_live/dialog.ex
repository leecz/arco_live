defmodule ArcoLive.Dialog do
  @moduledoc false

  use Phoenix.Component

  import ArcoLive.Button, only: [button: 1]
  import ArcoLive.Icon, only: [icon: 1]

  def dialog(assigns) do
    ~H"""
    <div class="ar-dialog-root">
      <div :if={@trigger != []} data-part="open" data-dialog={@id}>{render_slot(@trigger)}</div>
      <dialog
        id={@id}
        class={@class}
        style={@style}
        open={@open}
        aria-label={@title == nil && @title_slot == [] && @label}
        aria-labelledby={(@title != nil || @title_slot != []) && "#{@id}-title"}
        aria-describedby={"#{@id}-body"}
        data-kind={@kind}
        data-placement={@placement}
        data-align-center={to_string(@align_center)}
        data-fullscreen={to_string(Map.get(assigns, :fullscreen, false))}
        data-simple={to_string(Map.get(assigns, :simple, false))}
        data-open={to_string(@open)}
        data-close-on-esc={to_string(@close_on_esc)}
        data-show-mask={to_string(@show_mask)}
        data-close-on-mask-click={to_string(@close_on_mask_click)}
        data-close-on-ok={to_string(@close_on_ok)}
        data-on-ok={@on_ok}
        data-on-cancel={@on_cancel}
        data-on-open-change={@on_open_change}
        phx-hook="ArcoLiveDialog"
        {@rest}
      >
        <div :if={@title != nil || @title_slot != [] || @closable} class="ar-dialog-header">
          <span :if={@title_icon != []} class="ar-dialog-title-icon">{render_slot(@title_icon)}</span>
          <h2 :if={@title != nil || @title_slot != []} id={"#{@id}-title"} class="ar-dialog-title">
            {if @title_slot == [], do: @title, else: render_slot(@title_slot)}
          </h2>
          <button
            :if={@closable}
            type="button"
            class="ar-dialog-close"
            aria-label="关闭"
            data-part="close"
          >
            <.icon :if={@close_icon == []} name="close" />
            {if @close_icon != [], do: render_slot(@close_icon)}
          </button>
        </div>
        <div id={"#{@id}-body"} class="ar-dialog-body">{render_slot(@inner_block)}</div>
        <div :if={@footer != [] || @show_footer} class="ar-dialog-footer">
          <%= if @footer != [] do %>
            {render_slot(@footer)}
          <% else %>
            <.button
              :if={@show_cancel}
              label={@cancel_text}
              variant="secondary"
              data-part="cancel"
            />
            <.button
              :if={@show_ok}
              label={@ok_text}
              variant="primary"
              loading={@ok_loading}
              data-part="ok"
            />
          <% end %>
        </div>
      </dialog>
    </div>
    """
  end

  def css_size(value) when is_integer(value), do: "#{value}px"
  def css_size(value), do: to_string(value)
end
