defmodule ArcoLive.IconTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.Icon

  test "loads built-in SVG metadata and tracks directory contents" do
    assert Icon.names() == Enum.sort(Icon.names())
    assert "check" in Icon.names()
    assert "arrow_left" in Icon.names()
    assert "face_smile_fill" in Icon.names()
    assert is_binary(Icon.icon_path("check"))
    refute Icon.__mix_recompile__?()
  end

  test "renders the complete Arco SVG set" do
    names = Icon.names()

    assert length(names) == 282
    assert names == Enum.uniq(names)

    for name <- names do
      assert is_binary(Icon.icon_path(name))
      assert is_boolean(Icon.morphable?(name))

      html = render_component(&Icon.icon/1, name: name, size: 16)
      assert html =~ "<svg"
      assert html =~ "</svg>"
    end
  end

  test "renders decorative icons hidden from assistive technology" do
    html = render_component(&Icon.icon/1, name: "check", class: "status-icon")

    assert html =~ ~s(class="ar-icon status-icon")
    assert html =~ ~s(aria-hidden="true")
    assert html =~ ~s(focusable="false")
    refute html =~ "aria-label"
  end

  test "labels informative icons" do
    html = render_component(&Icon.icon/1, name: "close", label: "关闭")

    assert html =~ ~s(role="img")
    assert html =~ ~s(aria-label="关闭")
    refute html =~ "aria-hidden"
  end

  test "supports dimensions, paint overrides, and spin" do
    html =
      render_component(&Icon.icon/1,
        name: "loading",
        size: 32,
        width: 40,
        stroke_width: 2,
        fill: "currentColor",
        spin: true
      )

    assert html =~ ~s(width="40")
    assert html =~ ~s(height="32")
    assert html =~ ~s(stroke-width="2")
    assert html =~ ~s(fill="currentColor")
    assert html =~ ~s(data-spin="true")
  end

  test "marks only directional icons for RTL mirroring" do
    assert Icon.rtl_mirrored?("arrow_left")
    assert Icon.rtl_mirrored?(:right)
    refute Icon.rtl_mirrored?("check")
    refute Icon.rtl_mirrored?("loading")

    assert render_component(&Icon.icon/1, name: "arrow_left") =~ "data-rtl-mirror"
    refute render_component(&Icon.icon/1, name: "check") =~ "data-rtl-mirror"
  end

  test "renders custom SVG content with a custom viewBox" do
    html =
      render_component(&Icon.icon/1,
        view_box: "0 0 12 12",
        inner_block: [
          %{
            __slot__: :inner_block,
            inner_block: fn _, _ ->
              Phoenix.HTML.raw(~s(<path id="custom-path" d="M1 1 11 11" />))
            end
          }
        ]
      )

    assert html =~ ~s(viewBox="0 0 12 12")
    assert html =~ ~s(id="custom-path")
  end

  test "renders external SVG symbols" do
    html = render_component(&Icon.icon/1, href: "/icons.svg#check", label: "完成")

    assert html =~ ~s(<use href="/icons.svg#check")
    assert html =~ ~s(aria-label="完成")
  end

  test "requires built-in, external, or custom content" do
    assert_raise ArgumentError, ~r/requires `name`, `href`/, fn ->
      render_component(&Icon.icon/1, %{})
    end
  end

  test "selects morph only for compatible filled-path icons" do
    assert Icon.morphable?("face_smile_fill")
    assert Icon.morphable?(:moon_fill)
    refute Icon.morphable?("check")

    morph =
      render_component(&Icon.icon/1,
        name: "face_smile_fill",
        id: "transition-icon",
        active_name: "moon_fill",
        transition: "auto"
      )

    assert morph =~ ~s(data-transition="morph")
    assert morph =~ ~s(phx-hook="ArcoLiveIconTransition")
    assert morph =~ "data-morph-from"
    assert morph =~ "data-morph-to"

    crossfade =
      render_component(&Icon.icon/1,
        name: "check",
        id: "transition-icon",
        active_name: "close",
        transition: "auto"
      )

    assert crossfade =~ ~s(data-transition="crossfade_rotate")
    assert crossfade =~ ~s(class="ar-icon-transition")
  end

  test "requires a stable ID for transitions" do
    assert_raise ArgumentError, ~r/requires a stable `id`/, fn ->
      render_component(&Icon.icon/1, name: "check", active_name: "close")
    end
  end

  test "rejects forced morphing for incompatible icons" do
    assert_raise ArgumentError, ~r/morph requires filled-path icons/, fn ->
      render_component(&Icon.icon/1,
        name: "check",
        id: "transition-icon",
        active_name: "close",
        transition: "morph"
      )
    end
  end
end
