# L3: 生产构建与 Rolldown 引擎

完成了 Vite 8 生产构建的完整学习。掌握了 Rolldown 三阶段架构（模块扫描 → 符号链接 → 代码生成）、Tree-shaking 的副作用检测机制（模块级/导出级/语句级）、Bitset 分包算法的 O(1) 复杂度优势、Lightning CSS 替代 PostCSS 管线的架构变化、以及内容哈希实现的长期缓存策略。关键认知：Tree-shaking 依赖纯 ESM + 无副作用 + sideEffects 声明三者配合；Rolldown 统一了开发和生产引擎，消除了 Vite 6/7 双引擎的行为差异。
