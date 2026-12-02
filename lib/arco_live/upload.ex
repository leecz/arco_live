defmodule ArcoLive.Upload do
  @moduledoc """
  Renders an Arco styled upload control backed by Phoenix LiveView uploads.

  Pass an `UploadConfig` from `allow_upload/3`. Selection, drag and drop, progress,
  and image previews use LiveView's native upload lifecycle. Cancellation emits
  `on_cancel` with `ref` and `upload`; handle it with `cancel_upload/3`.
  The component renders its own form, so do not nest it inside another form.
  """

  use Phoenix.Component

  import ArcoLive.Button, only: [button: 1]
  import ArcoLive.Icon, only: [icon: 1]

  alias Phoenix.LiveView.UploadEntry

  @upload_list_types ~w(text picture-list picture-card)

  def upload_list_types, do: @upload_list_types

  attr(:id, :string, required: true, doc: "Unique upload ID used for inputs, errors, and files.")

  attr(:upload, :any,
    default: nil,
    doc: "UploadConfig from `allow_upload/3`. Nil renders only the supplied `files`."
  )

  attr(:files, :list,
    default: [],
    doc: "Existing file maps with `id`, `name`, `url`, `status`, `progress`, and `error`."
  )

  attr(:list_type, :string,
    values: @upload_list_types,
    default: "text",
    doc: "Displays files as text rows, image rows, or picture cards."
  )

  attr(:drag, :boolean, default: false, doc: "Enables the drag-and-drop upload area.")

  attr(:disabled, :boolean,
    default: false,
    doc: "Disables selection, dropping, and file actions."
  )

  attr(:label, :string, default: "上传文件", doc: "Accessible name and default button label.")

  attr(:drag_label, :string,
    default: "拖拽文件到这里，或点击上传",
    doc: "Main instruction displayed in the drop area."
  )

  attr(:tip, :string, default: nil, doc: "Persistent file requirements or supplemental help.")
  attr(:show_file_list, :boolean, default: true, doc: "Shows existing files and upload entries.")

  attr(:hide_on_limit, :boolean,
    default: false,
    doc: "Hides the trigger when the file count reaches `max_entries`."
  )

  attr(:on_change, :string,
    default: "validate",
    doc: "Form `phx-change` event used to validate and preflight selected files."
  )

  attr(:on_submit, :string,
    default: "save",
    doc: "Form `phx-submit` event used to submit entries when auto-upload is disabled."
  )

  attr(:on_cancel, :string,
    default: "cancel-upload",
    doc: "LiveView event with `ref` and `upload` for cancelling an upload entry."
  )

  attr(:on_remove, :string,
    default: "remove-file",
    doc: "LiveView event with `id` for removing an existing file."
  )

  attr(:on_preview, :string,
    default: nil,
    doc: "Optional LiveView preview event with `id` for entries without a URL."
  )

  attr(:remove_label, :string, default: "删除文件", doc: "Accessible name for remove buttons.")
  attr(:preview_label, :string, default: "预览文件", doc: "Accessible name for preview buttons.")
  attr(:rest, :global, doc: "Additional HTML attributes for the upload container.")

  slot(:trigger, doc: "Custom non-interactive content inside the upload trigger button.")
  slot(:tip_slot, doc: "Rich help content used instead of the tip attribute.")
  slot(:remove_icon, doc: "Custom icon displayed in all remove buttons.")

  def upload(assigns) do
    {class, rest} = Map.pop(assigns.rest, :class)
    existing_files = Enum.map(assigns.files, &normalize_file(&1, assigns.on_remove))
    live_files = normalize_entries(assigns.upload, assigns.id, assigns.on_cancel)
    files = existing_files ++ live_files
    has_tip = not is_nil(assigns.tip) || assigns.tip_slot != []

    hide_trigger =
      is_nil(assigns.upload) ||
        (assigns.hide_on_limit && length(files) >= assigns.upload.max_entries)

    assigns =
      assigns
      |> assign(:rest, rest)
      |> assign(:class, ["ar-upload", class])
      |> assign(:files, files)
      |> assign(:global_errors, global_errors(assigns.upload))
      |> assign(:hide_trigger, hide_trigger)
      |> assign(:has_tip, has_tip)

    ~H"""
    <form
      id={@id}
      class={@class}
      data-list-type={@list_type}
      data-drag={to_string(@drag)}
      data-disabled={to_string(@disabled)}
      data-dragging="false"
      phx-change={@on_change}
      phx-submit={@on_submit}
      phx-hook="ArcoLiveUpload"
      {@rest}
    >
      <%= if @list_type == "picture-card" do %>
        {upload_list(assigns)}
        {upload_trigger(assigns)}
      <% else %>
        {upload_trigger(assigns)}
        {global_error_list(assigns)}
        {upload_list(assigns)}
      <% end %>
      <div :if={@list_type == "picture-card" && @has_tip} id={"#{@id}-tip"} class="ar-upload-tip">
        {if @tip_slot == [], do: @tip, else: render_slot(@tip_slot)}
      </div>
      {if @list_type == "picture-card", do: global_error_list(assigns)}
    </form>
    """
  end

  defp upload_trigger(assigns) do
    ~H"""
    <div :if={!@hide_trigger} class="ar-upload-trigger">
      <.live_file_input
        :if={@upload}
        upload={@upload}
        class="ar-upload-input"
        aria-label={@label}
        aria-describedby={@has_tip && "#{@id}-tip"}
        disabled={@disabled}
      />
      <.button
        :if={!@drag && @list_type != "picture-card"}
        variant="primary"
        disabled={@disabled}
        label={if @trigger == [], do: @label}
        data-part="upload-trigger"
      >
        <:icon :if={@trigger == []}><.icon name="upload" /></:icon>
        {render_slot(@trigger)}
      </.button>
      <button
        :if={@drag && @list_type != "picture-card"}
        type="button"
        class="ar-upload-dropzone"
        disabled={@disabled}
        aria-label={@drag_label}
        data-part="upload-trigger"
        data-part-dropzone
        phx-drop-target={@upload && @upload.ref}
      >
        <%= if @trigger == [] do %>
          <.icon name="plus" />
          <span class="ar-upload-drag-label">{@drag_label}</span>
          <span :if={@has_tip} id={"#{@id}-tip"} class="ar-upload-dropzone-tip">
            {if @tip_slot == [], do: @tip, else: render_slot(@tip_slot)}
          </span>
        <% else %>
          {render_slot(@trigger)}
        <% end %>
      </button>
      <button
        :if={@list_type == "picture-card"}
        type="button"
        class="ar-upload-card"
        disabled={@disabled}
        aria-label={@label}
        data-part="upload-trigger"
        data-part-dropzone
        phx-drop-target={@drag && @upload && @upload.ref}
      >
        <.icon :if={@trigger == []} name="plus" />
        {render_slot(@trigger)}
      </button>
      <div
        :if={!@drag && @list_type != "picture-card" && @has_tip}
        id={"#{@id}-tip"}
        class="ar-upload-tip"
      >
        {if @tip_slot == [], do: @tip, else: render_slot(@tip_slot)}
      </div>
    </div>
    """
  end

  defp global_error_list(assigns) do
    ~H"""
    <div :if={@global_errors != []} class="ar-upload-global-errors" role="alert">
      <div :for={error <- @global_errors}>{error}</div>
    </div>
    """
  end

  defp upload_list(assigns) do
    ~H"""
    <ul :if={@show_file_list && @files != []} class="ar-upload-list" aria-label="已上传文件">
      <li
        :for={file <- @files}
        id={"#{@id}-file-#{file.id}"}
        class="ar-upload-item"
        data-status={file.status}
      >
        <%= if @list_type == "picture-card" do %>
          <div class="ar-upload-picture">
            <%= if file.status in ["uploading", "init"] do %>
              {upload_progress(file)}
            <% else %>
              {file_preview(file, @id, @list_type)}
              <div class="ar-upload-picture-mask">
                {file_error(file)}
                <div class="ar-upload-picture-actions">
                  {preview_button(file, @preview_label, @on_preview)}
                  {remove_button(file, @remove_label, @remove_icon, @disabled)}
                </div>
              </div>
            <% end %>
          </div>
        <% else %>
          <div :if={@list_type == "picture-list"} class="ar-upload-thumbnail">
            {file_preview(file, @id, @list_type)}
          </div>
          <div class="ar-upload-item-content">
            <div class="ar-upload-item-row">
              <span :if={@list_type == "text"} class="ar-upload-file-icon">
                <.icon name={file.icon} />
              </span>
              <div class="ar-upload-name">
                <%= if file.url do %>
                  <a href={file.url} target="_blank" rel="noopener noreferrer">{file.name}</a>
                <% else %>
                  <span>{file.name}</span>
                <% end %>
              </div>
              <.icon :if={file.status == "done"} class="ar-upload-success" name="check" />
              {preview_button(file, @preview_label, @on_preview)}
              {remove_button(file, @remove_label, @remove_icon, @disabled)}
            </div>
            {upload_progress(file)}
            {file_error(file)}
          </div>
        <% end %>
      </li>
    </ul>
    """
  end

  defp file_preview(%{entry: %UploadEntry{} = entry, image?: true} = file, id, _list_type) do
    assigns = %{file: file, entry: entry, id: id}

    ~H"""
    <.live_img_preview
      id={"#{@id}-preview-#{@entry.ref}"}
      entry={@entry}
      alt={@file.name}
      width="80"
      height="80"
    />
    """
  end

  defp file_preview(file, _id, _list_type) do
    assigns = %{file: file}

    ~H"""
    <img :if={@file.url} src={@file.url} alt={@file.name} loading="lazy" />
    <span :if={!@file.url} class="ar-upload-preview-fallback">
      <.icon name={@file.icon} />
    </span>
    """
  end

  defp upload_progress(file) do
    assigns = %{file: file}

    ~H"""
    <div :if={@file.status in ["uploading", "init"]} class="ar-upload-progress">
      <progress max="100" value={@file.progress} aria-label={"#{@file.name}上传进度"}></progress>
      <span aria-hidden="true">{@file.progress}%</span>
    </div>
    """
  end

  defp file_error(file) do
    assigns = %{file: file}

    ~H"""
    <span :if={@file.error} class="ar-upload-error" role="alert">
      <.icon name="exclamation_circle_fill" /> {@file.error}
    </span>
    """
  end

  defp preview_button(file, label, on_preview) do
    assigns = %{file: file, label: label, on_preview: on_preview}

    ~H"""
    <.button
      :if={@file.url && @file.status != "error"}
      href={@file.url}
      target="_blank"
      variant="text"
      size="small"
      icon_only={true}
      class="ar-upload-action"
      aria-label={"#{@label}：#{@file.name}"}
    >
      <:icon><.icon name="eye" /></:icon>
    </.button>
    <.button
      :if={!@file.url && @on_preview && @file.status != "error"}
      variant="text"
      size="small"
      icon_only={true}
      class="ar-upload-action"
      aria-label={"#{@label}：#{@file.name}"}
      phx-click={@on_preview}
      phx-value-id={@file.id}
    >
      <:icon><.icon name="eye" /></:icon>
    </.button>
    """
  end

  defp remove_button(file, label, remove_icon, disabled) do
    assigns = %{file: file, label: label, remove_icon: remove_icon, disabled: disabled}

    ~H"""
    <.button
      :if={@file.remove_event}
      variant="text"
      size="small"
      icon_only={true}
      class="ar-upload-action ar-upload-remove"
      disabled={@disabled}
      aria-label={"#{@label}：#{@file.name}"}
      phx-click={@file.remove_event}
      phx-value-id={@file.id}
      phx-value-ref={@file.ref}
      phx-value-upload={@file.upload_name}
    >
      <:icon>
        <.icon :if={@remove_icon == []} name="delete" />
        {render_slot(@remove_icon)}
      </:icon>
    </.button>
    """
  end

  defp normalize_entries(nil, _id, _on_cancel), do: []

  defp normalize_entries(upload, _id, on_cancel) do
    for entry <- upload.entries do
      errors = upload_errors(upload, entry)

      %{
        id: entry.ref,
        ref: entry.ref,
        upload_name: upload.name,
        name: entry.client_name || "未命名文件",
        type: entry.client_type || "",
        url: nil,
        entry: entry,
        status: entry_status(entry, errors),
        progress: normalize_progress(entry.progress),
        error: error_text(errors),
        icon: file_icon(entry.client_type, entry.client_name),
        image?: image?(entry.client_type, entry.client_name),
        remove_event: on_cancel
      }
    end
  end

  defp normalize_file(file, on_remove) do
    name = Map.get(file, :name, "未命名文件")
    type = Map.get(file, :type, "")
    status = Map.get(file, :status, "done")
    errors = file |> Map.get(:error) |> List.wrap() |> Enum.reject(&is_nil/1)

    %{
      id: to_string(Map.get(file, :id) || Map.get(file, :ref) || name),
      ref: Map.get(file, :ref),
      upload_name: nil,
      name: name,
      type: type,
      url: Map.get(file, :url),
      entry: nil,
      status: status,
      progress:
        normalize_progress(Map.get(file, :progress, if(status == "done", do: 100, else: 0))),
      error: error_text(errors),
      icon: file_icon(type, name),
      image?: image?(type, name),
      remove_event: on_remove
    }
  end

  defp entry_status(_entry, errors) when errors != [], do: "error"
  defp entry_status(%{done?: true}, _errors), do: "done"
  defp entry_status(%{progress: 100}, _errors), do: "done"
  defp entry_status(%{preflighted?: true}, _errors), do: "uploading"
  defp entry_status(%{progress: progress}, _errors) when progress > 0, do: "uploading"
  defp entry_status(_entry, _errors), do: "init"

  defp normalize_progress(progress) do
    progress |> Kernel.round() |> max(0) |> min(100)
  end

  defp global_errors(nil), do: []
  defp global_errors(upload), do: upload |> upload_errors() |> error_text() |> List.wrap()

  defp error_text([]), do: nil
  defp error_text(nil), do: nil

  defp error_text(errors) when is_list(errors),
    do: errors |> Enum.map(&error_message/1) |> Enum.join("；")

  defp error_text(error), do: error_message(error)

  defp error_message(:too_large), do: "文件过大"
  defp error_message(:not_accepted), do: "文件类型不支持"
  defp error_message(:too_many_files), do: "文件数量超过限制"
  defp error_message(:external_client_failure), do: "上传失败，请重试"
  defp error_message(message) when is_binary(message), do: message
  defp error_message(reason), do: inspect(reason)

  defp image?(type, name),
    do:
      String.starts_with?(type || "", "image/") ||
        extension(name) in ~w(jpg jpeg png gif bmp webp svg)

  defp file_icon(type, name) do
    cond do
      String.starts_with?(type || "", "image/") -> "file_image"
      String.starts_with?(type || "", "video/") -> "file_video"
      String.starts_with?(type || "", "audio/") -> "file_audio"
      String.contains?(type || "", "pdf") || extension(name) == "pdf" -> "file_pdf"
      extension(name) in ~w(jpg jpeg png gif bmp webp svg) -> "file_image"
      extension(name) in ~w(mp4 m2v mkv mov webm) -> "file_video"
      extension(name) in ~w(mp3 wav wma ogg flac) -> "file_audio"
      true -> "file"
    end
  end

  defp extension(name) do
    name |> Path.extname() |> String.trim_leading(".") |> String.downcase()
  end
end
