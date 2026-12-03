defmodule ArcoLive.AvatarTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.Avatar

  test "renders text and icon avatars with accessible names and dimensions" do
    html =
      render_component(&Avatar.avatar/1,
        id: "user",
        label: "Arco",
        size: 64,
        shape: "square"
      )

    assert html =~ ~s(id="user")
    assert html =~ ~s(class="ar-avatar")
    assert html =~ ~s(role="img")
    assert html =~ ~s(aria-label="Arco")
    assert html =~ ~s(data-shape="square")
    assert html =~ ~s(phx-hook="ArcoLiveAvatar")
    assert html =~ "--ar-avatar-size: 64px"
    assert html =~ "--ar-avatar-font-size: 32.0px"
    assert html =~ "Arco"
    refute html =~ "<img"

    icon = render_component(&Avatar.avatar/1, id: "icon", alt: "User", icon: "public")
    assert icon =~ ~s(class="ar-icon")
    assert icon =~ ~s(aria-label="User")
  end

  test "supports decorative and custom rich fallback content" do
    decorative = render_component(&Avatar.avatar/1, id: "decorative", label: "A", alt: "")
    refute decorative =~ ~s(role="img")
    refute decorative =~ ~s(aria-label="A")

    custom =
      render_component(&Avatar.avatar/1,
        id: "custom",
        alt: "Custom avatar",
        inner_block: text_slot(:inner_block, "Custom content")
      )

    assert custom =~ "Custom content"
    assert custom =~ ~s(aria-label="Custom avatar")
  end

  test "reuses Image without preview and renders fallback content on error" do
    html =
      render_component(&Avatar.avatar/1,
        id: "photo",
        src: "/avatar.png",
        alt: "Jane Doe",
        label: "JD",
        size: 48,
        srcset: "/avatar.png 1x, /avatar@2x.png 2x",
        sizes: "48px",
        loading: "lazy",
        decoding: "async",
        fetchpriority: "low",
        on_error: "image_error"
      )

    assert html =~ ~s(phx-hook="ArcoLiveImage")
    assert html =~ ~s(src="/avatar.png")
    assert html =~ ~s(alt="")
    assert html =~ ~s(srcset="/avatar.png 1x, /avatar@2x.png 2x")
    assert html =~ ~s(sizes="48px")
    assert html =~ ~s(loading="lazy")
    assert html =~ ~s(fetchpriority="low")
    assert html =~ ~s(class="ar-image-overlay ar-image-error")
    assert html =~ "JD"
    assert html =~ ~s(data-on-error="image_error")
    refute html =~ "<dialog"
    refute html =~ ~s(data-part="open")
  end

  test "renders native button and mask triggers with custom content" do
    for type <- Avatar.avatar_trigger_types() do
      html =
        render_component(&Avatar.avatar/1,
          id: "editable",
          label: "A",
          trigger_icon: "camera",
          trigger_type: type,
          trigger_label: "Upload avatar",
          on_click: "upload"
        )

      assert html =~ ~s(class="ar-avatar-trigger ar-avatar-trigger-#{type}")
      assert html =~ ~s(aria-label="Upload avatar")
      assert html =~ ~s(data-on-click="upload")
      refute html =~ ~s(role="img")
    end

    custom =
      render_component(&Avatar.avatar/1,
        id: "custom-trigger",
        trigger: text_slot(:trigger, "Edit"),
        disabled: true
      )

    assert custom =~ "Edit"
    assert custom =~ ~r/data-part="trigger"[^>]*disabled|disabled[^>]*data-part="trigger"/
  end

  test "renders a stacked group with inherited options and overflow tooltip" do
    html =
      render_component(&Avatar.avatar_group/1,
        id: "team",
        label: "Project team",
        size: 40,
        shape: "square",
        max_count: 3,
        items: ["A", "B", "C", "D", "E"]
      )

    assert html =~ ~s(role="group")
    assert html =~ ~s(aria-label="Project team")
    assert html =~ ~s(id="team-avatar-0")
    assert html =~ ~s(id="team-avatar-4")
    assert html =~ ~s(id="team-more-tooltip")
    assert html =~ ~s(phx-hook="ArcoLiveTooltip")
    assert html =~ ~s(aria-label="查看更多头像，2")
    assert html =~ "+2"
    assert html =~ "--ar-avatar-group-overlap: 10.0px"
    assert Enum.count(Regex.scan(~r/data-shape="square"/, html)) == 6
    assert html =~ "z-index: 4"
    assert html =~ "z-index: 1"
  end

  test "supports group slots, item overrides, ascending stacking, and zero max count" do
    html =
      render_component(&Avatar.avatar_group/1,
        id: "slots",
        size: 32,
        z_index_ascend: true,
        avatar: [
          %{__slot__: :avatar, label: "A"},
          %{__slot__: :avatar, label: "B", shape: "square", size: 48}
        ]
      )

    assert html =~ ~s(id="slots-avatar-0")
    assert html =~ ~s(id="slots-avatar-1")
    assert html =~ ~s(data-shape="square")
    assert html =~ ~s(data-size="48")
    assert html =~ "z-index: 1"
    assert html =~ "z-index: 2"

    zero =
      render_component(&Avatar.avatar_group/1,
        id: "zero",
        items: ["A", "B"],
        max_count: 0,
        more_class: "custom-more",
        more_style: "color: red"
      )

    assert zero =~ ~s(id="zero-more-tooltip")
    assert zero =~ "+2"
    assert zero =~ "custom-more"
    assert zero =~ "color: red"
  end

  test "supports public enums and merges custom attributes" do
    for shape <- Avatar.avatar_shapes() do
      assert render_component(&Avatar.avatar/1, id: "avatar", shape: shape) =~
               ~s(data-shape="#{shape}")
    end

    html =
      render_component(&Avatar.avatar/1,
        id: "custom",
        size: "3rem",
        auto_fix_font_size: false,
        class: "custom-avatar",
        "data-test": "avatar"
      )

    assert html =~ "--ar-avatar-size: 3rem"
    assert html =~ "--ar-avatar-font-size: calc(3rem / 2)"
    assert html =~ ~s(data-auto-fix-font-size="false")
    assert html =~ ~s(class="ar-avatar custom-avatar")
    assert html =~ ~s(data-test="avatar")
  end

  test "validates maximum group count" do
    assert_raise ArgumentError, ~r/max_count must be a non-negative integer/, fn ->
      render_component(&Avatar.avatar_group/1, id: "team", max_count: -1)
    end
  end

  defp text_slot(name, content) do
    [%{__slot__: name, inner_block: fn _, _ -> content end}]
  end
end
