defmodule ArcoLive.Image do
  @moduledoc """
  Renders an Arco styled image with loading, error, caption, and preview states.

  Native image dimensions, lazy loading, responsive sources, and fetch priority are
  preserved. The preview uses a native modal dialog with zoom and rotation controls.
  """

  use Phoenix.Component

  import ArcoLive.Button, only: [button: 1]
  import ArcoLive.Icon, only: [icon: 1]

  @image_footer_positions ~w(inner outer)
  @image_fits ~w(contain cover fill none scale-down)

  def image_footer_positions, do: @image_footer_positions
  def image_fits, do: @image_fits

  attr(:id, :string,
    required: true,
    doc: "Unique image ID used for the source and preview dialog."
  )

  attr(:src, :string, required: true, doc: "Image source URL.")
  attr(:preview_src, :string, default: nil, doc: "Optional higher-resolution preview source.")
  attr(:alt, :string, default: "", doc: "Image alternative text. Empty marks a decorative image.")
  attr(:width, :any, default: nil, doc: "Display width as pixels or a CSS size.")
  attr(:height, :any, default: nil, doc: "Display height as pixels or a CSS size.")
  attr(:title, :string, default: nil, doc: "Caption title displayed with the image.")
  attr(:description, :string, default: nil, doc: "Caption description displayed below the title.")

  attr(:footer_position, :string,
    values: @image_footer_positions,
    default: "inner",
    doc: "Places the caption and actions inside or outside the image."
  )

  attr(:simple, :boolean,
    default: false,
    doc: "Hides the description and compacts inner captions."
  )

  attr(:fit, :string,
    values: @image_fits,
    default: "cover",
    doc: "Sets the native object-fit rendering behavior."
  )

  attr(:loading, :string,
    values: ~w(eager lazy),
    default: "eager",
    doc: "Native loading behavior."
  )

  attr(:show_loader, :boolean,
    default: false,
    doc: "Shows a loading indicator until the image loads."
  )

  attr(:preview, :boolean, default: true, doc: "Enables the keyboard-accessible preview trigger.")
  attr(:closable, :boolean, default: true, doc: "Shows the preview close button.")
  attr(:close_on_esc, :boolean, default: true, doc: "Allows Escape to close the preview.")

  attr(:close_on_mask_click, :boolean,
    default: true,
    doc: "Closes when the preview stage outside the image is clicked."
  )

  attr(:preview_open, :boolean,
    default: nil,
    doc: "Controlled preview visibility. Nil uses `default_preview_open` and local interaction."
  )

  attr(:default_preview_open, :boolean,
    default: false,
    doc: "Opens the preview on mount when `preview_open` is nil."
  )

  attr(:show_toolbar, :boolean, default: true, doc: "Shows zoom, rotation, and reset controls.")
  attr(:preview_label, :string, default: "预览图片", doc: "Preview trigger and dialog label.")
  attr(:close_label, :string, default: "关闭预览", doc: "Accessible close button label.")
  attr(:zoom_in_label, :string, default: "放大", doc: "Accessible zoom-in button label.")
  attr(:zoom_out_label, :string, default: "缩小", doc: "Accessible zoom-out button label.")
  attr(:rotate_left_label, :string, default: "向左旋转", doc: "Accessible rotate-left label.")
  attr(:rotate_right_label, :string, default: "向右旋转", doc: "Accessible rotate-right label.")
  attr(:reset_label, :string, default: "重置图片", doc: "Accessible reset button label.")

  attr(:on_preview_change, :string,
    default: nil,
    doc: "LiveView event with `open` after preview visibility changes."
  )

  attr(:srcset, :string, default: nil, doc: "Native responsive image source candidates.")
  attr(:sizes, :string, default: nil, doc: "Native responsive source sizes used with `srcset`.")

  attr(:fetchpriority, :string,
    values: ~w(high low auto),
    default: "auto",
    doc: "Native fetch priority. Use `high` only for the primary above-the-fold image."
  )

  attr(:decoding, :string,
    values: ~w(sync async auto),
    default: "async",
    doc: "Native decode hint."
  )

  attr(:rest, :global, doc: "Additional HTML attributes for the image container.")

  slot(:loader, doc: "Custom loading content used instead of the default spinner.")
  slot(:error, doc: "Custom error content used instead of the default image error state.")
  slot(:actions, doc: "Actions displayed in the image footer.")
  slot(:preview_actions, doc: "Additional actions displayed in the preview toolbar.")

  def image(assigns) do
    {class, rest} = Map.pop(assigns.rest, :class)
    {custom_style, rest} = Map.pop(rest, :style)

    preview_open =
      if is_nil(assigns.preview_open),
        do: assigns.default_preview_open,
        else: assigns.preview_open

    has_footer =
      not is_nil(assigns.title) || not is_nil(assigns.description) || assigns.actions != []

    style =
      [
        css_variable("--ar-image-width", assigns.width),
        css_variable("--ar-image-height", assigns.height),
        "--ar-image-fit: #{assigns.fit}",
        custom_style
      ]
      |> Enum.reject(&(&1 in [nil, ""]))
      |> Enum.join(";")

    assigns =
      assigns
      |> assign(:rest, rest)
      |> assign(:class, ["ar-image", class])
      |> assign(:style, style)
      |> assign(:preview_open, preview_open)
      |> assign(:preview_src, assigns.preview_src || assigns.src)
      |> assign(:has_footer, has_footer)

    ~H"""
    <div
      id={@id}
      class={@class}
      style={@style}
      data-state="loading"
      data-src={@src}
      data-footer-position={@footer_position}
      data-simple={to_string(@simple)}
      phx-hook="ArcoLiveImage"
      {@rest}
    >
      <div class="ar-image-media">
        <button
          :if={@preview}
          type="button"
          class="ar-image-source-trigger"
          disabled={true}
          aria-label={if @alt == "", do: @preview_label, else: @alt}
          aria-haspopup="dialog"
          aria-controls={"#{@id}-preview"}
          data-part="open"
        >
          {source_image(assigns)}
        </button>
        <%= if !@preview do %>
          {source_image(assigns)}
        <% end %>
        <div
          :if={@show_loader || @loader != [] || @loading == "lazy"}
          class="ar-image-overlay ar-image-loader"
          role="status"
        >
          <div class="ar-image-loader-content">
            <.icon :if={@loader == []} name="loading" />
            <span :if={@loader == []} class="ar-image-loader-text">加载中</span>
            {render_slot(@loader)}
          </div>
        </div>
        <div class="ar-image-overlay ar-image-error" role="alert">
          <div class="ar-image-error-content">
            <.icon :if={@error == []} name="image_close" />
            <span :if={@error == [] && @alt != ""} class="ar-image-error-alt">{@alt}</span>
            {render_slot(@error)}
          </div>
        </div>
        <div :if={@has_footer} class="ar-image-footer">
          <div :if={@title || @description} class="ar-image-caption">
            <div :if={@title} class="ar-image-caption-title">{@title}</div>
            <div :if={@description} class="ar-image-caption-description">{@description}</div>
          </div>
          <div :if={@actions != []} class="ar-image-actions">{render_slot(@actions)}</div>
        </div>
      </div>
      <dialog
        :if={@preview}
        id={"#{@id}-preview"}
        class="ar-image-preview"
        aria-label={@preview_label}
        closedby={if @close_on_mask_click, do: "any", else: "closerequest"}
        data-open={to_string(@preview_open)}
        data-close-on-esc={to_string(@close_on_esc)}
        data-close-on-mask-click={to_string(@close_on_mask_click)}
        data-on-preview-change={@on_preview_change}
      >
        <div class="ar-image-preview-stage" data-part="preview-stage">
          <img
            class="ar-image-preview-img"
            src={@preview_src}
            alt={@alt}
            draggable="false"
            data-part="preview-image"
          />
        </div>
        <output :if={@show_toolbar} class="ar-image-preview-scale" data-part="scale">100%</output>
        <.button
          :if={@closable}
          variant="secondary"
          icon_only={true}
          class="ar-image-preview-close"
          aria-label={@close_label}
          data-part="close"
          autofocus={true}
        >
          <:icon><.icon name="close" /></:icon>
        </.button>
        <div
          :if={@show_toolbar}
          class="ar-image-preview-toolbar"
          role="toolbar"
          aria-label="图片预览工具"
        >
          {preview_button("zoom-out", "minus", @zoom_out_label)}
          {preview_button("zoom-in", "plus", @zoom_in_label)}
          {preview_button("rotate-left", "rotate_left", @rotate_left_label)}
          {preview_button("rotate-right", "rotate_right", @rotate_right_label)}
          {preview_button("reset", "original_size", @reset_label)}
          {render_slot(@preview_actions)}
        </div>
      </dialog>
    </div>
    """
  end

  defp source_image(assigns) do
    ~H"""
    <img
      class="ar-image-img"
      src={@src}
      srcset={@srcset}
      sizes={@sizes}
      alt={@alt}
      width={native_dimension(@width)}
      height={native_dimension(@height)}
      loading={@loading}
      fetchpriority={@fetchpriority}
      decoding={@decoding}
      data-part="source"
    />
    """
  end

  defp preview_button(part, icon_name, label) do
    assigns = %{part: part, icon_name: icon_name, label: label}

    ~H"""
    <.button
      type="button"
      variant="secondary"
      icon_only={true}
      class="ar-image-preview-tool"
      aria-label={@label}
      data-part={@part}
    >
      <:icon><.icon name={@icon_name} /></:icon>
    </.button>
    """
  end

  defp css_variable(_name, nil), do: nil
  defp css_variable(name, value) when is_number(value), do: "#{name}: #{value}px"
  defp css_variable(name, value), do: "#{name}: #{value}"
  defp native_dimension(value) when is_integer(value) and value >= 0, do: value
  defp native_dimension(_value), do: nil
end
