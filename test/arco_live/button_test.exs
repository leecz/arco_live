defmodule ArcoLive.ButtonTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.Button

  test "renders Arco defaults and native button type" do
    html = render_component(&Button.button/1, inner_block: text_slot(:inner_block, "保存"))

    assert html =~ ~s(type="button")
    assert html =~ ~s(data-variant="secondary")
    assert html =~ ~s(data-status="default")
    assert html =~ ~s(data-size="medium")
    assert html =~ ~s(data-shape="square")
    assert html =~ ~s(aria-busy="false")
    assert html =~ ~s(phx-hook="ArcoLiveButton")
    assert html =~ "保存"
  end

  test "keeps native button attributes separate from visual attributes" do
    html =
      render_component(&Button.button/1,
        variant: "primary",
        status: "danger",
        size: "large",
        type: "submit",
        form: "editor",
        name: "operation",
        value: "delete",
        inner_block: text_slot(:inner_block, "删除")
      )

    assert html =~ ~s(data-variant="primary")
    assert html =~ ~s(data-status="danger")
    assert html =~ ~s(data-size="large")
    assert html =~ ~s(type="submit")
    assert html =~ ~s(form="editor")
    assert html =~ ~s(name="operation")
    assert html =~ ~s(value="delete")
  end

  test "loading replaces the icon and exposes busy and disabled states" do
    html =
      render_component(&Button.button/1,
        loading: true,
        loading_fixed_width: true,
        icon: text_slot(:icon, "图标"),
        inner_block: text_slot(:inner_block, "提交中")
      )

    assert html =~ ~s(aria-busy="true")
    assert html =~ ~s(aria-disabled="true")
    assert html =~ ~s(data-loading="true")
    assert html =~ ~s(data-loading-fixed-width="true")
    assert html =~ ~s(class="ar-button-spinner")
    refute html =~ "图标"
    assert html =~ "提交中"
  end

  test "infers icon-only buttons and renders shapes" do
    html =
      render_component(&Button.button/1,
        variant: "primary",
        shape: "circle",
        icon: text_slot(:icon, "关闭"),
        "aria-label": "关闭"
      )

    assert html =~ ~s(data-shape="circle")
    assert html =~ ~s(data-icon-only="true")
    assert html =~ ~s(aria-label="关闭")
    refute html =~ "ar-button-label"
  end

  test "treats a whitespace-only default slot as empty for icon-only buttons" do
    html =
      render_component(&Button.button/1,
        variant: "outline",
        icon: text_slot(:icon, "图标"),
        inner_block: text_slot(:inner_block, "\n  \n"),
        "aria-label": "完成"
      )

    assert html =~ ~s(data-icon-only="true")
    refute html =~ "ar-button-label"
  end

  test "explicit icon-only buttons suppress their default slot" do
    html =
      render_component(&Button.button/1,
        icon_only: true,
        icon: text_slot(:icon, "图标"),
        inner_block: text_slot(:inner_block, "不应显示"),
        "aria-label": "完成"
      )

    assert html =~ ~s(data-icon-only="true")
    refute html =~ "ar-button-label"
    refute html =~ "不应显示"
  end

  test "supports labels and exposes Storybook enums" do
    html = render_component(&Button.button/1, label: "保存")

    assert html =~ "保存"
    refute html =~ ~s(data-loading="false")
    refute html =~ ~s(data-disabled="false")
    refute html =~ ~s(data-long="false")
    refute html =~ ~s(data-icon-only="false")
    assert Button.button_variants() == ~w(primary secondary outline dashed text)
    assert Button.button_statuses() == ~w(success warning danger)
    assert Button.button_sizes() == ~w(mini small medium large)
    assert Button.button_shapes() == ~w(square circle round)
  end

  test "renders long buttons and allows Chinese spacing to be disabled" do
    html =
      render_component(&Button.button/1,
        long: true,
        auto_insert_space: false,
        inner_block: text_slot(:inner_block, "保存")
      )

    assert html =~ ~s(data-long="true")
    assert html =~ ~s(data-auto-insert-space="false")
  end

  test "renders link buttons with native anchor attributes" do
    html =
      render_component(&Button.button/1,
        href: "/docs",
        target: "_blank",
        rel: "noreferrer",
        inner_block: text_slot(:inner_block, "文档")
      )

    assert html =~ "<a"
    assert html =~ ~s(href="/docs")
    assert html =~ ~s(target="_blank")
    assert html =~ ~s(rel="noreferrer")
    refute html =~ "<button"
  end

  test "renders LiveView navigate links" do
    html =
      render_component(&Button.button/1,
        navigate: "/projects",
        inner_block: text_slot(:inner_block, "项目")
      )

    assert html =~ ~s(href="/projects")
    assert html =~ ~s(data-phx-link="redirect")
    assert html =~ ~s(data-phx-link-state="push")
  end

  test "renders LiveView patch links" do
    html =
      render_component(&Button.button/1,
        patch: "/projects?page=2",
        inner_block: text_slot(:inner_block, "下一页")
      )

    assert html =~ ~s(href="/projects?page=2")
    assert html =~ ~s(data-phx-link="patch")
    assert html =~ ~s(data-phx-link-state="push")
  end

  test "disabled links remove navigation and expose their state" do
    html =
      render_component(&Button.button/1,
        href: "/docs",
        disabled: true,
        inner_block: text_slot(:inner_block, "文档")
      )

    assert html =~ "<a"
    refute html =~ ~s(href="/docs")
    assert html =~ ~s(aria-disabled="true")
    assert html =~ ~s(data-disabled="true")
  end

  defp text_slot(name, content) do
    [%{__slot__: name, inner_block: fn _, _ -> content end}]
  end
end
