// Worker handler 调用与内置示例 handler。
// handler 的签名统一为 (TestRequest, TestEnv, MemoryKv) -> TestResponse。

/// 调用 handler 并测量执行结果。
pub fn invoke_handler(
  handler : (TestRequest, TestEnv, MemoryKv) -> TestResponse,
  req : TestRequest,
  env : TestEnv,
  kv : MemoryKv,
) -> TestResponse {
  let response = handler(req, env, kv)
  response.with_duration(1)
}

/// Hello World handler。
pub fn hello_handler(req : TestRequest, _env : TestEnv, _kv : MemoryKv) -> TestResponse {
  let name = query_value(req.path, "name")
  let target = if name.length() == 0 { "world" } else { name }
  TestResponse::ok("Hello, " + target + "!").header("content-type", "text/plain")
}

/// Echo handler：回显请求体。
pub fn echo_handler(req : TestRequest, _env : TestEnv, _kv : MemoryKv) -> TestResponse {
  TestResponse::ok(req.body).header("content-type", "text/plain")
}

/// KV 读取 handler。
pub fn kv_read_handler(req : TestRequest, _env : TestEnv, kv : MemoryKv) -> TestResponse {
  let key = query_value(req.path, "key")
  if key.length() == 0 {
    TestResponse::new(400, "missing key")
  } else {
    match kv.get(key) {
      Some(value) => TestResponse::ok(value)
      None => TestResponse::not_found()
    }
  }
}

/// KV 写入 handler。
pub fn kv_write_handler(req : TestRequest, _env : TestEnv, kv : MemoryKv) -> TestResponse {
  let key = query_value(req.path, "key")
  if key.length() == 0 {
    TestResponse::new(400, "missing key")
  } else {
    kv.set(key, req.body)
    TestResponse::new(201, "created")
  }
}

/// 环境信息 handler。
pub fn env_handler(_req : TestRequest, env : TestEnv, _kv : MemoryKv) -> TestResponse {
  let body = env.summary()
  TestResponse::ok(body).header("content-type", "text/plain")
}

/// 健康检查 handler。
pub fn health_handler(_req : TestRequest, _env : TestEnv, _kv : MemoryKv) -> TestResponse {
  TestResponse::ok("ok").header("content-type", "text/plain")
}

/// 404 handler。
pub fn not_found_handler(_req : TestRequest, _env : TestEnv, _kv : MemoryKv) -> TestResponse {
  TestResponse::not_found().header("content-type", "text/plain")
}

/// 方法不允许 handler。
pub fn method_not_allowed_handler(_req : TestRequest, _env : TestEnv, _kv : MemoryKv) -> TestResponse {
  TestResponse::new(405, "method not allowed")
}

/// 服务端错误 handler。
pub fn error_handler(_req : TestRequest, _env : TestEnv, _kv : MemoryKv) -> TestResponse {
  TestResponse::server_error("internal error")
}
