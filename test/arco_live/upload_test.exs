defmodule ArcoLive.UploadTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.Upload
  alias Phoenix.LiveView.{UploadConfig, UploadEntry}

  test "renders a native LiveView file input, trigger, and persistent tip" do
    html = render_component(&Upload.upload/1, id: "documents", upload: config(), tip: "PDF only")

    assert html =~ ~s(type="file")
    assert html =~ ~s(phx-change="validate")
    assert html =~ ~s(phx-submit="save")
    assert html =~ ~s(id="phx-files")
    assert html =~ ~s(data-phx-hook="Phoenix.LiveFileUpload")
    assert html =~ ~s(phx-hook="ArcoLiveUpload")
    assert html =~ ~s(data-part="upload-trigger")
    assert html =~ "上传文件"
    assert html =~ "PDF only"
    assert html =~ ~s(aria-describedby="documents-tip")
  end

  test "renders upload entries with progress, completion, and cancellation events" do
    upload =
      config([
        entry("1", "report.pdf", 45),
        entry("2", "photo.png", 100, done?: true, client_type: "image/png")
      ])

    html = render_component(&Upload.upload/1, id: "files", upload: upload)

    assert html =~ ~s(data-status="uploading")
    assert html =~ ~s(data-status="done")
    assert html =~ ~s(<progress max="100" value="45")
    assert html =~ "report.pdf"
    assert html =~ "photo.png"
    assert html =~ ~s(phx-click="cancel-upload")
    assert html =~ ~s(phx-value-ref="1")
    assert html =~ ~s(phx-value-upload="files")
    assert html =~ ~s(phx-value-id="2")
  end

  test "renders entry and global upload errors with accessible alerts" do
    upload = %{config([entry("1", "large.zip", 0)]) | errors: [{"1", :too_large}]}
    html = render_component(&Upload.upload/1, id: "errors", upload: upload)
    assert html =~ ~s(data-status="error")
    assert html =~ "文件过大"
    assert html =~ ~s(role="alert")

    global = %{config() | errors: [{"phx-files", :too_many_files}]}
    html = render_component(&Upload.upload/1, id: "global", upload: global)
    assert html =~ "文件数量超过限制"
  end

  test "renders existing files and emits remove and preview events" do
    html =
      render_component(&Upload.upload/1,
        id: "existing",
        files: [
          %{id: "a", name: "manual.pdf", url: "/files/manual.pdf"},
          %{id: "b", name: "draft.txt", status: "error", error: "Try again"},
          %{id: "c", name: "notes.txt"}
        ],
        on_remove: "remove",
        on_preview: "preview",
        class: "custom-upload",
        "data-test": "upload"
      )

    refute html =~ ~s(type="file")
    assert html =~ ~s(href="/files/manual.pdf")
    assert html =~ ~s(target="_blank")
    assert html =~ ~s(phx-click="remove")
    assert html =~ ~s(phx-value-id="a")
    assert html =~ ~s(phx-click="preview")
    assert html =~ "Try again"
    assert html =~ ~s(class="ar-upload custom-upload")
    assert html =~ ~s(data-test="upload")
  end

  test "supports every list type and LiveView image previews" do
    upload = config([entry("1", "photo.png", 100, done?: true, client_type: "image/png")])

    for list_type <- Upload.upload_list_types() do
      html =
        render_component(&Upload.upload/1,
          id: "images",
          upload: upload,
          list_type: list_type,
          drag: list_type == "picture-card"
        )

      assert html =~ ~s(data-list-type="#{list_type}")
      if list_type != "text", do: assert(html =~ ~s(data-phx-hook="Phoenix.LiveImgPreview"))
      assert html =~ ~s(aria-label="已上传文件")
    end
  end

  test "renders drag and picture-card triggers with drop targets" do
    drag = render_component(&Upload.upload/1, id: "drag", upload: config(), drag: true)
    assert drag =~ "ar-upload-dropzone"
    assert drag =~ ~s(phx-drop-target="phx-files")
    assert drag =~ "拖拽文件到这里，或点击上传"

    card =
      render_component(&Upload.upload/1,
        id: "card",
        upload: config(),
        list_type: "picture-card",
        drag: true
      )

    assert card =~ "ar-upload-card"
    assert card =~ ~s(phx-drop-target="phx-files")
  end

  test "supports disabled state, hidden lists, and hiding the trigger at the limit" do
    disabled =
      render_component(&Upload.upload/1, id: "disabled", upload: config(), disabled: true)

    assert disabled =~ ~s(data-disabled="true")
    assert disabled =~ "disabled"

    hidden =
      render_component(&Upload.upload/1,
        id: "hidden",
        upload: config([entry("1", "one.txt", 0)]),
        show_file_list: false,
        hide_on_limit: true
      )

    refute hidden =~ ~s(aria-label="已上传文件")
    refute hidden =~ ~s(type="file")
  end

  test "supports custom trigger, tip, and remove icon slots" do
    html =
      render_component(&Upload.upload/1,
        id: "custom",
        upload: config([entry("1", "one.txt", 0)]),
        trigger: text_slot(:trigger, "Choose a file"),
        tip_slot: text_slot(:tip_slot, "Rich requirements"),
        remove_icon: text_slot(:remove_icon, "Remove")
      )

    assert html =~ "Choose a file"
    assert html =~ "Rich requirements"
    assert html =~ "Remove"
  end

  defp config(entries \\ []) do
    %UploadConfig{
      name: :files,
      ref: "phx-files",
      max_entries: 1,
      accept: :any,
      entries: entries,
      auto_upload?: true,
      allowed?: true
    }
  end

  defp entry(ref, name, progress, opts \\ []) do
    struct!(
      UploadEntry,
      Keyword.merge(
        [
          ref: ref,
          upload_ref: "phx-files",
          client_name: name,
          client_size: 1000,
          client_type: "application/octet-stream",
          progress: progress,
          preflighted?: progress > 0,
          valid?: true
        ],
        opts
      )
    )
  end

  defp text_slot(name, content) do
    [%{__slot__: name, inner_block: fn _, _ -> content end}]
  end
end
