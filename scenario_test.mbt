// 场景脚本模块测试。

test "场景：创建与步骤管理" {
  let scenario = @mb-edge-worker-test-kit.Scenario::new("demo")
  assert_eq(scenario.len(), 0)
  let item = @mb-edge-worker-test-kit.WorkerCase::new(
    "step1",
    @mb-edge-worker-test-kit.TestRequest::get("/health"),
    @mb-edge-worker-test-kit.health_handler,
  )
  scenario.add(@mb-edge-worker-test-kit.ScenarioStep::new("probe", item))
  assert_eq(scenario.len(), 1)
}

test "场景：步骤执行" {
  let item = @mb-edge-worker-test-kit.WorkerCase::new(
    "probe",
    @mb-edge-worker-test-kit.TestRequest::get("/health"),
    @mb-edge-worker-test-kit.health_handler,
  )
  let step = @mb-edge-worker-test-kit.ScenarioStep::new("probe", item)
  let executed = step.execute(
    @mb-edge-worker-test-kit.TestEnv::new(),
    @mb-edge-worker-test-kit.MemoryKv::new(),
  )
  assert_eq(executed.passed(), true)
  assert_eq(executed.is_executed(), true)
}

test "场景：KV 读写流程" {
  let scenario = @mb-edge-worker-test-kit.kv_scenario()
  assert_eq(scenario.len(), 2)
  let kv = @mb-edge-worker-test-kit.MemoryKv::new()
  let results = scenario.run(@mb-edge-worker-test-kit.TestEnv::new(), kv)
  assert_eq(results.length(), 2)
  assert_eq(@mb-edge-worker-test-kit.scenario_passed(results), true)
  assert_eq(kv.get("token"), Some("secret"))
}

test "场景：健康检查流程" {
  let scenario = @mb-edge-worker-test-kit.health_scenario()
  let results = scenario.run(@mb-edge-worker-test-kit.TestEnv::new(), @mb-edge-worker-test-kit.MemoryKv::new())
  assert_eq(results.length(), 1)
  assert_eq(results[0].passed(), true)
  let text = @mb-edge-worker-test-kit.render_scenario("health-check", results)
  assert_eq(text.contains("Scenario: health-check"), true)
  assert_eq(text.contains("PASS"), true)
}

test "场景：失败步骤判定" {
  let item = @mb-edge-worker-test-kit.WorkerCase::new(
    "error",
    @mb-edge-worker-test-kit.TestRequest::get("/"),
    @mb-edge-worker-test-kit.error_handler,
  )
  let scenario = @mb-edge-worker-test-kit.Scenario::new("failing")
  scenario.add(@mb-edge-worker-test-kit.ScenarioStep::new("error-step", item))
  let results = scenario.run(@mb-edge-worker-test-kit.TestEnv::new(), @mb-edge-worker-test-kit.MemoryKv::new())
  assert_eq(@mb-edge-worker-test-kit.scenario_passed(results), false)
  assert_eq(@mb-edge-worker-test-kit.count_case_failed(results), 1)
}

test "用例：期望状态码与断言追加" {
  let item = @mb-edge-worker-test-kit.WorkerCase::new(
    "created",
    @mb-edge-worker-test-kit.TestRequest::post("/set?key=k").with_body("v"),
    @mb-edge-worker-test-kit.kv_write_handler,
  ).with_expected_status(201)
  item.run(@mb-edge-worker-test-kit.TestEnv::new(), @mb-edge-worker-test-kit.MemoryKv::new())
  assert_eq(item.passed(), true)
  item.add_result(@mb-edge-worker-test-kit.assert_body(
    @mb-edge-worker-test-kit.TestResponse::ok("x"), "y",
  ))
  assert_eq(item.passed(), false)
}

test "用例：直接响应断言" {
  let item = @mb-edge-worker-test-kit.WorkerCase::new(
    "manual",
    @mb-edge-worker-test-kit.TestRequest::get("/"),
    @mb-edge-worker-test-kit.health_handler,
  )
  item.assert_response(@mb-edge-worker-test-kit.TestResponse::ok("manual"))
  assert_eq(item.results.length(), 2)
  assert_eq(item.passed(), true)
}

test "场景：空场景" {
  let scenario = @mb-edge-worker-test-kit.Scenario::new("empty")
  let results = scenario.run(
    @mb-edge-worker-test-kit.TestEnv::new(),
    @mb-edge-worker-test-kit.MemoryKv::new(),
  )
  assert_eq(results.length(), 0)
  assert_eq(@mb-edge-worker-test-kit.scenario_passed(results), true)
  assert_eq(@mb-edge-worker-test-kit.render_scenario("empty", results).contains("Cases: 0"), true)
}
