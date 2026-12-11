// 测试用例编排：把请求、handler 与断言组合成可运行的用例。

/// 一个边缘 worker 测试用例。
pub struct WorkerCase {
  name : String
  request : TestRequest
  handler : (TestRequest, TestEnv, MemoryKv) -> TestResponse
  mut expected_status : Int
  mut results : Array[AssertResult]
  mut executed : Bool
}

/// 创建测试用例。
pub fn WorkerCase::new(name : String, request : TestRequest, handler : (TestRequest, TestEnv, MemoryKv) -> TestResponse) -> WorkerCase {
  { name: name, request: request, handler: handler, expected_status: 200, results: [], executed: false }
}

/// 设置期望状态码。
pub fn WorkerCase::with_expected_status(self : WorkerCase, status : Int) -> WorkerCase {
  self.expected_status = status
  self
}

/// 运行测试用例。
pub fn WorkerCase::run(self : WorkerCase, env : TestEnv, kv : MemoryKv) -> Unit {
  let response = invoke_handler(self.handler, self.request, env, kv)
  let results = self.results
  results.push(assert_status(response, self.expected_status))
  results.push(assert_ok(response))
  self.results = results
  self.executed = true
}

/// 运行用例并追加自定义断言。
pub fn WorkerCase::run_with(self : WorkerCase, env : TestEnv, kv : MemoryKv, extra : Array[AssertResult]) -> Unit {
  let response = invoke_handler(self.handler, self.request, env, kv)
  let results = self.results
  results.push(assert_status(response, self.expected_status))
  for item in extra {
    results.push(item)
  }
  self.results = results
  self.executed = true
}

/// 从响应运行断言（供已有响应的场景使用）。
pub fn WorkerCase::assert_response(self : WorkerCase, response : TestResponse) -> Unit {
  let results = self.results
  results.push(assert_status(response, self.expected_status))
  results.push(assert_ok(response))
  self.results = results
}

/// 添加断言结果。
pub fn WorkerCase::add_result(self : WorkerCase, result : AssertResult) -> Unit {
  self.results.push(result)
}

/// 用例是否通过。
pub fn WorkerCase::passed(self : WorkerCase) -> Bool {
  all_assertions_passed(self.results)
}

/// 用例是否已执行。
pub fn WorkerCase::is_executed(self : WorkerCase) -> Bool {
  self.executed
}

/// 用例描述。
pub fn WorkerCase::describe(self : WorkerCase) -> String {
  let status = if self.passed() { "PASS" } else { "FAIL" }
  status + " " + self.name + " (" + count_passed(self.results).to_string() + "/" +
  self.results.length().to_string() + " assertions)"
}

/// 运行全部用例，返回执行后的用例数组。
pub fn run_cases(cases : Array[WorkerCase], env : TestEnv, kv : MemoryKv) -> Array[WorkerCase] {
  let result : Array[WorkerCase] = []
  for item in cases {
    item.run(env, kv)
    result.push(item)
  }
  result
}

/// 统计通过用例数。
pub fn count_case_passed(cases : Array[WorkerCase]) -> Int {
  let mut count = 0
  for item in cases {
    if item.passed() {
      count += 1
    }
  }
  count
}

/// 统计失败用例数。
pub fn count_case_failed(cases : Array[WorkerCase]) -> Int {
  cases.length() - count_case_passed(cases)
}
