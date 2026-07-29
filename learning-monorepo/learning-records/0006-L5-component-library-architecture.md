# L5 - 组件库架构设计

完成了 L5 核心课程，涵盖三层架构、样式方案选型、headless 组件模式、Design Tokens 和文档站搭建。

## 学到的核心概念

### 三层架构
- tokens 层：设计变量（颜色、间距、字号），纯数据，不含逻辑
- core 层：无样式行为层（headless），处理键盘导航、焦点管理、ARIA、状态机
- components 层：tokens + core 的组合，输出带样式的可用组件
- 分层原因：每层变更频率不同，职责清晰，避免耦合

### 样式方案选型
- 零运行时 CSS-in-JS（vanilla-extract / Panda CSS）：构建时生成 CSS，运行时零开销，类型安全 → 生产级组件库首选
- CSS Modules：简单直接，学习成本低 → 内部组件库
- Tailwind：消费方友好但会锁定工具链 → 消费方也用 Tailwind 时
- 纯 CSS + CSS 变量：零依赖 → 框架无关的轻量库
- Tailwind 陷阱：把工具链选择强加给消费方

### Headless 组件模式
- 代表项目：Radix UI（React）、Headless UI（React/Vue）、Ark UI（多框架）、React Aria（Adobe）
- 价值：行为和外观彻底分离，消费方完全控制样式
- 如果同时需要 headless 和 styled 版本，必须分包发布
- 不要在一个包里用 if 判断是否应用样式 → Tree-shaking 失效

### Design Tokens 深入
- 三层 tokens：Global（原始色板）→ Alias（语义化）→ Component（组件级）
- 主题切换：CSS 变量作为中间层，切换主题 = 切换 CSS 变量值
- 组件中必须用 CSS 变量引用（`var(--color-primary, #1677ff)`），不能硬编码
- 硬编码颜色 = 主题定制不可能 → Ant Design 5.0 重构的最大教训

### 文档站搭建
- Storybook：面向开发者，组件交互预览，开发阶段使用
- VitePress：面向消费方，API 文档 + 使用指南
- 不要试图用一套工具覆盖所有场景
- 可以在 VitePress 中嵌入 Storybook iframe

## 完成的验证步骤
- [ ] 设计三层组件库架构图（tokens → core → components）
- [ ] 实现 Button 组件（loading、disabled 状态 + styled 版本）
- [ ] 所有颜色、间距通过 tokens 引用
- [ ] 搭建 Storybook 开发环境，预览 Button 所有状态
- [ ] CSS 变量引用，不硬编码颜色

## 与前端经验的关联
- 三层架构 → 像 MVC 的分层，每层解决独立问题
- headless 组件 → 像 React Native 的 View + style，逻辑和样式天然分离
- Design Tokens → 像 Figma 的 Design Variables，改一处全局生效
- Storybook → 像组件的"单元测试"，每个状态独立预览

## 疑问与待深入
- vanilla-extract 和 Panda CSS 哪个更适合组件库？性能差异？
- Ark UI 的 Zag.js 状态机是怎么工作的？
- 如何处理组件库的 CSS 变量命名冲突（消费方也有同名变量时）？
- Storybook 和 VitePress 如何嵌入对方的预览？
