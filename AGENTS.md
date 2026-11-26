# ArcoLive

ArcoLive 是 Phoenix LiveView 的 Arco Design 风格组件库。组件位于 `lib/arco_live/`，样式位于 `css/`，Hooks 位于 `js/`，预构建产物位于 `priv/static/`，Storybook 位于独立的 `storybook/` Mix 项目。

## 参考规范

- 组件结构、HEEx API、LiveView 生命周期、Hooks、测试和 Storybook 工程实现优先参考 `tmp/noora/`。
- 颜色、尺寸、形状、状态、交互反馈和其他视觉效果参考 `tmp/arco-design/`。
- 不直接修改 `tmp/` 中的参考源码，不把 Arco React/Vue 实现及其框架生命周期移植到 LiveView。
- 参考实现与 Phoenix 原生能力冲突时，使用 LiveView 属性和事件、语义化 HTML 与原生 CSS，不机械照搬 React API。

## 组件约定

- CSS 类名、设计 Token、`data-*` 属性、动画名称和 Storybook 沙箱类名统一使用 `ar-` 前缀，不新增 `al-` 前缀。
- 公开 HEEx 组件统一使用 `ar_` 前缀，由 `lib/arco_live.ex` 中的包装函数导出，例如 `<.ar_button>`；实现模块中的原函数保留以支持远程调用。
- 公开组件通过 `lib/arco_live.ex` 的 `use ArcoLive` 导出，同时支持远程调用。
- 优先复用组件库内已有的基础组件及其 Hook 和事件桥接，不为复合组件重复实现同类交互；确需新增能力时先检查现有组件是否可扩展。
- 每个公开 `attr` 和 `slot` 必须提供准确的 `doc:`；`values:`、`default:` 和文档是组件 API 的单一数据源。
- 有可枚举视觉属性的组件应提供公共枚举函数，Storybook 使用这些函数生成示例，不重复维护列表。
- 视觉类型使用 `variant`，语义状态使用 `status`，尺寸使用 `size`；原生 `type` 保留 HTML 表单语义。
- 普通文本优先支持可选 `label`，复杂内容使用 slot；纯图标交互元素必须提供可访问名称。
- 业务状态由 LiveView assigns 管理，DOM 焦点、坐标和必要的激活拦截由 Hook 管理。Hook 必须处理更新同步及销毁清理，不滥用 `phx-update="ignore"`；确需保留客户端 DOM 状态时，根元素必须使用稳定 ID。
- 组件开发暂不考虑 RTL 适配，已有 RTL 实现保持不变；不主动新增 RTL 专项功能，也不调整既有 RTL 行为。
- 组件 Token 引用全局语义 Token；不要在 `:root` 上引用只存在于组件局部的自定义属性。

## 验证

- 组件需要 `Phoenix.LiveViewTest` 渲染测试；Hook 需要生命周期和交互测试。
- Storybook 覆盖公开枚举、disabled/loading/error 等状态、明暗主题及真实 LiveView 事件组合。
- 修改组件后运行 `mix format`、`mix test`、`npm test` 和 `mix assets.build`。
- 修改 Storybook 后运行其格式化、编译和资源构建，并验证实际页面。
