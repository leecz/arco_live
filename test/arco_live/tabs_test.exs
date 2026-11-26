defmodule ArcoLive.TabsTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.Tabs

  test "renders accessible tabs and the initial selected panel" do
    html =
      render_component(&Tabs.tabs/1,
        id: "settings",
        label: "Settings sections",
        tab: [
          tab_slot("general", "General", "General content"),
          tab_slot("security", "Security", "Security content")
        ]
      )

    assert html =~ ~s(class="ar-tabs")
    assert html =~ ~s(phx-hook="ArcoLiveTabs")
    assert html =~ ~s(role="tablist")
    assert html =~ ~s(aria-label="Settings sections")
    assert html =~ ~s(id="settings-tab-0")
    assert html =~ ~s(aria-selected="true")
    assert html =~ ~s(id="settings-panel-0")
    assert html =~ ~s(role="tabpanel")
    assert html =~ ~s(aria-labelledby="settings-tab-0")
    assert html =~ "General content"
    assert html =~ ~s(id="settings-panel-1")
    assert html =~ ~s(hidden="until-found")
    refute html =~ "aria-controls"
  end

  test "supports every public variant, size, position, and activation" do
    tabs = [tab_slot("one", "One", "First")]

    for variant <- Tabs.tabs_variants() do
      assert render_component(&Tabs.tabs/1, id: "tabs", variant: variant, tab: tabs) =~
               ~s(data-variant="#{variant}")
    end

    for size <- Tabs.tabs_sizes() do
      assert render_component(&Tabs.tabs/1, id: "tabs", size: size, tab: tabs) =~
               ~s(data-size="#{size}")
    end

    for position <- Tabs.tabs_positions() do
      html = render_component(&Tabs.tabs/1, id: "tabs", position: position, tab: tabs)
      assert html =~ ~s(data-position="#{position}")

      if position in ["left", "right"] do
        assert html =~ ~s(aria-orientation="vertical")
      end
    end

    for activation <- Tabs.tabs_activations() do
      assert render_component(&Tabs.tabs/1, id: "tabs", activation: activation, tab: tabs) =~
               ~s(data-activation="#{activation}")
    end
  end

  test "selects controlled, default, numeric, and first enabled keys" do
    tabs = [
      tab_slot("disabled", "Disabled", "Disabled content", disabled: true),
      tab_slot("second", "Second", "Second content"),
      tab_slot("third", "Third", "Third content")
    ]

    controlled =
      render_component(&Tabs.tabs/1,
        id: "tabs",
        active: "third",
        on_change: "change-tab",
        tab: tabs
      )

    assert controlled =~ ~s(data-active="third")
    assert controlled =~ ~s(data-on-change="change-tab")

    default = render_component(&Tabs.tabs/1, id: "tabs", default_active: "second", tab: tabs)
    assert default =~ ~s(data-active="second")

    fallback = render_component(&Tabs.tabs/1, id: "tabs", active: "disabled", tab: tabs)
    assert fallback =~ ~s(data-active="second")

    numeric =
      render_component(&Tabs.tabs/1, id: "tabs", active: 2, tab: [tab_slot(2, "Two", "2")])

    assert numeric =~ ~s(data-key="2")
    assert numeric =~ ~s(data-active="2")
  end

  test "renders icons, editable controls, extra content, and events" do
    html =
      render_component(&Tabs.tabs/1,
        id: "documents",
        variant: "card-gutter",
        editable: true,
        close_label: "Close document",
        add_label: "New document",
        on_change: "change-tab",
        on_tab_click: "click-tab",
        on_close: "close-tab",
        on_add: "add-tab",
        tab: [
          tab_slot("one", "One", "First", icon: "file"),
          tab_slot("two", "Two", "Second", closable: false)
        ],
        extra: text_slot(:extra, "Extra action"),
        add_icon: text_slot(:add_icon, "Custom add")
      )

    assert html =~ ~s(class="ar-icon")
    assert html =~ ~s(data-part="close")
    assert html =~ ~s(aria-keyshortcuts="Delete")
    assert html =~ ~s(aria-description="Close document")
    assert html =~ ~s(aria-label="New document")
    assert html =~ "Custom add"
    assert html =~ "Extra action"
    assert html =~ ~s(data-on-change="change-tab")
    assert html =~ ~s(data-on-tab-click="click-tab")
    assert html =~ ~s(data-on-close="close-tab")
    assert html =~ ~s(data-on-add="add-tab")
    assert html =~ ~s(data-key="two")
    refute html =~ ~s(data-closable="false")
  end

  test "only enables editing for card variants and supports hiding the add button" do
    tabs = [tab_slot("one", "One", "First")]

    line = render_component(&Tabs.tabs/1, id: "tabs", editable: true, tab: tabs)
    refute line =~ ~s(data-part="close")
    refute line =~ ~s(data-part="add")

    card =
      render_component(&Tabs.tabs/1,
        id: "tabs",
        variant: "card",
        editable: true,
        show_add_button: false,
        tab: tabs
      )

    assert card =~ ~s(data-part="close")
    refute card =~ ~s(data-part="add")
  end

  test "forwards classes, styles, and global attributes" do
    html =
      render_component(&Tabs.tabs/1,
        id: "tabs",
        class: "custom-tabs",
        style: "max-width:40rem",
        header_padding: false,
        "data-test": "tabs",
        tab: [tab_slot("one", "One", "First")]
      )

    assert html =~ ~s(class="ar-tabs custom-tabs")
    assert html =~ ~s(style="max-width:40rem")
    assert html =~ ~s(data-header-padding="false")
    assert html =~ ~s(data-test="tabs")
  end

  test "rejects duplicate tab keys" do
    assert_raise ArgumentError, "ArcoLive.Tabs tab keys must be unique", fn ->
      render_component(&Tabs.tabs/1,
        id: "tabs",
        tab: [tab_slot("same", "One", "First"), tab_slot("same", "Two", "Second")]
      )
    end
  end

  defp tab_slot(key, title, content, attrs \\ []) do
    Map.merge(
      %{
        __slot__: :tab,
        key: key,
        title: title,
        inner_block: fn _, _ -> content end
      },
      Map.new(attrs)
    )
  end

  defp text_slot(name, content) do
    [%{__slot__: name, inner_block: fn _, _ -> content end}]
  end
end
