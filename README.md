# ArcoLive

ArcoLive 是一套基于 Phoenix LiveView、采用 Arco Design Token 的 HEEx 组件库。组件状态由 LiveView 管理，必要的浏览器交互通过 JavaScript Hooks 接入，发布时提供预构建 JS/CSS。

当前包含 Button、Icon、Button Group、Space、Table、Input、Checkbox、Select、Radio、Switch、Slider、Form、DatePicker、明暗主题、Hook 生命周期基类、资源构建和独立 Storybook。Modal 等组件将在后续阶段实现。

## 安装

```elixir
def deps do
  [
    {:arco_live, "~> 0.1.0"}
  ]
end
```

在组件或 LiveView 中统一导入：

```elixir
defmodule MyAppWeb.DemoLive do
  use MyAppWeb, :live_view
  use ArcoLive

  def render(assigns) do
    ~H"""
    <.ar_button variant="primary" size="medium">保存</.ar_button>
    <.ar_button variant="outline" status="danger">删除</.ar_button>
    <.ar_button variant="primary" type="submit" loading={@saving}>提交</.ar_button>
    """
  end
end
```

如与应用中的 `CoreComponents` 存在同名函数，可使用远程调用：

```heex
<ArcoLive.Button.button variant="primary">保存</ArcoLive.Button.button>
```

`variant`、`status` 和 `size` 只控制视觉效果；原生 `type` 保留 `button`、`submit`、`reset` 的 HTML 语义，默认值为 `button`。`variant="default"` 与 `secondary` 等价。

### Button 功能

```heex
<.ar_button variant="primary" shape="round">全圆角</.ar_button>
<.ar_button variant="primary" long loading_fixed_width loading={@saving}>保存</.ar_button>
<.ar_button variant="secondary" icon_only aria-label="关闭">
  <:icon><.ar_icon name="close" /></:icon>
</.ar_button>
<.ar_button variant="primary" href="/docs" target="_blank">文档</.ar_button>
<.ar_button label="使用 label 的按钮" />
<.ar_button navigate="/projects">项目</.ar_button>
<.ar_button patch="/projects?page=2">下一页</.ar_button>
```

支持 `mini/small/medium/large` 尺寸、`square/circle/round` 形状、自动纯图标宽度、撑满容器、固定宽度 loading、链接按钮以及 success/warning/danger 状态。禁用链接会移除 `href`；loading 按钮和链接通过 Hook 阻止点击及键盘激活。

Button Group 使用 `ar_button_group`：

```heex
<.ar_button_group aria-label="发布操作">
  <.ar_button variant="primary">发布</.ar_button>
  <.ar_button variant="primary" icon_only aria-label="确认">
    <:icon><.ar_icon name="check" /></:icon>
  </.ar_button>
</.ar_button_group>
```

按钮支持标准 `dir="rtl"`。两个汉字按钮默认自动增加字间距，可设置 `auto_insert_space={false}` 关闭。注册 `ArcoLive.Hooks` 后，`ArcoLiveButton` 会在 LiveView 更新时同步这些客户端行为。

## Icon

内置 SVG 位于 `lib/arco_live/icons/`，在编译期加载，文件名中的连字符会转换为下划线：

```heex
<.ar_icon name="check" />
<.ar_icon name="loading" size={32} spin />
<.ar_icon name="arrow_left" dir="rtl" />
<.ar_icon name="delete" label="删除" />
```

可通过 `width`、`height`、`view_box`、`fill`、`stroke`、`stroke_width` 覆盖 SVG 属性。方向性图标在 `dir="rtl"` 中自动镜像，装饰性图标默认对辅助技术隐藏。

自定义 SVG 和外部 symbol：

```heex
<.ar_icon view_box="0 0 48 48" label="自定义图标">
  <path d="M24 4 44 24 24 44 4 24Z" fill="currentColor" />
</.ar_icon>

<.ar_icon href="/icons.svg#check" label="完成" />
```

使用 `active_name` 和 `ArcoLiveIconTransition` 可跟随祖先 `data-state` 执行 `morph`、`crossfade` 或 `crossfade_rotate`；`transition="auto"` 会为填充路径图标选择 morph，为其他图标选择 crossfade_rotate。过渡根元素必须提供稳定 `id`，例如 `<.ar_icon id="disclosure-icon" ... />`，以便 LiveView 在补丁后保留 Hook 状态。

Arco SVG 与 Noora 过渡实现的版权及 MIT 许可记录见 `NOTICE`。

## Space

Space 用于排列按钮、文本或自定义内容，支持方向、对齐、换行、固定或双轴间距：

```heex
<.ar_space size="medium" wrap>
  <.ar_button variant="primary">保存</.ar_button>
  <.ar_button>取消</.ar_button>
</.ar_space>

<.ar_space direction="vertical" size={24}>
  <span>第一项</span>
  <span>第二项</span>
</.ar_space>
```

命名间距为 `mini` 4px、`small` 8px、`medium` 16px、`large` 24px；`size={32}` 表示数值像素，`size={[12, 24]}` 分别表示水平和垂直间距。`align` 支持 `start/center/end/baseline`。

使用重复 `item` 插槽可在相邻条目之间插入分隔符：

```heex
<.ar_space>
  <:item><span>第一项</span></:item>
  <:item><span>第二项</span></:item>
  <:item><span>第三项</span></:item>
  <:split><.ar_icon name="right" /></:split>
</.ar_space>
```

## Input

Input 用于单行文本输入，可直接绑定 Phoenix 表单字段：

```heex
<.ar_input
  field={@form[:email]}
  type="email"
  label="邮箱"
  hint="用于接收通知"
  autocomplete="email"
  required
/>
```

也可以直接传入 `name`、`value` 和 LiveView 事件。未传 `id` 时，使用表单字段 ID 或根据 `name` 生成稳定 ID：

```heex
<.ar_input
  name="query"
  value={@query}
  label="搜索"
  placeholder="输入关键词"
  allow_clear
  phx-change="search"
  phx-debounce="300"
/>
```

`size` 支持 `mini/small/default/large`，`status` 支持 `warning/error`。`error` 或表单字段的 `errors` 会显示错误消息、设置 `aria-invalid` 并关联 `aria-describedby`；`show_error_message={false}` 可隐藏消息但保留错误状态。原生 `type` 支持 text、email、password、search、tel、url、number 等 HTML 类型。

通过插槽添加内部前后缀或连接的 addon：

```heex
<.ar_input name="host" label="网站" value="arco" allow_clear>
  <:addon_before>https://</:addon_before>
  <:prefix>www.</:prefix>
  <:suffix><.ar_icon name="info_circle" /></:suffix>
  <:addon_after>.com</:addon_after>
</.ar_input>
```

`max_length` 设置原生字数限制，配合 `show_word_limit` 显示即时计数。密码输入默认显示可见性按钮，可用 `visibility` 设置初始状态、`visibility_toggle={false}` 关闭按钮。`allow_clear` 默认在本地清空并派发 `input/change`；配置 `clear_event` 后由 LiveView 受控清空。另支持 `disabled`、`readonly`、`required`、`loading`、自定义 `height` 和 `dir="rtl"`。

清除、密码切换和即时字数统计需要注册 `ArcoLive.Hooks`，Hook 会在 LiveView 更新后同步状态并在销毁时清理监听器。

## Slider

Slider 使用原生 `<input type="range">`，保留键盘、触摸和表单行为：

```heex
<.ar_slider
  id="volume"
  name="volume"
  label="音量"
  value={@volume}
  min={0}
  max={100}
  step={5}
  show_ticks
  suffix="%"
  phx-input="volume-changed"
/>
```

`vertical` 使用纵向布局，`reverse` 反转坐标轴。`marks` 可显示文本标签，`show_ticks` 显示步长或标记刻度，`only_mark_value` 通过原生 datalist 限制只能选择标记值：

```heex
<.ar_slider
  id="temperature"
  value={50}
  only_mark_value
  marks={%{0 => "关闭", 50 => "一半", 100 => "全部"}}
/>
```

`tooltip_visible` 始终显示 tooltip，默认在 hover/focus 时显示；`suffix` 同时用于 tooltip 和 `aria-valuetext`。`ArcoLiveSlider` Hook 会实时同步轨道填充、tooltip 和可访问值文本，并支持禁用状态和 RTL。

## Switch

Switch 使用原生 `<input type="checkbox" switch>` 和 `role="switch"`，保留表单提交与键盘行为：

```heex
<.ar_switch
  field={@form[:notifications]}
  label="接收通知"
  checked_text="开启"
  unchecked_text="关闭"
/>

<.ar_switch
  name="dark_mode"
  label="暗色模式"
  checked={@dark_mode}
  phx-change="toggle-theme"
  variant="line"
/>
```

`size` 支持 `small/default`，`variant` 支持 `circle/round/line`。可通过 `checked_text`、`unchecked_text`、`<:checked_icon>`、`<:unchecked_icon>` 定制内容，另支持 `disabled`、`loading`、`required`、`description` 和 RTL。`loading` 会显示滑块动画并阻止切换。

不支持 HTML `switch` 属性的浏览器会按需加载 `input-switch-polyfill`，不会为支持的浏览器额外下载 polyfill。

## Radio

Radio 使用原生单选框，支持普通圆点和按钮式两种视觉形式：

```heex
<.ar_radio name="visibility" value="public" label="公开" checked />

<.ar_radio_group
  id="visibility"
  name="visibility"
  label="可见范围"
  options={[
    %{label: "公开", value: "public"},
    %{label: "私有", value: "private"},
    %{label: "团队", value: "team", disabled: true}
  ]}
  value={@visibility}
  change_event="visibility-changed"
/>
```

`direction` 支持 `horizontal/vertical`，`variant` 支持 `radio/button`，按钮式可使用 `mini/small/default/large` 尺寸。选项支持描述和单独禁用；整组支持 FormField、错误消息、必填、禁用和 RTL。所有选择都保留原生 radio 的键盘行为，无需额外 Hook。

## DatePicker

DatePicker 提供日期、周、月、季度和年份选择，支持弹层与键盘导航，表单值统一为 `YYYY-MM-DD`：

```heex
<.ar_date_picker
  id="birthday"
  name="birthday"
  label="Birthday"
  value={@birthday}
  allow_clear
  on_change="birthday-changed"
/>
```

也可绑定 `field={@form[:birthday]}`。`mode` 支持 `date/week/month/quarter/year`：week 提交周起始日并显示 ISO 周数，month/quarter/year 提交对应周期的第一天。支持 `Date`、DateTime、NaiveDateTime 和 ISO 日期字符串，以及 `min`、`max`、`start_of_week`、`locale`、`default_open`、`disabled`、`required`、尺寸、状态和 RTL。`on_change` 参数为 `%{value: "2024-06-15"}`，清除时为 `%{value: nil}`。需要注册 `ArcoLive.Hooks` 中的 `ArcoLiveDatePicker`。

## Form

`<.ar_form>` 复用 Phoenix 原生表单，支持 `for`、`:let`、`action`、`method`、`multipart`、`phx-change` 和 `phx-submit`。`<.ar_form_item>` 提供标签、必填标记、提示和错误展示：

```heex
<.ar_form :let={form} for={@changeset} phx-change="validate" phx-submit="save">
  <.ar_form_item field={form[:name]} label="Name" required>
    <.ar_input field={form[:name]} required show_error_message={false} />
  </.ar_form_item>

  <.ar_form_item>
    <.ar_button type="submit" label="Save" />
  </.ar_form_item>
</.ar_form>
```

`layout` 支持 `vertical/horizontal/inline`，横向布局可通过 `label_width` 和 `label_align` 调整标签。FormItem 可从 `field` 读取错误；如果控件自身已经显示错误，传 `show_error_message={false}` 避免重复。支持 RTL 和移动端自适应，无需额外 Hook。

## Select

Select 支持单选和多选，使用 `ArcoLiveSelect` Hook 提供键盘导航、容器内弹出定位和选项状态，使用隐藏原生 `<select>` 同步表单值：

```heex
<.ar_select
  id="country"
  name="country"
  label="国家"
  options={[
    %{label: "中国", value: "cn"},
    %{label: "加拿大", value: "ca"},
    %{label: "英国", value: "uk", disabled: true}
  ]}
  value={@country}
  on_value_change="country-changed"
/>
```

也可绑定 `field={@form[:country]}`，或使用 `<:item value="cn" label="中国" />` 定义选项。`size` 支持 `mini/small/default/large`，`status` 支持 `warning/error`。另支持 `allow_clear`、`disabled`、`loading`、`required`、`default_open`、`empty_text`、`<:prefix>` 和 RTL。

多选使用 `mode="multiple"` 和值数组；选中项显示为标签，点击选项可切换选中状态，列表保持展开，清除按钮清空全部值。多选表单名会自动追加 `[]`：

```heex
<.ar_select
  id="countries"
  name="countries"
  label="国家"
  mode="multiple"
  options={[%{label: "中国", value: "cn"}, %{label: "加拿大", value: "ca"}]}
  value={@countries}
  allow_clear
/>
```

`on_value_change` 回调参数包含选中值数组；单选的 `valueAsString` 是标签字符串，多选时是标签数组。清除、选项切换和表单同步需要注册 `ArcoLive.Hooks`，选项或 disabled 配置变化时 Hook 会保留尚未被服务端确认的客户端选择。

## Checkbox

Checkbox 使用原生 `input[type="checkbox"]`，保留键盘操作和表单提交行为：

```heex
<.ar_checkbox
  field={@form[:terms]}
  label="同意服务条款"
  description="注册前请阅读条款"
  required
/>

<.ar_checkbox
  name="notifications"
  label="接收通知"
  checked={@notifications}
  phx-change="toggle-notifications"
/>
```

非多选且有 `name` 时，会额外提交未选中的 `false` 值；`multiple` 使用数组名称并省略该隐藏值。`indeterminate` 展示半选状态，`status="error"` 或 `error`/`errors` 提供错误样式和消息。另支持 `disabled`、`description`、`required`、自定义 `<:icon>`、富文本默认插槽及 `dir="rtl"`。

半选属性只存在于 DOM，需要注册 `ArcoLive.Hooks`。`ArcoLiveCheckbox` 会在原生交互后清除 mixed 状态，并跟随 LiveView 的显式更新。

Checkbox Group 支持字符串选项或包含 `label/value/disabled/description` 的选项映射：

```heex
<.ar_checkbox_group
  id="permissions"
  name="permissions"
  label="权限"
  options={[
    %{label: "读取", value: "read"},
    %{label: "编辑", value: "write"},
    %{label: "删除", value: "delete", disabled: true}
  ]}
  value={@selected_permissions}
  direction="vertical"
  change_event="permissions-changed"
/>
```

`direction` 支持 `horizontal/vertical`，`disabled` 可禁用整组。每个选项共享数组名称，`value` 是受控选中值列表。

## Table

Table 使用 `rows` 和重复 `col` 插槽渲染语义化表格，也支持 LiveView stream：

```heex
<.ar_table id="users" rows={@users} caption="成员列表">
  <:col :let={user} label="姓名">{user.name}</:col>
  <:col :let={user} label="邮箱">{user.email}</:col>
  <:col :let={user} label="薪资" align="right">{user.salary}</:col>
</.ar_table>
```

`size` 支持 `default/middle/small/mini`。通过 `border={false}`、`border_cell`、`stripe`、`hover={false}`、`show_header={false}` 和 `table_layout_fixed` 控制外观；列支持 `width`、`align`、`ellipsis`、`fixed="left | right"` 及自定义样式。

排序和选择状态由 LiveView 管理。排序按钮发送列 `key` 和下一个 `direction`，选择控件发送行 `key` 和目标 `selected`：

```heex
<.ar_table
  id="sortable-users"
  rows={@users}
  selection="checkbox"
  selected_rows={@selected_keys}
  select_event="select-user"
>
  <:col
    :let={user}
    label="姓名"
    key="name"
    sort="sort-users"
    sort_order={@sort_key == "name" && @sort_order}
  >
    {user.name}
  </:col>
</.ar_table>
```

`sort_order` 使用 `ascend/descend`，当前排序列表头会输出对应的 `aria-sort`。`selection` 支持 `checkbox/radio`，可用 `row_selectable` 禁用指定行。

使用 `expanded_content` 插槽添加展开行。默认在客户端即时切换；传入 `row_toggle` 后可改为服务端受控，并配合 `expanded_rows` 更新状态：

```heex
<.ar_table id="expandable-users" rows={@users} expanded_rows={@expanded_keys}>
  <:col :let={user} label="姓名">{user.name}</:col>
  <:expanded_content :let={user}>{user.bio}</:expanded_content>
</.ar_table>
```

`scroll={[x: 1200, y: 400]}` 开启横向/纵向滚动和粘性表头，固定列需要数值像素宽度。空数据使用 `empty_text` 或 `empty` 插槽；另支持 `loading`、`summary`、`footer`、`row_navigate`、`row_click` 和 `row_class`。

## 接入预构建资源

在应用 CSS 中引入完整样式；只需主题变量时也可单独引入 `tokens.css`：

```css
@import "arco_live/arco_live.css";
```

在 LiveSocket 中注册 Hooks：

```javascript
import ArcoLive from "arco_live";

const liveSocket = new LiveSocket("/live", Socket, {
  hooks: { ...ArcoLive.Hooks },
});
```

Zag.js 等后续交互依赖会打入 `arco_live.js`，使用方无需单独安装。

## 主题

默认使用浅色主题。在根元素或任意容器上设置 `data-ar-theme` 可切换该区域的暗色 Token：

```html
<html data-ar-theme="dark">
```

组件样式只依赖语义和组件 Token。品牌定制应覆盖 `css/tokens.css` 中导出的 `--ar-*` 变量，而不是修改组件颜色。

## 开发

所有新增组件的 CSS 类名、设计 Token、`data-*` 属性、动画名称和 Storybook 沙箱类名统一使用 `ar-` 前缀，不再新增 `al-` 前缀。

要求 Elixir 1.20+ 和 Node.js 20.19+（或 22.12+）。

```bash
mix setup          # 安装 Mix/npm 依赖并构建资源
mix test           # Elixir 渲染测试
npm test           # JavaScript 生命周期测试
mix assets.build   # 生成 priv/static 下的发布资源
mix format         # 格式化 Elixir/HEEx
```

启动 Storybook：

```bash
cd storybook
mix setup
mix phx.server
```

打开 <http://localhost:4000/storybook>。Storybook 是独立 Mix 项目，根组件库不会依赖其开发工具。开发时会自动构建并刷新根目录的组件 HEEx、CSS 和 JavaScript 修改，无需手动执行 `mix assets.build`。

## 目录

```text
lib/arco_live/       HEEx 组件
css/                 原始、语义、组件 Token 与组件样式
js/                  Hook 运行时与客户端组件基类
priv/static/         预构建发布资源
test/                Elixir 和 JavaScript 测试
storybook/           独立 Phoenix Storybook 预览工程
```

## License

MIT
