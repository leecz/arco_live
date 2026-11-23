defmodule ArcoLive.ButtonGroupTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.ButtonGroup

  test "renders an accessible group with custom classes and content" do
    html =
      render_component(&ButtonGroup.button_group/1,
        class: "toolbar-actions",
        "aria-label": "发布操作",
        inner_block: [
          %{__slot__: :inner_block, inner_block: fn _, _ -> "按钮内容" end}
        ]
      )

    assert html =~ ~s(class="ar-button-group toolbar-actions")
    assert html =~ ~s(role="group")
    assert html =~ ~s(aria-label="发布操作")
    assert html =~ "按钮内容"
  end
end
