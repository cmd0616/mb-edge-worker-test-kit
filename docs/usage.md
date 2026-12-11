# mb-edge-worker-test-kit 使用指南

## 定位

`mb-edge-worker-test-kit` 为 MoonBit 边缘计算项目提供本地测试能力：
构造请求、模拟运行环境与 KV 存储、调用 handler，并对响应发起声明式断言。
它对应 Cloudflare `wrangler dev` / `miniflare`、Vercel `vercel dev` 这类本地测试体验，
但聚焦于"纯函数式 handler + 断言"的可测试底座。

## 核心抽象

| 抽象 | 职责 |
| --- | --- |
| `TestRequest` | 模拟 HTTP 请求，包含方法、路径、请求体、头信息与客户端 IP |
| `TestResponse` | 模拟响应，包含状态码、响应体、头信息与耗时 |
| `TestEnv` | 模拟边缘运行时环境，包含环境变量与上下文信息 |
| `MemoryKv` | 内存 KV 存储，支持读写删除与过期清理 |
| `WorkerCase` | 把请求、handler 与断言组合成可运行用例 |
| `Scenario` | 多步骤场景，步骤之间共享 KV 状态 |

## Handler 签名

所有 handler 统一为：

```text
(TestRequest, TestEnv, MemoryKv) -> TestResponse
```

这让 handler 保持纯函数风格：输入是请求与运行时上下文，输出是响应。
KV 的写入通过引用修改共享存储，从而支持多步骤场景。

## 快速开始

```moonbit
let request = TestRequest::get("/hello?name=MoonBit")
let worker = WorkerCase::new("hello case", request, hello_handler)
worker.run(TestEnv::new(), MemoryKv::new())
let report = render_suite_report([worker])
```

## 内置 Handler

- `hello_handler`：根据 `?name=` 返回问候语。
- `echo_handler`：回显请求体。
- `kv_read_handler` / `kv_write_handler`：演示 KV 读写。
- `env_handler`：返回环境摘要。
- `health_handler`：健康检查。
- `not_found_handler`、`method_not_allowed_handler`、`error_handler`：错误场景。

## 断言

断言模块提供：

- `assert_status` / `assert_ok`
- `assert_body` / `assert_body_contains` / `assert_empty_body`
- `assert_header` / `assert_header_value`
- `assert_duration`

用例默认期望状态码为 200。可通过 `with_expected_status(201)` 调整。

## 场景

场景把多个用例按顺序组织：

```moonbit
let scenario = kv_scenario()
let kv = MemoryKv::new()
let results = scenario.run(TestEnv::new(), kv)
```

`kv_scenario()` 先写入 token，再读取 token，验证步骤之间 KV 状态传递。

## 路由

路由模块支持：

- 精确路径：`/health`
- 参数占位符：`/users/:id`
- 尾部通配：`/files/*`

`path_params` 可以提取命名参数值。

## 报告格式

- `render_suite_report`：完整文本报告。
- `render_summary_report`：摘要与通过率。
- `render_json_report`：JSON 风格输出。

## 当前边界

MVP 不启动真实 HTTP 服务器，也不加载用户编译后的 worker 模块。
handler 以 MoonBit 函数形式直接传入，适合验证业务逻辑与测试编排模型。
后续可接入真实 wasm worker 加载器与平台 API 适配层。
