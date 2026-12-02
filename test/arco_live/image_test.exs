defmodule ArcoLive.ImageTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.Image

  test "renders a native image with dimensions, responsive sources, and loading hints" do
    html =
      render_component(&Image.image/1,
        id: "cover",
        src: "/cover.jpg",
        alt: "Mountain landscape",
        width: 640,
        height: 360,
        srcset: "/cover-320.jpg 320w, /cover-640.jpg 640w",
        sizes: "(max-width: 600px) 100vw, 640px",
        loading: "lazy",
        fetchpriority: "low",
        decoding: "async"
      )

    assert html =~ ~s(src="/cover.jpg")
    assert html =~ ~s(alt="Mountain landscape")
    assert html =~ ~s(width="640")
    assert html =~ ~s(height="360")
    assert html =~ ~s(srcset="/cover-320.jpg 320w, /cover-640.jpg 640w")
    assert html =~ ~S|sizes="(max-width: 600px) 100vw, 640px"|
    assert html =~ ~s(loading="lazy")
    assert html =~ ~s(fetchpriority="low")
    assert html =~ ~s(decoding="async")
    assert html =~ "--ar-image-width: 640px"
    assert html =~ "--ar-image-height: 360px"
    assert html =~ ~s(phx-hook="ArcoLiveImage")
  end

  test "supports inner and outer footers, simple mode, and actions" do
    for position <- Image.image_footer_positions() do
      html =
        render_component(&Image.image/1,
          id: "caption",
          src: "/image.jpg",
          title: "Title",
          description: "Description",
          footer_position: position,
          simple: true,
          actions: text_slot(:actions, "Download")
        )

      assert html =~ ~s(data-footer-position="#{position}")
      assert html =~ ~s(data-simple="true")
      assert html =~ "Title"
      assert html =~ "Description"
      assert html =~ "Download"
    end
  end

  test "renders default and custom loading and error overlays" do
    html =
      render_component(&Image.image/1,
        id: "states",
        src: "/image.jpg",
        alt: "Image unavailable",
        show_loader: true
      )

    assert html =~ "ar-image-loader"
    assert html =~ "ar-image-error"
    assert html =~ "加载中"
    assert html =~ "Image unavailable"
    assert html =~ ~s(role="status")
    assert html =~ ~s(role="alert")

    custom =
      render_component(&Image.image/1,
        id: "custom",
        src: "/image.jpg",
        loader: text_slot(:loader, "Custom loader"),
        error: text_slot(:error, "Custom error")
      )

    assert custom =~ "Custom loader"
    assert custom =~ "Custom error"
  end

  test "renders an accessible native preview dialog and toolbar" do
    html =
      render_component(&Image.image/1,
        id: "preview",
        src: "/small.jpg",
        preview_src: "/large.jpg",
        alt: "Preview image",
        on_preview_change: "visibility"
      )

    assert html =~ ~s(data-part="open")
    assert html =~ ~s(aria-haspopup="dialog")
    assert html =~ ~s(aria-controls="preview-preview")
    assert html =~ ~s(<dialog)
    assert html =~ ~s(id="preview-preview")
    assert html =~ ~s(src="/large.jpg")
    assert html =~ ~s(closedby="any")
    assert html =~ ~s(data-on-preview-change="visibility")
    assert html =~ ~s(role="toolbar")

    for part <- ~w(zoom-in zoom-out rotate-left rotate-right reset close) do
      assert html =~ ~s(data-part="#{part}")
    end
  end

  test "supports controlled visibility, dismissal settings, and custom preview actions" do
    html =
      render_component(&Image.image/1,
        id: "controlled",
        src: "/image.jpg",
        preview_open: true,
        close_on_esc: false,
        close_on_mask_click: false,
        closable: false,
        preview_actions: text_slot(:preview_actions, "Custom action")
      )

    assert html =~ ~s(data-open="true")
    assert html =~ ~s(data-close-on-esc="false")
    assert html =~ ~s(data-close-on-mask-click="false")
    assert html =~ ~s(closedby="closerequest")
    refute html =~ ~s(data-part="close")
    assert html =~ "Custom action"
  end

  test "can disable preview and toolbar" do
    html =
      render_component(&Image.image/1,
        id: "plain",
        src: "/image.jpg",
        preview: false
      )

    refute html =~ "<dialog"
    refute html =~ ~s(data-part="open")

    without_toolbar =
      render_component(&Image.image/1, id: "plain", src: "/image.jpg", show_toolbar: false)

    refute without_toolbar =~ ~s(role="toolbar")
  end

  test "supports every fit and merges custom classes and global attributes" do
    for fit <- Image.image_fits() do
      assert render_component(&Image.image/1, id: "fit", src: "/image.jpg", fit: fit) =~
               "--ar-image-fit: #{fit}"
    end

    html =
      render_component(&Image.image/1,
        id: "custom",
        src: "/image.jpg",
        width: "100%",
        class: "custom-image",
        "data-test": "image"
      )

    assert html =~ "--ar-image-width: 100%"
    assert html =~ ~s(class="ar-image custom-image")
    assert html =~ ~s(data-test="image")
  end

  defp text_slot(name, content) do
    [%{__slot__: name, inner_block: fn _, _ -> content end}]
  end
end
