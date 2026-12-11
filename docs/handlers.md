# Handler 与运行时上下文参考

## 统一签名

```text
(TestRequest, TestEnv, MemoryKv) -> TestResponse
```

- `TestRequest`：模拟请求。
- `TestEnv`：模拟环境；包含变量、区域、worker 名与版本。
- `MemoryKv`：内存 KV；写入会在多个 handler 调用之间保留。

## 内置 handler 行为

### hello_handler

读取查询参数 `name`，返回 `Hello, <name>!`；缺省为 `world`。
响应头包含 `content-type: text/plain`。

### echo_handler

返回请求体原文。适合验证请求体构造与编码。

### kv_write_handler

读取 `?key=`，把请求体写入 KV，返回 201；缺少 key 返回 400。

### kv_read_handler

读取 `?key=`，从 KV 取值返回 200；键不存在返回 404；缺少 key 返回 400。

### env_handler

返回 `TestEnv::summary()`，包含 worker 名、区域、版本与变量数量。

### health_handler

返回纯文本 `ok`，状态码 200。

### not_found_handler / method_not_allowed_handler / error_handler

分别返回 404、405、500，用于测试错误路径。

## 环境预设

- `TestEnv::new()`：默认本地环境。
- `local_env()`：区域 `local`，`ENVIRONMENT=development`，`LOG_LEVEL=debug`。
- `staging_env()`：区域 `ap-east-1`，`ENVIRONMENT=staging`，`LOG_LEVEL=info`。

`is_production()` 依据 `ENVIRONMENT=production` 判断。
`is_local()` 要求区域为 `local` 且非生产环境。

## KV 语义

- `set` 使用默认 TTL（3600）。
- `set_with_ttl` 指定 TTL。
- `expire_before(now)` 删除过期时间小于等于 `now` 的条目。
- `delete` 返回是否删除成功。
- `keys` 返回当前所有键。

## 自定义 handler 示例

```moonbit
pub fn custom_handler(req : TestRequest, env : TestEnv, kv : MemoryKv) -> TestResponse {
  let token = env.get_or("TOKEN", "")
  if token.length() == 0 {
    TestResponse::new(401, "unauthorized")
  } else {
    TestResponse::ok("authorized")
  }
}
```

自定义 handler 可直接传给 `WorkerCase::new` 或 `invoke_handler`。
