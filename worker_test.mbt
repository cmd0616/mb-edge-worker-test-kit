// 请求、响应、环境、KV 与断言模块单元测试。

test "HTTP 方法：构造与文本" {
  assert_eq(@mb-edge-worker-test-kit.HttpMethod::get().to_text(), "GET")
  assert_eq(@mb-edge-worker-test-kit.HttpMethod::post().to_text(), "POST")
  assert_eq(@mb-edge-worker-test-kit.HttpMethod::put().to_text(), "PUT")
  assert_eq(@mb-edge-worker-test-kit.HttpMethod::patch().to_text(), "PATCH")
  assert_eq(@mb-edge-worker-test-kit.HttpMethod::delete().to_text(), "DELETE")
  assert_eq(@mb-edge-worker-test-kit.HttpMethod::head().to_text(), "HEAD")
  assert_eq(@mb-edge-worker-test-kit.HttpMethod::options().to_text(), "OPTIONS")
}

test "HTTP 方法：请求体支持" {
  assert_eq(@mb-edge-worker-test-kit.HttpMethod::get().allows_body(), false)
  assert_eq(@mb-edge-worker-test-kit.HttpMethod::post().allows_body(), true)
  assert_eq(@mb-edge-worker-test-kit.HttpMethod::put().allows_body(), true)
}

test "HTTP 方法：解析" {
  match @mb-edge-worker-test-kit.parse_method("GET") {
    Some(m) => assert_eq(m == @mb-edge-worker-test-kit.HttpMethod::get(), true)
    None => assert_eq(1, 0)
  }
  match @mb-edge-worker-test-kit.parse_method("INVALID") {
    Some(_) => assert_eq(1, 0)
    None => assert_eq(1, 1)
  }
}

test "请求：GET 构造" {
  let req = @mb-edge-worker-test-kit.TestRequest::get("/hello")
  assert_eq(req.verb == @mb-edge-worker-test-kit.HttpMethod::get(), true)
  assert_eq(req.path, "/hello")
  assert_eq(req.body, "")
  assert_eq(req.client_ip, "127.0.0.1")
  assert_eq(req.describe().contains("GET /hello"), true)
}

test "请求：POST 与请求体" {
  let req = @mb-edge-worker-test-kit.TestRequest::post("/echo").with_body("payload")
  assert_eq(req.verb == @mb-edge-worker-test-kit.HttpMethod::post(), true)
  assert_eq(req.body, "payload")
}

test "请求：通用构造与客户端 IP" {
  let req = @mb-edge-worker-test-kit.TestRequest::new(
    @mb-edge-worker-test-kit.HttpMethod::put(), "/upload",
  ).with_client_ip("203.0.113.1")
  assert_eq(req.client_ip, "203.0.113.1")
  assert_eq(req.describe().contains("203.0.113.1"), true)
}

test "请求：头信息" {
  let req = @mb-edge-worker-test-kit.TestRequest::get("/").header("Authorization", "Bearer token")
  assert_eq(req.has_header("Authorization"), true)
  assert_eq(req.has_header("Missing"), false)
  match req.get_header("Authorization") {
    Some(v) => assert_eq(v, "Bearer token")
    None => assert_eq(1, 0)
  }
}

test "请求：查询参数" {
  assert_eq(@mb-edge-worker-test-kit.query_value("/hello?name=moonbit", "name"), "moonbit")
  assert_eq(@mb-edge-worker-test-kit.query_value("/hello?a=1&b=2", "b"), "2")
  assert_eq(@mb-edge-worker-test-kit.query_value("/hello", "name"), "")
  assert_eq(@mb-edge-worker-test-kit.path_only("/hello?name=moonbit"), "/hello")
  assert_eq(@mb-edge-worker-test-kit.path_only("/hello"), "/hello")
}

test "响应：构造与预设" {
  let ok = @mb-edge-worker-test-kit.TestResponse::ok("hello")
  assert_eq(ok.status, 200)
  assert_eq(ok.body, "hello")
  assert_eq(ok.is_success(), true)
  let missing = @mb-edge-worker-test-kit.TestResponse::not_found()
  assert_eq(missing.status, 404)
  assert_eq(missing.is_client_error(), true)
  let error = @mb-edge-worker-test-kit.TestResponse::server_error("boom")
  assert_eq(error.status, 500)
  assert_eq(error.is_server_error(), true)
}

test "响应：头信息与耗时" {
  let res = @mb-edge-worker-test-kit.TestResponse::ok("data")
    .header("content-type", "text/plain")
    .with_duration(12)
  assert_eq(res.has_header("content-type"), true)
  match res.get_header("content-type") {
    Some(v) => assert_eq(v, "text/plain")
    None => assert_eq(1, 0)
  }
  assert_eq(res.duration_ms, 12)
  assert_eq(res.describe().contains("12ms"), true)
}

test "响应：分类判断" {
  assert_eq(@mb-edge-worker-test-kit.TestResponse::new(204, "").is_success(), true)
  assert_eq(@mb-edge-worker-test-kit.TestResponse::new(302, "").is_redirect(), true)
  assert_eq(@mb-edge-worker-test-kit.TestResponse::new(403, "").is_client_error(), true)
  assert_eq(@mb-edge-worker-test-kit.TestResponse::new(503, "").is_server_error(), true)
  assert_eq(@mb-edge-worker-test-kit.TestResponse::new(200, "").body_contains(""), true)
  assert_eq(@mb-edge-worker-test-kit.TestResponse::new(200, "hello world").body_contains("world"), true)
  assert_eq(@mb-edge-worker-test-kit.empty_response().status, 0)
}

test "环境：默认值与修改" {
  let env = @mb-edge-worker-test-kit.TestEnv::new()
  assert_eq(env.summary().contains("worker=test-worker"), true)
  let custom = env.with_region("us-east-1").with_worker_name("api").with_version("2.0")
  assert_eq(custom.summary().contains("region=us-east-1"), true)
  assert_eq(custom.summary().contains("worker=api"), true)
}

test "环境：变量读写" {
  let env = @mb-edge-worker-test-kit.TestEnv::new().set_var("TOKEN", "secret")
  assert_eq(env.has("TOKEN"), true)
  match env.get("TOKEN") {
    Some(v) => assert_eq(v, "secret")
    None => assert_eq(1, 0)
  }
  assert_eq(env.get_or("MISSING", "fallback"), "fallback")
}

test "环境：预设与环境判断" {
  let dev_env = @mb-edge-worker-test-kit.local_env()
  assert_eq(dev_env.is_local(), true)
  assert_eq(dev_env.is_production(), false)
  assert_eq(dev_env.get("LOG_LEVEL"), Some("debug"))
  let staging = @mb-edge-worker-test-kit.staging_env()
  assert_eq(staging.is_production(), false)
  assert_eq(staging.summary().contains("vars=2"), true)
  let prod = @mb-edge-worker-test-kit.TestEnv::new().set_var("ENVIRONMENT", "production")
  assert_eq(prod.is_production(), true)
  assert_eq(prod.is_local(), false)
}

test "KV：基础读写" {
  let kv = @mb-edge-worker-test-kit.MemoryKv::new()
  assert_eq(kv.is_empty(), true)
  kv.set("a", "1")
  assert_eq(kv.len(), 1)
  assert_eq(kv.has("a"), true)
  assert_eq(kv.get("a"), Some("1"))
  assert_eq(kv.get_or("b", "fallback"), "fallback")
  assert_eq(kv.summary().contains("entries=1"), true)
}

test "KV：覆盖与删除" {
  let kv = @mb-edge-worker-test-kit.MemoryKv::new()
  kv.set("a", "1")
  kv.set("a", "2")
  assert_eq(kv.len(), 1)
  assert_eq(kv.get("a"), Some("2"))
  assert_eq(kv.delete("a"), true)
  assert_eq(kv.delete("a"), false)
  assert_eq(kv.is_empty(), true)
}

test "KV：TTL 与过期清理" {
  let kv = @mb-edge-worker-test-kit.MemoryKv::new().with_ttl(100)
  kv.set("short", "v")
  kv.set_with_ttl("long", "v", 500)
  assert_eq(kv.expire_before(200), 1)
  assert_eq(kv.has("short"), false)
  assert_eq(kv.has("long"), true)
}

test "KV：键列表与清空" {
  let kv = @mb-edge-worker-test-kit.MemoryKv::new()
  kv.set("a", "1")
  kv.set("b", "2")
  let keys = kv.keys()
  assert_eq(keys.length(), 2)
  assert_eq(keys[0], "a")
  kv.clear()
  assert_eq(kv.len(), 0)
}

test "断言：状态码与成功断言" {
  let res = @mb-edge-worker-test-kit.TestResponse::ok("hi")
  let s1 = @mb-edge-worker-test-kit.assert_status(res, 200)
  let s2 = @mb-edge-worker-test-kit.assert_status(res, 404)
  let s3 = @mb-edge-worker-test-kit.assert_ok(res)
  assert_eq(s1.passed, true)
  assert_eq(s2.passed, false)
  assert_eq(s3.passed, true)
  assert_eq(s1.to_text().contains("PASS"), true)
  assert_eq(s2.to_text().contains("FAIL"), true)
}

test "断言：响应体断言" {
  let res = @mb-edge-worker-test-kit.TestResponse::ok("hello world")
  assert_eq(@mb-edge-worker-test-kit.assert_body(res, "hello world").passed, true)
  assert_eq(@mb-edge-worker-test-kit.assert_body(res, "other").passed, false)
  assert_eq(@mb-edge-worker-test-kit.assert_body_contains(res, "world").passed, true)
  assert_eq(@mb-edge-worker-test-kit.assert_body_contains(res, "missing").passed, false)
  assert_eq(@mb-edge-worker-test-kit.assert_empty_body(res).passed, false)
  assert_eq(@mb-edge-worker-test-kit.assert_empty_body(@mb-edge-worker-test-kit.TestResponse::ok("")).passed, true)
}

test "断言：响应头断言" {
  let res = @mb-edge-worker-test-kit.TestResponse::ok("data").header("x-tag", "v1")
  assert_eq(@mb-edge-worker-test-kit.assert_header(res, "x-tag").passed, true)
  assert_eq(@mb-edge-worker-test-kit.assert_header(res, "missing").passed, false)
  assert_eq(@mb-edge-worker-test-kit.assert_header_value(res, "x-tag", "v1").passed, true)
  assert_eq(@mb-edge-worker-test-kit.assert_header_value(res, "x-tag", "v2").passed, false)
  assert_eq(@mb-edge-worker-test-kit.assert_header_value(res, "missing", "v1").passed, false)
}

test "断言：耗时断言与统计" {
  let res = @mb-edge-worker-test-kit.TestResponse::ok("").with_duration(50)
  assert_eq(@mb-edge-worker-test-kit.assert_duration(res, 100).passed, true)
  assert_eq(@mb-edge-worker-test-kit.assert_duration(res, 10).passed, false)
  let results = [
    @mb-edge-worker-test-kit.assert_status(res, 200),
    @mb-edge-worker-test-kit.assert_status(res, 500),
  ]
  assert_eq(@mb-edge-worker-test-kit.count_passed(results), 1)
  assert_eq(@mb-edge-worker-test-kit.count_failed(results), 1)
  assert_eq(@mb-edge-worker-test-kit.all_assertions_passed(results), false)
  assert_eq(@mb-edge-worker-test-kit.render_assertions(results).contains("\n"), true)
}
