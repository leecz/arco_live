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

  test "imports ar_checkbox" do
    html = render_component(&ar_checkbox/1, id: "terms", label: "Accept terms")

    assert html =~ ~s(type="checkbox")
    assert html =~ "Accept terms"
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

  test "exposes prefixed component metadata" do
    components = ArcoLive.__components__()

    assert components.ar_button == ArcoLive.Button.__components__().button
    assert components.ar_icon == ArcoLive.Icon.__components__().icon
    assert components.ar_button_group == ArcoLive.ButtonGroup.__components__().button_group
    assert components.ar_space == ArcoLive.Space.__components__().space
    assert components.ar_table == ArcoLive.Table.__components__().table
    assert components.ar_input == ArcoLive.Input.__components__().input
    assert components.ar_checkbox == ArcoLive.Checkbox.__components__().checkbox
    assert components.ar_checkbox_group == ArcoLive.Checkbox.__components__().checkbox_group
    assert components.ar_select == ArcoLive.Select.__components__().select
    assert components.ar_radio == ArcoLive.Radio.__components__().radio
    assert components.ar_radio_group == ArcoLive.Radio.__components__().radio_group
    assert components.ar_switch == ArcoLive.Switch.__components__().switch
    assert components.ar_slider == ArcoLive.Slider.__components__().slider
    assert components.ar_form == ArcoLive.Form.__components__().form
    assert components.ar_form_item == ArcoLive.Form.__components__().form_item
    assert components.ar_date_picker == ArcoLive.DatePicker.__components__().date_picker

    assert components.ar_date_range_picker ==
             ArcoLive.DateRangePicker.__components__().date_range_picker

    assert components.ar_tree == ArcoLive.Tree.__components__().tree
    assert components.ar_tree_select == ArcoLive.TreeSelect.__components__().tree_select
    assert components.ar_tag == ArcoLive.Tag.__components__().tag
    assert components.ar_tabs == ArcoLive.Tabs.__components__().tabs
    assert components.ar_pagination == ArcoLive.Pagination.__components__().pagination
  end
end
