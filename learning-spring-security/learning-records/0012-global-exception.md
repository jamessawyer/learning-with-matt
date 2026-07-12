# 全局安全异常处理：两个战场的统一响应

通过第 11 课，用户理解了安全异常发生在两个不同的层面。FilterChain 层（JWT 无效、URL 鉴权失败）的异常由 ExceptionTranslationFilter 捕获，通过 AuthenticationEntryPoint（401）和 AccessDeniedHandler（403）处理；Controller 层（@PreAuthorize 失败、业务异常）的异常由 @RestControllerAdvice 捕获。关键认知：两套处理器各司其职，但返回统一格式的 JSON（ErrorResponse：code/error/message/path/timestamp），前端只需一套错误处理逻辑。JWT 异常通过「不设置 SecurityContext」间接让 FilterChain 返回 401，而非直接返回错误响应。把 SecurityConfig 中的 lambda 提取为独立 Bean 类，提升了可测试性和可扩展性。用户从「零散处理异常」过渡到「建立统一的异常处理体系」。
