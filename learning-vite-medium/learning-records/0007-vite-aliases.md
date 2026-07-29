# L7 学习记录 - 插件源码剖析：vite-aliases

**完成日期**: 2026-07-28
**课程文件**: lessons/0007-vite-aliases.html

## 核心知识点

### 插件定位
- 自动扫描项目目录结构，生成路径别名
- 同时写入 Vite 的 resolve.alias 和 tsconfig.json 的 paths，消除"双写问题"
- 核心代码不到 500 行，依赖 5 个包：chokidar、fast-glob、comment-json、consola、local-pkg

### 单 Hook 注入模式
- 只使用 `config` Hook（配置合并前触发），不用 configResolved
- `enforce: 'pre'` 确保在其他插件前注入
- 合并策略：`[...existing, ...generated]`，不覆盖用户手动配置的别名

### Generator 类核心设计
- 三个并行数据结构：aliases[]（给 Vite）、paths{}（给 tsconfig）、directories Set（去重）
- 必须同步更新三个结构，否则 Vite 解析和 IDE 提示不一致
- `searched` 布尔值防重入锁，防止多次初始化

### 目录扫描
- 使用 fast-glob（不是 fs.readdirSync）
- `onlyDirectories: true` + `absolute: true`
- 深度控制：`deep` 切换 glob 模式，`depth` 控制递归层级

### 别名生成算法
- 取最后一级目录名 + 前缀 → `~components`
- 重复名称处理：`adjustDuplicates` + camelCase 全路径
- 根目录特殊处理：`createGlobalAlias` 创建裸前缀别名 `~` → `src/`

### 文件监听（chokidar）
- 仅在 `serve` 模式启动，`build` 模式不监听
- `ignoreInitial: true` 避免与 init() 重复
- 架构限制：chokidar 更新内部状态和 tsconfig，但 Vite 的 resolve.alias 需重启

### TypeScript 集成
- `comment-json` 库保留 tsconfig 中的注释和尾逗号
- `interpretFileIndentation()` 检测并保留原始缩进风格
- 自动检测 TypeScript（local-pkg），决定写 tsconfig 还是 jsconfig

## Mermaid 图（3 张）
1. 三个并行数据结构关系图（flowchart LR + 3 个 subgraph）
2. 别名生成算法流程图（flowchart TD）
3. 完整数据流图（flowchart TD + 2 个 subgraph：启动阶段 + 运行阶段）

## 互动测验（4 题）
1. config vs configResolved Hook 的选择原因
2. 三个数据结构不同步更新的后果
3. comment-json 替代 JSON.parse 的原因
4. chokidar 检测新目录后的实际行为
