defmodule ArcoLive.Icon do
  @moduledoc """
  Renders built-in Arco SVG icons, custom SVG content, and external symbols.

  Icons are decorative by default. Set `label` to expose an informative icon to
  assistive technology. Use `active_name` with `ArcoLive.Hooks` to animate
  between two built-in icons when an ancestor's `data-state` changes.
  """

  use Phoenix.Component

  @icons_path Path.expand("icons", __DIR__)
  @icon_files @icons_path
              |> File.ls!()
              |> Enum.filter(&(Path.extname(&1) == ".svg"))
              |> Enum.sort()

  def __mix_recompile__? do
    case File.ls(@icons_path) do
      {:ok, files} ->
        files |> Enum.filter(&(Path.extname(&1) == ".svg")) |> Enum.sort() != @icon_files

      {:error, _} ->
        true
    end
  end

  for file <- @icon_files do
    @external_resource Path.join(@icons_path, file)
  end

  @icons (for file <- @icon_files, into: %{} do
            name = file |> Path.basename(".svg") |> String.replace("-", "_")
            content = @icons_path |> Path.join(file) |> File.read!()
            [view_box] = Regex.run(~r/viewBox="([^"]+)"/, content, capture: :all_but_first)
            [inner] = Regex.run(~r/<svg[^>]*>(.*)<\/svg>/s, content, capture: :all_but_first)
            path_tags = Regex.scan(~r/<path\b[^>]*>/, content) |> List.flatten()
            paths = Regex.scan(~r/\bd="([^"]*)"/, content) |> Enum.map_join(" ", &Enum.at(&1, 1))

            read_attr = fn attr_name, default ->
              case Regex.run(~r/\b#{attr_name}="([^"]*)"/, content, capture: :all_but_first) do
                [value] -> value
                _ -> default
              end
            end

            morphable =
              path_tags != [] &&
                Enum.all?(path_tags, &String.contains?(&1, ~s(fill="currentColor")))

            {name,
             %{
               content: inner,
               view_box: view_box,
               fill: read_attr.("fill", "currentColor"),
               stroke: read_attr.("stroke", nil),
               stroke_width: read_attr.("stroke-width", nil),
               paths: paths,
               morphable: morphable
             }}
          end)

  @names @icons |> Map.keys() |> Enum.sort()
  @rtl_mirrored_icons MapSet.new(~w(arrow_left arrow_right left right))

  @doc "Returns every built-in icon name, sorted."
  def names, do: @names

  @doc "Returns whether an icon mirrors in right-to-left documents."
  def rtl_mirrored?(name) when is_atom(name), do: name |> Atom.to_string() |> rtl_mirrored?()
  def rtl_mirrored?(name), do: MapSet.member?(@rtl_mirrored_icons, name)

  @doc "Returns an icon's combined SVG path data for morphing."
  def icon_path(name) when is_atom(name), do: name |> Atom.to_string() |> icon_path()
  def icon_path(name), do: @icons |> Map.fetch!(name) |> Map.fetch!(:paths)

  @doc "Returns whether an icon consists only of filled paths suitable for morphing."
  def morphable?(name) when is_atom(name), do: name |> Atom.to_string() |> morphable?()
  def morphable?(name), do: @icons |> Map.fetch!(name) |> Map.fetch!(:morphable)

  attr(:name, :string, default: nil, doc: "Built-in icon name from `names/0`.")

  attr(:active_name, :string,
    default: nil,
    doc: "Target icon used when the watched ancestor enters `active_state`."
  )

  attr(:label, :string,
    default: nil,
    doc:
      "Accessible name. Without it, the icon is decorative and hidden from assistive technology."
  )

  attr(:size, :any,
    default: nil,
    doc: "Sets both SVG width and height, for example `24` or `2em`."
  )

  attr(:width, :any, default: nil, doc: "Overrides the SVG width.")
  attr(:height, :any, default: nil, doc: "Overrides the SVG height.")

  attr(:view_box, :string,
    default: nil,
    doc: "Overrides the SVG viewBox, especially for custom icons."
  )

  attr(:fill, :string, default: nil, doc: "Overrides the SVG fill paint.")
  attr(:stroke, :string, default: nil, doc: "Overrides the SVG stroke paint.")
  attr(:stroke_width, :any, default: nil, doc: "Overrides the SVG stroke width.")

  attr(:spin, :boolean,
    default: false,
    doc: "Rotates the icon unless the user prefers reduced motion."
  )

  attr(:transition, :string,
    values: ~w(auto morph crossfade crossfade_rotate),
    default: "auto",
    doc: "Transition strategy used with `active_name`."
  )

  attr(:watch, :string,
    default: "[data-part='trigger']",
    doc: "Ancestor selector watched for `data-state` changes."
  )

  attr(:active_state, :string,
    default: "open",
    doc: "The watched ancestor state that activates `active_name`."
  )

  attr(:href, :string,
    default: nil,
    doc: "References an SVG symbol through `<use>`, such as `/icons.svg#check`."
  )

  attr(:id, :string,
    default: nil,
    doc: "Stable DOM ID. Required when `active_name` is used."
  )

  attr(:rest, :global, doc: "Additional HTML attributes for the SVG or transition wrapper.")
  slot(:inner_block, doc: "Custom SVG children used when neither `name` nor `href` is provided.")

  def icon(%{active_name: active_name} = assigns) when is_binary(active_name) do
    if is_nil(assigns.id) do
      raise ArgumentError, "ArcoLive.Icon requires a stable `id` when `active_name` is used"
    end

    case resolve_transition(assigns.transition, assigns.name, active_name) do
      :morph -> render_morph_icon(assigns)
      transition -> render_crossfade_icon(assigns, transition)
    end
  end

  def icon(assigns) do
    if is_nil(assigns.name) && is_nil(assigns.href) && assigns.inner_block == [] do
      raise ArgumentError, "ArcoLive.Icon requires `name`, `href`, or custom SVG content"
    end

    source = if assigns.name, do: Map.fetch!(@icons, assigns.name), else: custom_source()

    assigns =
      assigns
      |> normalize_assigns("ar-icon")
      |> assign(:source, source)
      |> assign(:rtl_mirror, assigns.name && rtl_mirrored?(assigns.name))

    ~H"""
    <svg
      id={@id}
      class={@class}
      xmlns="http://www.w3.org/2000/svg"
      width={@width || @size || "1em"}
      height={@height || @size || "1em"}
      viewBox={@view_box || @source.view_box}
      fill={@fill || @source.fill}
      stroke={@stroke || @source.stroke}
      stroke-width={@stroke_width || @source.stroke_width}
      role={if @label, do: "img"}
      aria-label={@label}
      aria-hidden={if @label, do: nil, else: "true"}
      focusable="false"
      data-spin={state_attr(@spin)}
      data-rtl-mirror={state_attr(@rtl_mirror || false)}
      {@rest}
    >
      <%= cond do %>
        <% @name -> %>
          {Phoenix.HTML.raw(@source.content)}
        <% @href -> %>
          <use href={@href} />
        <% true -> %>
          {render_slot(@inner_block)}
      <% end %>
    </svg>
    """
  end

  defp render_morph_icon(assigns) do
    source = Map.fetch!(@icons, assigns.name)

    assigns =
      assigns
      |> normalize_assigns("ar-icon")
      |> assign(:from_path, icon_path(assigns.name))
      |> assign(:to_path, icon_path(assigns.active_name))
      |> assign(:source, source)
      |> assign(:rtl_mirror, rtl_mirrored?(assigns.name))

    ~H"""
    <svg
      id={@id}
      class={@class}
      xmlns="http://www.w3.org/2000/svg"
      width={@width || @size || "1em"}
      height={@height || @size || "1em"}
      viewBox={@view_box || @source.view_box}
      fill={@fill || "currentColor"}
      role={if @label, do: "img"}
      aria-label={@label}
      aria-hidden={if @label, do: nil, else: "true"}
      focusable="false"
      phx-hook="ArcoLiveIconTransition"
      phx-update="ignore"
      data-transition="morph"
      data-watch={@watch}
      data-active-state={@active_state}
      data-morph-from={@from_path}
      data-morph-to={@to_path}
      data-rtl-mirror={state_attr(@rtl_mirror)}
      {@rest}
    >
      <path d={@from_path} />
    </svg>
    """
  end

  defp render_crossfade_icon(assigns, transition) do
    assigns =
      assigns
      |> normalize_assigns("ar-icon-transition")
      |> assign(:transition, transition)

    ~H"""
    <span
      id={@id}
      class={@class}
      role={if @label, do: "img"}
      aria-label={@label}
      aria-hidden={if @label, do: nil, else: "true"}
      phx-hook="ArcoLiveIconTransition"
      phx-update="ignore"
      data-transition={@transition}
      data-watch={@watch}
      data-active-state={@active_state}
      {@rest}
    >
      <span data-part="icon-from">
        <.icon name={@name} size={@size} width={@width} height={@height} />
      </span>
      <span data-part="icon-to">
        <.icon name={@active_name} size={@size} width={@width} height={@height} />
      </span>
    </span>
    """
  end

  defp resolve_transition("crossfade", _from, _to), do: :crossfade
  defp resolve_transition("crossfade_rotate", _from, _to), do: :crossfade_rotate

  defp resolve_transition("auto", from, to) do
    if morphable?(from) && morphable?(to), do: :morph, else: :crossfade_rotate
  end

  defp resolve_transition("morph", from, to) do
    incompatible = Enum.reject([from, to], &morphable?/1)

    if incompatible == [] do
      :morph
    else
      raise ArgumentError,
            "ArcoLive.Icon: morph requires filled-path icons; incompatible: #{Enum.join(incompatible, ", ")}"
    end
  end

  defp normalize_assigns(assigns, base_class) do
    {class, rest} = Map.pop(assigns.rest, :class)

    assigns
    |> assign(:rest, rest)
    |> assign(:class, [base_class, class])
  end

  defp custom_source do
    %{view_box: "0 0 48 48", fill: "currentColor", stroke: nil, stroke_width: nil}
  end

  defp state_attr(true), do: "true"
  defp state_attr(false), do: nil
  defp state_attr(nil), do: nil
end
