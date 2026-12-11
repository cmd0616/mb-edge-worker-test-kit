// 场景脚本：把多个用例组织为带顺序语义的场景，支持 KV 状态在步骤间传递。

/// 场景步骤。
pub struct ScenarioStep {
  name : String
  case : WorkerCase
}

/// 创建场景步骤。
pub fn ScenarioStep::new(name : String, item : WorkerCase) -> ScenarioStep {
  { name: name, case: item }
}

/// 执行单个步骤并返回用例。
pub fn ScenarioStep::execute(self : ScenarioStep, env : TestEnv, kv : MemoryKv) -> WorkerCase {
  self.case.run(env, kv)
  self.case
}

/// 一个测试场景。
pub struct Scenario {
  name : String
  steps : Array[ScenarioStep]
}

/// 创建场景。
pub fn Scenario::new(name : String) -> Scenario {
  { name: name, steps: [] }
}

/// 添加步骤。
pub fn Scenario::add(self : Scenario, step : ScenarioStep) -> Unit {
  self.steps.push(step)
}

/// 执行整个场景，返回执行后的用例。
pub fn Scenario::run(self : Scenario, env : TestEnv, kv : MemoryKv) -> Array[WorkerCase] {
  let results : Array[WorkerCase] = []
  for step in self.steps {
    results.push(step.execute(env, kv))
  }
  results
}

/// 场景步骤数量。
pub fn Scenario::len(self : Scenario) -> Int {
  self.steps.length()
}

/// 构建 KV 读写场景。
pub fn kv_scenario() -> Scenario {
  let scenario = Scenario::new("kv-flow")
  scenario.add(ScenarioStep::new(
    "write",
    WorkerCase::new(
      "write token",
      TestRequest::post("/set?key=token").with_body("secret"),
      kv_write_handler,
    ).with_expected_status(201),
  ))
  scenario.add(ScenarioStep::new(
    "read",
    WorkerCase::new(
      "read token",
      TestRequest::get("/get?key=token"),
      kv_read_handler,
    ),
  ))
  scenario
}

/// 构建健康检查场景。
pub fn health_scenario() -> Scenario {
  let scenario = Scenario::new("health-check")
  scenario.add(ScenarioStep::new(
    "probe",
    WorkerCase::new("health", TestRequest::get("/health"), health_handler),
  ))
  scenario
}

/// 判断场景是否全部通过。
pub fn scenario_passed(cases : Array[WorkerCase]) -> Bool {
  suite_passed(cases)
}

/// 渲染场景报告。
pub fn render_scenario(name : String, cases : Array[WorkerCase]) -> String {
  "Scenario: " + name + "\n" + render_suite_report(cases)
}
