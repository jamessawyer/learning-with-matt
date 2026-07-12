# 第 13 课 · SecurityContext 进阶：线程传递

## 学了什么

深入理解 SecurityContext 的线程模型。SecurityContextHolder 支持三种策略：MODE_THREADLOCAL（默认，每线程独立）、MODE_INHERITABLETHREADLOCAL（子线程可继承，但线程池中失效）、MODE_GLOBAL（全应用共享，Web 禁用）。系统梳理了六种异步场景下 SecurityContext 的行为：@Async、CompletableFuture、自定义线程池、@Scheduled 均丢失，同步 Event 和 @Transactional 保持。三种解决方案：主线程捕获参数传递（推荐）、DelegatingSecurityContext 包装器（自动传递）、SecurityContext 作为方法参数（精细控制）。

## 核心收获

### SecurityContextHolder 三种策略

- MODE_THREADLOCAL：默认，每个线程独立持有 SecurityContext，Tomcat 每请求一线程模型下天然隔离
- MODE_INHERITABLETHREADLOCAL：子线程创建时复制父线程上下文，但线程池中线程预先创建，不会重新继承
- MODE_GLOBAL：全应用共享一个上下文，同一时刻只有一个用户，Web 应用绝对不能用

### 异步场景规律

只要不切换线程，SecurityContext 就在；一旦切到新线程，就断了。@Transactional 不切换线程（只是 AOP 代理），SecurityContext 正常可用。@Scheduled 定时任务没有「当前用户」概念，不应依赖 SecurityContext。

### 三种解决方案

方案一（主线程捕获，参数传递）：最安全最显式，异步任务只需要用户名/userId 时首选。在切换到异步线程前通过 SecurityUtils 取出数据，通过闭包参数传进去。

方案二（DelegatingSecurityContext 包装器）：@Async 用 DelegatingSecurityContextAsyncTaskExecutor 包装线程池；CompletableFuture 用 DelegatingSecurityContextExecutor 包装 Executor。原理是提交任务时捕获 SecurityContext，子线程执行前恢复，执行完毕清除。

方案三（SecurityContext 作为参数）：最显式但最啰嗦，适合需要精细控制生命周期的场景。

### @Scheduled 定时任务

定时任务没有「当前用户」，SecurityUtils.getCurrentUsername() 返回 null。如果必须以特定用户身份执行，手动创建系统级 Authentication（UsernamePasswordAuthenticationToken），用完后在 finally 中 clearContext()。

### 虚拟线程

Java 21+ 虚拟线程改变线程模型但不改变 SecurityContext 规则。每个虚拟线程仍有自己的 ThreadLocal，跨线程传递仍需手动处理。

## 关键概念

- SecurityContextHolder 三种策略
- ThreadLocal 线程隔离
- DelegatingSecurityContextAsyncTaskExecutor
- DelegatingSecurityContextExecutor
- @Scheduled 系统级 Authentication
- 虚拟线程与 SecurityContext

## 动手挑战

- 创建 @Async 方法验证 SecurityContext 丢失
- 用方案一和方案二分别修复
- 创建 @Scheduled 定时任务验证 SecurityContext 为空
- 在定时任务中手动创建系统级 Authentication

## 疑问

无。
