defmodule ArcoLive.Card do
  @moduledoc """
  Renders semantic Arco styled content cards, meta content, and grid regions.

  Cards use an `article` root, real heading elements, and native footer actions.
  Cover, loading, border, hover, sizing, and grid presentation need no client hook.
  """

  use Phoenix.Component

  @card_sizes ~w(default small)
  @heading_levels [2, 3, 4, 5, 6]

  def card_sizes, do: @card_sizes
  def card_heading_levels, do: @heading_levels

  attr(:id, :string,
    default: nil,
    doc: "Optional card ID, also used to label the article by its title."
  )

  attr(:title, :string,
    default: nil,
    doc: "Plain card heading. Use title_content for rich content."
  )

  attr(:extra, :string, default: nil, doc: "Plain content in the header's trailing action area.")
  attr(:bordered, :boolean, default: true, doc: "Shows the card border and rounded outline.")
  attr(:hoverable, :boolean, default: false, doc: "Raises the card with a shadow on hover.")

  attr(:loading, :boolean,
    default: false,
    doc: "Replaces body content with an indeterminate progress indicator."
  )

  attr(:loading_label, :string, default: "加载中", doc: "Accessible name for the loading indicator.")

  attr(:size, :string,
    values: @card_sizes,
    default: "default",
    doc: "Controls header and body spacing."
  )

  attr(:header_style, :string,
    default: nil,
    doc: "Additional inline style for the header region."
  )

  attr(:body_style, :string, default: nil, doc: "Additional inline style for the body region.")

  attr(:heading_level, :integer,
    values: @heading_levels,
    default: 3,
    doc: "HTML heading level from h2 to h6 used for the card title."
  )

  attr(:rest, :global, doc: "Additional HTML attributes for the article container.")
  slot(:title_content, doc: "Rich heading content used instead of title.")
  slot(:extra_content, doc: "Rich content in the header's trailing action area.")
  slot(:cover, doc: "Cover media rendered between the header and body.")
  slot(:action, doc: "Repeatable native link, button, or other action in the card footer.")
  slot(:inner_block, doc: "Main card body content.")

  def card(assigns) do
    {class, rest} = Map.pop(assigns.rest, :class)
    {custom_style, rest} = Map.pop(rest, :style)
    title_content = content_or_text(assigns.title_content, assigns.title)
    extra_content = content_or_text(assigns.extra_content, assigns.extra)
    title_id = title_content && assigns.id && "#{assigns.id}-title"

    heading =
      title_content &&
        heading_tag(title_content, assigns.heading_level, "ar-card-title", title_id)

    has_header = not is_nil(title_content) or not is_nil(extra_content)

    assigns =
      assigns
      |> assign(:rest, rest)
      |> assign(:class, ["ar-card", class])
      |> assign(:style, custom_style)
      |> assign(:title_id, title_id)
      |> assign(:heading, heading)
      |> assign(:extra_content, extra_content)
      |> assign(:has_header, has_header)

    ~H"""
    <article
      id={@id}
      class={@class}
      style={@style}
      aria-labelledby={@title_id}
      data-size={@size}
      data-bordered={to_string(@bordered)}
      data-hoverable={to_string(@hoverable)}
      data-loading={to_string(@loading)}
      {@rest}
    >
      <header :if={@has_header} class="ar-card-header" style={@header_style}>
        {@heading}
        <div :if={@extra_content} class="ar-card-extra">{render_content(@extra_content)}</div>
      </header>
      <div :if={@cover != []} class="ar-card-cover">{render_slot(@cover)}</div>
      <div class="ar-card-body" style={@body_style}>
        <%= if @loading do %>
          <progress class="ar-card-progress" aria-label={@loading_label}></progress>
        <% else %>
          {render_slot(@inner_block)}
        <% end %>
      </div>
      <footer :if={@action != []} class="ar-card-actions">
        <div class="ar-card-actions-right">
          <span :for={action <- @action} class="ar-card-actions-item">{render_slot(action)}</span>
        </div>
      </footer>
    </article>
    """
  end

  attr(:id, :string, default: nil, doc: "Optional meta content ID.")

  attr(:title, :string,
    default: nil,
    doc: "Plain meta title. Use title_content for rich content."
  )

  attr(:description, :string,
    default: nil,
    doc: "Plain meta description. Use description_content for rich content."
  )

  attr(:heading_level, :integer,
    values: @heading_levels,
    default: 4,
    doc: "HTML heading level from h2 to h6 used for the meta title."
  )

  attr(:rest, :global, doc: "Additional HTML attributes for the meta container.")
  slot(:title_content, doc: "Rich meta title content used instead of title.")
  slot(:description_content, doc: "Rich meta description used instead of description.")
  slot(:avatar, doc: "Avatar or other media displayed in the meta footer.")
  slot(:action, doc: "Repeatable native link, button, or other action in the meta footer.")
  slot(:inner_block, doc: "Additional meta body content.")

  def card_meta(assigns) do
    {class, rest} = Map.pop(assigns.rest, :class)
    {custom_style, rest} = Map.pop(rest, :style)
    title_content = content_or_text(assigns.title_content, assigns.title)
    description_content = content_or_text(assigns.description_content, assigns.description)

    assigns =
      assigns
      |> assign(:rest, rest)
      |> assign(:class, ["ar-card-meta", class])
      |> assign(:style, custom_style)
      |> assign(
        :heading,
        title_content &&
          heading_tag(title_content, assigns.heading_level, "ar-card-meta-title", nil)
      )
      |> assign(:description_content, description_content)
      |> assign(
        :has_content,
        not is_nil(title_content) or not is_nil(description_content) or assigns.inner_block != []
      )
      |> assign(:has_footer, assigns.avatar != [] or assigns.action != [])

    ~H"""
    <div id={@id} class={@class} style={@style} {@rest}>
      <div :if={@has_content} class="ar-card-meta-content">
        {@heading}
        <p :if={@description_content} class="ar-card-meta-description">
          {render_content(@description_content)}
        </p>
        {render_slot(@inner_block)}
      </div>
      <footer :if={@has_footer} class="ar-card-meta-footer">
        <div :if={@avatar != []} class="ar-card-meta-avatar">{render_slot(@avatar)}</div>
        <div :if={@action != []} class="ar-card-actions ar-card-meta-actions">
          <div class="ar-card-actions-right">
            <span :for={action <- @action} class="ar-card-actions-item">{render_slot(action)}</span>
          </div>
        </div>
      </footer>
    </div>
    """
  end

  attr(:id, :string, default: nil, doc: "Optional grid region ID.")
  attr(:hoverable, :boolean, default: false, doc: "Raises the grid region on hover.")
  attr(:rest, :global, doc: "Additional HTML attributes for the grid region.")
  slot(:inner_block, required: true, doc: "Content displayed inside the grid region.")

  def card_grid(assigns) do
    {class, rest} = Map.pop(assigns.rest, :class)
    {custom_style, rest} = Map.pop(rest, :style)

    assigns =
      assigns
      |> assign(:rest, rest)
      |> assign(:class, ["ar-card-grid", class])
      |> assign(:style, custom_style)

    ~H"""
    <section
      id={@id}
      class={@class}
      style={@style}
      data-hoverable={to_string(@hoverable)}
      {@rest}
    >
      {render_slot(@inner_block)}
    </section>
    """
  end

  defp content_or_text([], text) when text in [nil, ""], do: nil
  defp content_or_text([], text), do: text
  defp content_or_text(slot, _text), do: slot

  defp render_content(content) when is_list(content) do
    assigns = %{content: content}

    ~H"""
    {render_slot(@content)}
    """
  end

  defp render_content(content), do: content

  defp heading_tag(content, level, class, id) do
    assigns = %{content: content, level: level, class: class, id: id}

    ~H"""
    <.dynamic_tag tag_name={"h#{@level}"} class={@class} id={@id}>
      {render_content(@content)}
    </.dynamic_tag>
    """
  end
end
