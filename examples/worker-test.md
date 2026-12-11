# Edge Worker 本地测试示例

本目录用纯文本描述一个典型的 worker 测试场景，便于对照库 API 理解。

## 场景一：Hello Worker

请求：

```text
GET /hello?name=MoonBit
```

期望：

```text
status: 200
body: Hello, MoonBit!
header content-type: text/plain
```

对应组件：

- `TestRequest::get("/hello?name=MoonBit")`
- `hello_handler`
- `assert_status`、`assert_body`、`assert_header`

## 场景二：环境变量

环境：

```text
ENVIRONMENT=production
TOKEN=secret
```

请求：

```text
GET /env
```

期望：响应体包含 worker 名、区域与变量数量。

## 场景三：内存 KV

步骤一：

```text
POST /set?key=token
body: abc
```

期望状态码 201，KV 中出现 `token`。

步骤二：

```text
GET /get?key=token
```

期望响应体为 `abc`。

步骤之间共享同一个 `MemoryKv` 实例，由 `kv_scenario()` 演示。

## 场景四：健康检查与错误路径

- `GET /health` → 200 `ok`
- `error_handler` → 500
- `not_found_handler` → 404
- `method_not_allowed_handler` → 405

## 运行方式

库使用者可以在 MoonBit 测试文件中构造 `WorkerCase` 数组，调用 `run_cases`
后用 `render_suite_report` 输出报告。CLI 解析层提供 `run`、`list-handlers`
与 `help` 三种命令形态，便于后续接入真实入口。
