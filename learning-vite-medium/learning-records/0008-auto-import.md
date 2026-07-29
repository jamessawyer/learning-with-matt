# L8 学习记录 - 插件源码剖析：unplugin-auto-import

**完成日期**: 2026-07-28
**课程文件**: lessons/0008-auto-import.html

## 核心知识点

### 三层架构
- 引擎层（unimport）：标识符扫描 + import 注入 + 模块缓存
- 插件层（auto-import）：配置解析 + preset + resolver + DTS 生成
- 适配层（unplugin）：Vite/webpack/Rollup/esbuild 适配器

### Unplugin 跨构建工具适配
- 定义通用插件接口，各构建工具各自翻译 Hook
- Vite: transform（Rollup 兼容）→ webpack: 自定义 Loader
- 思路类似 JDBC：标准接口 + 各数据库驱动

### 标识符检测策略
- 正则扫描 + 上下文过滤（非完整 AST 解析）
- 两层优化：大正则粗筛（一次 test 判断是否有已知 API）→ 逐个精筛
- 排除已手动 import 的标识符
- 80/20 原则：正则匹配覆盖大多数场景

### Preset 系统
- 声明式静态映射：API 名称 → 包名
- Vue preset 约 50+ 个 Composition API
- `name` 和 `as` 分离支持重命名导入

### Resolver 系统
- 命令式动态查询函数
- 执行顺序：先查 Preset（O(1) Map 查找）→ 再查 Resolver（按需调用）
- 示例：ElementPlusResolver 按前缀 `El` 匹配

### DTS 生成
- `declare global` + `typeof import()` 语法
- 只影响编译时检查，不影响运行时
- 内容变化检测：只在有差异时写入文件，避免触发连锁反应

### 性能优化
- 快速跳过空/极小文件
- 模块缓存：同一模块不重复扫描（HMR 时返回缓存）
- 大正则合并：所有 API 名称合并为一个正则，一次 test 完成粗筛

## Mermaid 图（3 张）
1. 三层架构图（flowchart TB + 3 个 subgraph：插件层 + 引擎层 + 适配层）
2. transform Hook 管道时序图（sequenceDiagram）
3. 完整数据流图（flowchart TD + 3 个 subgraph：初始化 + transform + 文件变更）

## 互动测验（4 题）
1. Unplugin 的主要目的
2. 标识符检测的主要策略
3. .auto-imports.d.ts 的作用
4. Preset 和 Resolver 的区别
