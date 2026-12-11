// Handler、路由、用例编排、报告与 CLI 集成测试。

test "Handler：Hello World" {
  let req = @mb-edge-worker-test-kit.TestRequest::get("/hello?name=moonbit")
  let res = @mb-edge-worker-test-kit.hello_handler(req, @mb-edge-worker-test-kit.TestEnv::new(), @mb-edge-worker-test-kit.MemoryKv::new())
  assert_eq(res.status, 200)
  assert_eq(res.body_contains("moonbit"), true)
  assert_eq(res.has_header("content-type"), true)
}

test "Handler：默认问候" {
  let req = @mb-edge-worker-test-kit.TestRequest::get("/hello")
  let res = @mb-edge-worker-test-kit.hello_handler(req, @mb-edge-worker-test-kit.TestEnv::new(), @mb-edge-worker-test-kit.MemoryKv::new())
  assert_eq(res.body_contains("world"), true)
}

test "Handler：Echo" {
  let req = @mb-edge-worker-test-kit.TestRequest::post("/echo").with_body("payload")
  let res = @mb-edge-worker-test-kit.echo_handler(req, @mb-edge-worker-test-kit.TestEnv::new(), @mb-edge-worker-test-kit.MemoryKv::new())
  assert_eq(res.body, "payload")
}

test "Handler：KV 读写链路" {
  let kv = @mb-edge-worker-test-kit.MemoryKv::new()
  let write_req = @mb-edge-worker-test-kit.TestRequest::post("/set?key=token").with_body("abc")
  let write_res = @mb-edge-worker-test-kit.kv_write_handler(write_req, @mb-edge-worker-test-kit.TestEnv::new(), kv)
  assert_eq(write_res.status, 201)
  assert_eq(kv.get("token"), Some("abc"))
  let read_req = @mb-edge-worker-test-kit.TestRequest::get("/get?key=token")
  let read_res = @mb-edge-worker-test-kit.kv_read_handler(read_req, @mb-edge-worker-test-kit.TestEnv::new(), kv)
  assert_eq(read_res.body, "abc")
}

test "Handler：KV 缺失键" {
  let req = @mb-edge-worker-test-kit.TestRequest::get("/get?key=missing")
  let res = @mb-edge-worker-test-kit.kv_read_handler(req, @mb-edge-worker-test-kit.TestEnv::new(), @mb-edge-worker-test-kit.MemoryKv::new())
  assert_eq(res.status, 404)
  let no_key = @mb-edge-worker-test-kit.TestRequest::get("/get")
  let err = @mb-edge-worker-test-kit.kv_read_handler(no_key, @mb-edge-worker-test-kit.TestEnv::new(), @mb-edge-worker-test-kit.MemoryKv::new())
  assert_eq(err.status, 400)
}

test "Handler：其他内置处理器" {
  let req = @mb-edge-worker-test-kit.TestRequest::get("/")
  let env = @mb-edge-worker-test-kit.TestEnv::new()
  let kv = @mb-edge-worker-test-kit.MemoryKv::new()
  assert_eq(@mb-edge-worker-test-kit.env_handler(req, env, kv).status, 200)
  assert_eq(@mb-edge-worker-test-kit.health_handler(req, env, kv).body, "ok")
  assert_eq(@mb-edge-worker-test-kit.not_found_handler(req, env, kv).status, 404)
  assert_eq(@mb-edge-worker-test-kit.method_not_allowed_handler(req, env, kv).status, 405)
  assert_eq(@mb-edge-worker-test-kit.error_handler(req, env, kv).status, 500)
}

test "Handler：调用包装" {
  let req = @mb-edge-worker-test-kit.TestRequest::get("/health")
  let res = @mb-edge-worker-test-kit.invoke_handler(
    @mb-edge-worker-test-kit.health_handler,
    req,
    @mb-edge-worker-test-kit.TestEnv::new(),
    @mb-edge-worker-test-kit.MemoryKv::new(),
  )
  assert_eq(res.duration_ms, 1)
  assert_eq(res.body, "ok")
}

test "路由：路径段拆分" {
  let parts = @mb-edge-worker-test-kit.split_segments("/users/42/profile")
  assert_eq(parts.length(), 3)
  assert_eq(parts[0], "users")
  assert_eq(parts[2], "profile")
  assert_eq(@mb-edge-worker-test-kit.is_placeholder(":id"), true)
  assert_eq(@mb-edge-worker-test-kit.is_placeholder("id"), false)
}

test "路由：精确与参数匹配" {
  let route = @mb-edge-worker-test-kit.Route::new("/users/:id", "user-detail")
  assert_eq(@mb-edge-worker-test-kit.route_matches(route, "/users/42"), true)
  assert_eq(@mb-edge-worker-test-kit.route_matches(route, "/users/42/profile"), false)
  assert_eq(@mb-edge-worker-test-kit.route_matches(route, "/posts/42"), false)
  let wildcard = @mb-edge-worker-test-kit.Route::new("/files/*", "files")
  assert_eq(@mb-edge-worker-test-kit.route_matches(wildcard, "/files/a/b"), true)
}

test "路由：查找与参数提取" {
  let routes = [
    @mb-edge-worker-test-kit.Route::new("/health", "health"),
    @mb-edge-worker-test-kit.Route::new("/users/:id", "user"),
  ]
  match @mb-edge-worker-test-kit.find_route(routes, "/users/7") {
    Some(r) => assert_eq(r.name, "user")
    None => assert_eq(1, 0)
  }
  assert_eq(@mb-edge-worker-test-kit.match_count(routes, "/health"), 1)
  assert_eq(@mb-edge-worker-test-kit.match_count(routes, "/unknown"), 0)
  let params = @mb-edge-worker-test-kit.path_params("/users/:id", "/users/7?x=1")
  assert_eq(params.length(), 1)
  assert_eq(@mb-edge-worker-test-kit.param_value(params, "id"), "7")
  assert_eq(@mb-edge-worker-test-kit.render_routes(routes).contains("user -> /users/:id"), true)
}

test "用例：运行与断言" {
  let req = @mb-edge-worker-test-kit.TestRequest::get("/health")
  let item = @mb-edge-worker-test-kit.WorkerCase::new(
    "health case", req, @mb-edge-worker-test-kit.health_handler,
  )
  assert_eq(item.is_executed(), false)
  item.run(@mb-edge-worker-test-kit.TestEnv::new(), @mb-edge-worker-test-kit.MemoryKv::new())
  assert_eq(item.is_executed(), true)
  assert_eq(item.passed(), true)
  assert_eq(item.describe().contains("PASS health case"), true)
  assert_eq(item.results.length(), 2)
}

test "用例：自定义断言与失败用例" {
  let req = @mb-edge-worker-test-kit.TestRequest::get("/get?key=missing")
  let item = @mb-edge-worker-test-kit.WorkerCase::new(
    "missing key", req, @mb-edge-worker-test-kit.kv_read_handler,
  )
  let response = @mb-edge-worker-test-kit.TestResponse::ok("x")
  let extra = [@mb-edge-worker-test-kit.assert_header(response, "missing")]
  item.run_with(@mb-edge-worker-test-kit.TestEnv::new(), @mb-edge-worker-test-kit.MemoryKv::new(), extra)
  assert_eq(item.passed(), false)
  let fail_item = @mb-edge-worker-test-kit.WorkerCase::new(
    "fail", @mb-edge-worker-test-kit.TestRequest::get("/"), @mb-edge-worker-test-kit.error_handler,
  )
  fail_item.run(@mb-edge-worker-test-kit.TestEnv::new(), @mb-edge-worker-test-kit.MemoryKv::new())
  assert_eq(fail_item.passed(), false)
}

test "用例：批量运行与统计" {
  let a = @mb-edge-worker-test-kit.WorkerCase::new(
    "a", @mb-edge-worker-test-kit.TestRequest::get("/health"), @mb-edge-worker-test-kit.health_handler,
  )
  let b = @mb-edge-worker-test-kit.WorkerCase::new(
    "b", @mb-edge-worker-test-kit.TestRequest::get("/"), @mb-edge-worker-test-kit.error_handler,
  )
  let cases = @mb-edge-worker-test-kit.run_cases([a, b], @mb-edge-worker-test-kit.TestEnv::new(), @mb-edge-worker-test-kit.MemoryKv::new())
  assert_eq(cases.length(), 2)
  assert_eq(@mb-edge-worker-test-kit.count_case_passed(cases), 1)
  assert_eq(@mb-edge-worker-test-kit.count_case_failed(cases), 1)
}

test "报告：文本、摘要与 JSON" {
  let item = @mb-edge-worker-test-kit.WorkerCase::new(
    "ok case", @mb-edge-worker-test-kit.TestRequest::get("/health"), @mb-edge-worker-test-kit.health_handler,
  )
  item.run(@mb-edge-worker-test-kit.TestEnv::new(), @mb-edge-worker-test-kit.MemoryKv::new())
  let cases = [item]
  assert_eq(@mb-edge-worker-test-kit.suite_summary(cases).contains("Passed: 1"), true)
  assert_eq(@mb-edge-worker-test-kit.render_suite_report(cases).contains("Edge Worker Test Report"), true)
  assert_eq(@mb-edge-worker-test-kit.render_summary_report(cases).contains("PassRate: 1000/1000"), true)
  let json = @mb-edge-worker-test-kit.render_json_report(cases)
  assert_eq(json.contains("\"status\":\"pass\""), true)
  assert_eq(@mb-edge-worker-test-kit.render_suite(cases, @mb-edge-worker-test-kit.ReportFormat::json()).contains("\"cases\":1"), true)
  assert_eq(@mb-edge-worker-test-kit.suite_passed(cases), true)
  assert_eq(@mb-edge-worker-test-kit.failed_cases(cases).length(), 0)
  assert_eq(@mb-edge-worker-test-kit.empty_suite_report(), "No test cases.")
}

test "CLI：命令文本与解析" {
  assert_eq(@mb-edge-worker-test-kit.CliCommand::run_cmd().to_text(), "run")
  assert_eq(@mb-edge-worker-test-kit.CliCommand::list_handlers().to_text(), "list-handlers")
  assert_eq(@mb-edge-worker-test-kit.CliCommand::help().to_text(), "help")
  match @mb-edge-worker-test-kit.parse_cli(["run", "health", "--format", "summary"]) {
    Some(req) => {
      assert_eq(req.command == @mb-edge-worker-test-kit.CliCommand::run_cmd(), true)
      assert_eq(req.case_name, "health")
      assert_eq(req.format == @mb-edge-worker-test-kit.ReportFormat::summary(), true)
    }
    None => assert_eq(1, 0)
  }
  match @mb-edge-worker-test-kit.parse_cli(["unknown"]) {
    Some(_) => assert_eq(1, 0)
    None => assert_eq(1, 1)
  }
}

test "CLI：帮助、列表与摘要" {
  assert_eq(@mb-edge-worker-test-kit.help_text().contains("Usage"), true)
  assert_eq(@mb-edge-worker-test-kit.list_handlers_text().contains("hello_handler"), true)
  let req = @mb-edge-worker-test-kit.CliRequest::new(
    @mb-edge-worker-test-kit.CliCommand::run_cmd(),
    @mb-edge-worker-test-kit.ReportFormat::text(),
    "health",
  )
  assert_eq(@mb-edge-worker-test-kit.request_summary(req).contains("command=run"), true)
}
