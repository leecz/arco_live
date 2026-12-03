defmodule ArcoLive.Storybook.Upload do
  @moduledoc false
  use PhoenixStorybook.Story, :example
  use ArcoLive

  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:existing_files, [
       %{id: "requirements", name: "requirements.pdf", status: "done", type: "application/pdf"},
       %{id: "legacy", name: "legacy-import.csv", status: "error", error: "上传失败，请重试"}
     ])
     |> allow_upload(:files, accept: :any, max_entries: 4, auto_upload: true)
     |> allow_upload(:drag, accept: :any, max_entries: 6, auto_upload: true)
     |> allow_upload(:pictures, accept: ["image/*"], max_entries: 4, auto_upload: true)
     |> allow_upload(:cards, accept: ["image/*"], max_entries: 4, auto_upload: true)
     |> allow_upload(:disabled, accept: :any, max_entries: 1, auto_upload: true)}
  end

  def handle_event("validate", _params, socket), do: {:noreply, socket}
  def handle_event("save", _params, socket), do: {:noreply, socket}

  def handle_event("cancel-upload", %{"upload" => upload, "ref" => ref}, socket) do
    {:noreply, cancel_upload(socket, upload, ref)}
  end

  def handle_event("remove-file", %{"id" => id}, socket) do
    {:noreply, update(socket, :existing_files, &Enum.reject(&1, fn file -> file.id == id end))}
  end

  def render(assigns) do
    ~H"""
    <div>
      <section style="margin-block-end: 32px">
        <h3>Basic</h3>
        <.ar_upload
          id="story-upload-basic"
          upload={@uploads.files}
          tip="支持任意文件，最多 4 个。"
          on_cancel="cancel-upload"
        />
      </section>
      <section style="margin-block-end: 32px">
        <h3>Drag and drop</h3>
        <.ar_upload
          id="story-upload-drag"
          upload={@uploads.drag}
          drag={true}
          tip="点击选择文件，或将文件拖拽到此区域。"
          on_cancel="cancel-upload"
        />
      </section>
      <section style="margin-block-end: 32px">
        <h3>Picture list</h3>
        <.ar_upload
          id="story-upload-pictures"
          upload={@uploads.pictures}
          list_type="picture-list"
          label="上传图片"
          tip="仅支持图片文件。"
          on_cancel="cancel-upload"
        />
      </section>
      <section style="margin-block-end: 32px">
        <h3>Picture card</h3>
        <.ar_upload
          id="story-upload-cards"
          upload={@uploads.cards}
          list_type="picture-card"
          label="添加图片"
          tip="上传后可预览或删除图片。"
          on_cancel="cancel-upload"
        />
      </section>
      <section style="margin-block-end: 32px">
        <h3>Existing files and errors</h3>
        <.ar_upload
          id="story-upload-existing"
          files={@existing_files}
          on_remove="remove-file"
        />
      </section>
      <section>
        <h3>Disabled</h3>
        <.ar_upload
          id="story-upload-disabled"
          upload={@uploads.disabled}
          drag={true}
          disabled={true}
          tip="当前不可上传文件。"
        />
      </section>
    </div>
    """
  end
end
