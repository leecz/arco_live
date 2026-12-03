defmodule ArcoLiveTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest
  use ArcoLive

  test "imports ar_button" do
    html = render_component(&ar_button/1, label: "保存")

    assert html =~ "保存"
    assert html =~ ~s(class="ar-button")
  end

  test "imports ar_icon" do
    html = render_component(&ar_icon/1, name: "check", label: "完成")

    assert html =~ ~s(class="ar-icon")
    assert html =~ ~s(aria-label="完成")
  end

  test "imports ar_image" do
    html = render_component(&ar_image/1, id: "cover", src: "/cover.jpg", alt: "Cover")
    assert html =~ ~s(phx-hook="ArcoLiveImage")
    assert html =~ ~s(alt="Cover")
  end

  test "imports ar_avatar and ar_avatar_group" do
    avatar = render_component(&ar_avatar/1, id: "avatar", label: "A")
    assert avatar =~ ~s(phx-hook="ArcoLiveAvatar")
    assert avatar =~ ~s(aria-label="A")

    group = render_component(&ar_avatar_group/1, id: "team", items: ["A", "B"])
    assert group =~ ~s(role="group")
    assert group =~ ~s(id="team-avatar-1")
  end

  test "imports ar_card, ar_card_meta, and ar_card_grid" do
    card = render_component(&ar_card/1, title: "Card")
    assert card =~ ~r/<article/
    assert card =~ "Card"

    meta = render_component(&ar_card_meta/1, title: "Meta")
    assert meta =~ ~s(class="ar-card-meta")

    grid =
      render_component(&ar_card_grid/1,
        inner_block: [%{__slot__: :inner_block, inner_block: fn _, _ -> "Grid" end}]
      )

    assert grid =~ "Grid"
  end

  test "imports ar_button_group" do
    html =
      render_component(&ar_button_group/1,
        inner_block: [%{__slot__: :inner_block, inner_block: fn _, _ -> "发布" end}]
      )

    assert html =~ "发布"
    assert html =~ ~s(class="ar-button-group")
  end

  test "imports ar_table" do
    html =
      render_component(&ar_table/1,
        id: "users",
        rows: [%{id: 1, name: "Jane"}],
        col: [
          %{
            __slot__: :col,
            label: "Name",
            inner_block: fn _, row -> row.name end
          }
        ]
      )

    assert html =~ "Jane"
    assert html =~ ~s(class="ar-table")
  end

  test "imports ar_input" do
    html = render_component(&ar_input/1, name: "username", label: "Username")

    assert html =~ ~s(class="ar-input")
    assert html =~ ~s(name="username")
    assert html =~ "Username"
  end

  test "imports ar_auto_complete" do
    html = render_component(&ar_auto_complete/1, id: "language", options: ["Elixir"])

    assert html =~ ~s(phx-hook="ArcoLiveAutoComplete")
    assert html =~ ~s(role="combobox")
    assert html =~ "Elixir"
  end

  test "imports ar_mentions" do
    html = render_component(&ar_mentions/1, id: "comment", options: ["alice"])

    assert html =~ ~s(phx-hook="ArcoLiveMentions")
    assert html =~ ~r/<textarea[^>]*role="combobox"/
    assert html =~ "alice"
  end

  test "imports ar_verification_code" do
    html = render_component(&ar_verification_code/1, id: "code", value: "012345")

    assert html =~ ~s(phx-hook="ArcoLiveVerificationCode")
    assert html =~ ~s(autocomplete="one-time-code")
    assert html =~ ~s(value="012345")
  end

  test "imports ar_input_number" do
    html = render_component(&ar_input_number/1, name: "quantity", value: 2)
    assert html =~ ~s(type="number")
    assert html =~ ~s(phx-hook="ArcoLiveInputNumber")
  end

  test "imports ar_input_tag" do
    html = render_component(&ar_input_tag/1, id: "skills", name: "skills", value: ["Elixir"])
    assert html =~ ~s(phx-hook="ArcoLiveInputTag")
    assert html =~ "Elixir"
  end

  test "imports ar_checkbox" do
    html = render_component(&ar_checkbox/1, id: "terms", label: "Accept terms")

    assert html =~ ~s(type="checkbox")
    assert html =~ "Accept terms"
  end

  test "imports ar_color_picker" do
    html = render_component(&ar_color_picker/1, id: "brand", name: "brand")
    assert html =~ ~s(phx-hook="ArcoLiveColorPicker")
    assert html =~ ~s(popover="auto")
  end

  test "imports ar_checkbox_group" do
    html =
      render_component(&ar_checkbox_group/1,
        id: "features",
        options: ["comments", "sharing"]
      )

    assert html =~ ~s(data-direction="horizontal")
    assert html =~ "comments"
    assert html =~ "sharing"
  end

  test "imports ar_select" do
    html = render_component(&ar_select/1, id: "country", options: ["us", "ca"])

    assert html =~ "us"
    assert html =~ "ca"
    assert html =~ ~s(phx-hook="ArcoLiveSelect")
  end

  test "imports ar_radio" do
    html = render_component(&ar_radio/1, name: "visibility", value: "public", label: "Public")
    assert html =~ ~s(type="radio")
    assert html =~ "Public"
  end

  test "imports ar_radio_group" do
    html = render_component(&ar_radio_group/1, id: "visibility", options: ["public", "private"])
    assert html =~ ~s(data-direction="horizontal")
    assert html =~ "public"
    assert html =~ "private"
  end

  test "imports ar_switch" do
    html = render_component(&ar_switch/1, name: "notifications", label: "Notifications")
    assert html =~ ~s(role="switch")
    assert html =~ "Notifications"
  end

  test "imports ar_slider" do
    html = render_component(&ar_slider/1, id: "volume", name: "volume", label: "Volume")
    assert html =~ ~s(type="range")
    assert html =~ "Volume"
  end

  test "imports ar_form and ar_form_item" do
    html =
      render_component(&ar_form/1,
        for: %{},
        inner_block: [
          %{
            __slot__: :inner_block,
            inner_block: fn _, _ -> "Form content" end
          }
        ]
      )

    assert html =~ ~r/<form[^>]*class="ar-form"/
    assert html =~ "Form content"

    item = render_component(&ar_form_item/1, label: "Name", for: "name", inner_block: [])
    assert item =~ ~r/<label[^>]*for="name"/
  end

  test "imports ar_date_picker" do
    html =
      render_component(&ar_date_picker/1, id: "birthday", name: "birthday", label: "Birthday")

    assert html =~ ~s(type="date")
    assert html =~ ~s(phx-hook="ArcoLiveDatePicker")
    assert html =~ "Birthday"
  end

  test "imports ar_time_picker" do
    html = render_component(&ar_time_picker/1, id: "meeting", value: "09:30")
    assert html =~ ~s(phx-hook="ArcoLiveTimePicker")
    assert html =~ "09:30"
  end

  test "imports ar_date_range_picker" do
    html =
      render_component(&ar_date_range_picker/1,
        id: "travel-dates",
        name: "travel_dates",
        value: ["2024-06-10", "2024-06-20"],
        label: "出行日期"
      )

    assert html =~ ~s(class="ar-date-picker ar-date-range-picker")
    assert html =~ "2024-06-10"
    assert html =~ "2024-06-20"
    assert html =~ "出行日期"
  end

  test "imports ar_tree and ar_tree_select" do
    nodes = [%{key: "documents", label: "文档", children: [%{key: "guides", label: "指南"}]}]

    tree =
      render_component(&ar_tree/1, id: "documents", nodes: nodes, expanded_keys: ["documents"])

    assert tree =~ ~s(phx-hook="ArcoLiveTree")
    assert tree =~ "指南"

    select = render_component(&ar_tree_select/1, id: "category", nodes: nodes, value: "guides")
    assert select =~ ~s(phx-hook="ArcoLiveTreeSelect")
    assert select =~ "指南"
  end

  test "imports ar_tag" do
    html = render_component(&ar_tag/1, label: "标签", color: "primary", closable: true)
    assert html =~ ~s(phx-hook="ArcoLiveTag")
    assert html =~ "标签"
    assert html =~ ~s(data-color="primary")
  end

  test "imports ar_tabs" do
    html =
      render_component(&ar_tabs/1,
        id: "settings",
        tab: [
          %{
            __slot__: :tab,
            key: "general",
            title: "General",
            inner_block: fn _, _ -> "General settings" end
          }
        ]
      )

    assert html =~ ~s(phx-hook="ArcoLiveTabs")
    assert html =~ "General settings"
  end

  test "imports ar_pagination" do
    html = render_component(&ar_pagination/1, id: "results", total: 100, current: 2)

    assert html =~ ~s(phx-hook="ArcoLivePagination")
    assert html =~ ~s(aria-current="page")
  end

  test "imports ar_menu" do
    html =
      render_component(&ar_menu/1,
        id: "main-menu",
        items: [%{key: "home", label: "Home"}]
      )

    assert html =~ ~s(phx-hook="ArcoLiveMenu")
    assert html =~ "Home"
  end

  test "imports ar_breadcrumb" do
    html =
      render_component(&ar_breadcrumb/1,
        id: "pages",
        items: [%{label: "Home", href: "/"}, %{label: "Current"}]
      )

    assert html =~ ~s(phx-hook="ArcoLiveBreadcrumb")
    assert html =~ ~s(aria-current="page")
  end

  test "imports ar_dropdown" do
    html =
      render_component(&ar_dropdown/1,
        id: "actions",
        label: "Actions",
        items: [%{key: "edit", label: "Edit"}]
      )

    assert html =~ ~s(phx-hook="ArcoLiveDropdown")
    assert html =~ ~s(phx-hook="ArcoLiveMenu")
    assert html =~ "Actions"
  end

  test "imports ar_modal and ar_drawer" do
    inner_block = [%{__slot__: :inner_block, inner_block: fn _, _ -> "Content" end}]

    modal = render_component(&ar_modal/1, id: "modal", title: "Modal", inner_block: inner_block)
    assert modal =~ ~s(data-kind="modal")
    assert modal =~ ~s(phx-hook="ArcoLiveDialog")

    drawer =
      render_component(&ar_drawer/1, id: "drawer", title: "Drawer", inner_block: inner_block)

    assert drawer =~ ~s(data-kind="drawer")
    assert drawer =~ ~s(phx-hook="ArcoLiveDialog")
  end

  test "imports ar_tooltip" do
    trigger = [
      %{
        __slot__: :trigger_content,
        inner_block: fn _, _ -> Phoenix.HTML.raw("<button>Help</button>") end
      }
    ]

    html =
      render_component(&ar_tooltip/1,
        id: "help",
        content: "Helpful text",
        trigger_content: trigger
      )

    assert html =~ ~s(role="tooltip")
    assert html =~ "Helpful text"
  end

  test "imports ar_alert and ar_message" do
    alert = render_component(&ar_alert/1, id: "alert", status: "success", label: "Saved")
    assert alert =~ ~s(phx-hook="ArcoLiveAlert")
    assert alert =~ ~s(data-status="success")

    message = render_component(&ar_message/1, id: "message", label: "Saved")
    assert message =~ ~s(phx-hook="ArcoLiveMessage")
    assert message =~ ~s(popover="manual")
  end

  test "imports ar_notification and ar_popconfirm" do
    notification =
      render_component(&ar_notification/1, id: "notice", title: "Saved", label: "Complete")

    assert notification =~ ~s(phx-hook="ArcoLiveNotification")

    trigger = [
      %{__slot__: :trigger, inner_block: fn _, _ -> Phoenix.HTML.raw("<button>Open</button>") end}
    ]

    popconfirm = render_component(&ar_popconfirm/1, id: "confirm", trigger: trigger)
    assert popconfirm =~ ~s(phx-hook="ArcoLivePopconfirm")
    assert popconfirm =~ ~s(popover="auto")
  end

  test "imports ar_statistic" do
    html =
      render_component(&ar_statistic/1,
        id: "revenue",
        title: "Revenue",
        value: 12500,
        group_separator: true
      )

    assert html =~ ~s(phx-hook="ArcoLiveStatistic")
    assert html =~ "12,500"
  end

  test "imports ar_upload" do
    upload = %Phoenix.LiveView.UploadConfig{name: :files, ref: "phx-files", accept: :any}
    html = render_component(&ar_upload/1, id: "files", upload: upload)

    assert html =~ ~s(phx-hook="ArcoLiveUpload")
    assert html =~ ~s(type="file")
  end

  test "exposes prefixed component metadata" do
    components = ArcoLive.__components__()

    assert components.ar_button == ArcoLive.Button.__components__().button
    assert components.ar_icon == ArcoLive.Icon.__components__().icon
    assert components.ar_image == ArcoLive.Image.__components__().image
    assert components.ar_avatar == ArcoLive.Avatar.__components__().avatar
    assert components.ar_avatar_group == ArcoLive.Avatar.__components__().avatar_group
    assert components.ar_card == ArcoLive.Card.__components__().card
    assert components.ar_card_meta == ArcoLive.Card.__components__().card_meta
    assert components.ar_card_grid == ArcoLive.Card.__components__().card_grid
    assert components.ar_button_group == ArcoLive.ButtonGroup.__components__().button_group
    assert components.ar_space == ArcoLive.Space.__components__().space
    assert components.ar_table == ArcoLive.Table.__components__().table
    assert components.ar_input == ArcoLive.Input.__components__().input
    assert components.ar_auto_complete == ArcoLive.AutoComplete.__components__().auto_complete
    assert components.ar_mentions == ArcoLive.Mentions.__components__().mentions

    assert components.ar_verification_code ==
             ArcoLive.VerificationCode.__components__().verification_code

    assert components.ar_input_number == ArcoLive.InputNumber.__components__().input_number
    assert components.ar_input_tag == ArcoLive.InputTag.__components__().input_tag
    assert components.ar_checkbox == ArcoLive.Checkbox.__components__().checkbox
    assert components.ar_color_picker == ArcoLive.ColorPicker.__components__().color_picker
    assert components.ar_checkbox_group == ArcoLive.Checkbox.__components__().checkbox_group
    assert components.ar_select == ArcoLive.Select.__components__().select
    assert components.ar_radio == ArcoLive.Radio.__components__().radio
    assert components.ar_radio_group == ArcoLive.Radio.__components__().radio_group
    assert components.ar_switch == ArcoLive.Switch.__components__().switch
    assert components.ar_slider == ArcoLive.Slider.__components__().slider
    assert components.ar_form == ArcoLive.Form.__components__().form
    assert components.ar_form_item == ArcoLive.Form.__components__().form_item
    assert components.ar_date_picker == ArcoLive.DatePicker.__components__().date_picker
    assert components.ar_time_picker == ArcoLive.TimePicker.__components__().time_picker

    assert components.ar_date_range_picker ==
             ArcoLive.DateRangePicker.__components__().date_range_picker

    assert components.ar_tree == ArcoLive.Tree.__components__().tree
    assert components.ar_tree_select == ArcoLive.TreeSelect.__components__().tree_select
    assert components.ar_tag == ArcoLive.Tag.__components__().tag
    assert components.ar_tabs == ArcoLive.Tabs.__components__().tabs
    assert components.ar_pagination == ArcoLive.Pagination.__components__().pagination
    assert components.ar_menu == ArcoLive.Menu.__components__().menu
    assert components.ar_breadcrumb == ArcoLive.Breadcrumb.__components__().breadcrumb
    assert components.ar_dropdown == ArcoLive.Dropdown.__components__().dropdown
    assert components.ar_modal == ArcoLive.Modal.__components__().modal
    assert components.ar_drawer == ArcoLive.Drawer.__components__().drawer
    assert components.ar_tooltip == ArcoLive.Tooltip.__components__().tooltip
    assert components.ar_alert == ArcoLive.Alert.__components__().alert
    assert components.ar_message == ArcoLive.Message.__components__().message
    assert components.ar_notification == ArcoLive.Notification.__components__().notification
    assert components.ar_popconfirm == ArcoLive.Popconfirm.__components__().popconfirm
    assert components.ar_statistic == ArcoLive.Statistic.__components__().statistic
    assert components.ar_upload == ArcoLive.Upload.__components__().upload
  end
end
