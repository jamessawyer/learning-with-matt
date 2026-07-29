# L9 学习记录 - 插件源码剖析：unplugin-icons

**完成日期**: 2026-07-28
**课程文件**: lessons/0009-unplugin-icons.html

## 核心知识点

### 虚拟模块模式
- resolveId + load 组合：为不存在的模块 ID 返回生成的内容
- 模块 ID 格式：`~icons/{collection}/{name}`
- 支持查询参数覆盖样式：`~icons/mdi/home?width=2em&color=red`
- 三个 Hook 各司其职：resolveId（拦截）→ loadInclude（过滤）→ load（生成）

### 图标加载管道
- @iconify/utils 的 loadNodeIcon 函数
- 200+ 个开源图标集（Material Design、Carbon、Remix Icon 等）
- 内部缓存机制：同一图标不重复加载
- 自定义图标集：FileSystemIconLoader 从本地目录读取 SVG

### 编译器系统（11 种）
- Vue 3: render 函数组件（defineComponent + h）
- JSX: React/Preact 箭头函数组件
- Solid: Solid JSX 组件
- Svelte: .svelte 组件（支持 Svelte 5 runes）
- Astro, Qwik, Marko, Ember, Web Components, Raw, None
- 核心设计：数据（SVG）和表示（框架组件代码）分离

### 三级自定义体系
- 第一级：全局配置（scale, defaultStyle, defaultClass）
- 第二级：iconCustomizer 回调（按集合/图标自定义）
- 第三级：URL 查询参数（按导入自定义，优先级最高）
- 优先级：查询参数 > iconCustomizer > 全局配置

### 与 Vite 模块图集成
- 虚拟模块进入 Module Graph，支持 HMR
- configureServer + chokidar 监听自定义图标集变化
- invalidateModule 强制重新加载虚拟模块
- Iconify 在线集合不受 HMR 影响（需重新安装包）

### 插件联动
- IconsResolver 让 auto-import 识别图标组件名
- 两个插件通过 Resolver 接口协作，不互相依赖
- 配合 AutoImport 实现"写组件名就能用图标"

## Mermaid 图（3 张）
1. 虚拟模块 Hook 链时序图（sequenceDiagram：resolveId → loadInclude → load）
2. 三级自定义体系图（flowchart TD + 3 个 subgraph）
3. 完整数据流图（flowchart TD + 4 个 subgraph：resolve + load + compile + vite）

## 互动测验（4 题）
1. 虚拟模块的 Hook 组合
2. 多编译器设计的核心优势
3. IconsResolver 在 auto-import 中的作用
4. 三级自定义体系的优先级

## 插件专题总结
三课插件专题的演进：
- L7 vite-aliases：1 个 Hook（config），最轻量的配置注入
- L8 auto-import：1 个核心 Hook（transform）+ DTS 生成，引擎与适配器分离
- L9 unplugin-icons：3 个 Hook（resolveId + loadInclude + load）+ configureServer，虚拟模块 + 编译器抽象
- 每个插件都选择了"恰好够用"的 Hook 组合
