// 测试报告生成：汇总用例执行结果与断言明细。

/// 报告格式。
#derive(Eq)
pub enum ReportFormat {
  Text
  Summary
  Json
}

/// 构造文本格式。
pub fn ReportFormat::text() -> ReportFormat {
  Text
}

/// 构造摘要格式。
pub fn ReportFormat::summary() -> ReportFormat {
  Summary
}

/// 构造 JSON 风格格式。
pub fn ReportFormat::json() -> ReportFormat {
  Json
}

/// 格式转文本。
pub fn ReportFormat::to_text(self : ReportFormat) -> String {
  match self {
    Text => "text"
    Summary => "summary"
    Json => "json"
  }
}

/// 生成测试摘要。
pub fn suite_summary(cases : Array[WorkerCase]) -> String {
  "Cases: " + cases.length().to_string() +
  " Passed: " + count_case_passed(cases).to_string() +
  " Failed: " + count_case_failed(cases).to_string()
}

/// 生成完整文本报告。
pub fn render_suite_report(cases : Array[WorkerCase]) -> String {
  let mut text = "Edge Worker Test Report\n" + suite_summary(cases) + "\n\n"
  for item in cases {
    text = text + "- " + item.describe() + "\n"
    for result in item.results {
      text = text + "  " + result.to_text() + "\n"
    }
  }
  text
}

/// 生成摘要报告。
pub fn render_summary_report(cases : Array[WorkerCase]) -> String {
  let total = cases.length()
  let rate = if total == 0 { 0 } else { count_case_passed(cases) * 1000 / total }
  suite_summary(cases) + " PassRate: " + rate.to_string() + "/1000"
}

/// 生成 JSON 风格报告。
pub fn render_json_report(cases : Array[WorkerCase]) -> String {
  let mut text = "{\"cases\":" + cases.length().to_string()
  text = text + ",\"passed\":" + count_case_passed(cases).to_string()
  text = text + ",\"failed\":" + count_case_failed(cases).to_string()
  text = text + ",\"results\":["
  let mut first = true
  for item in cases {
    if !first {
      text = text + ","
    }
    first = false
    let status = if item.passed() { "pass" } else { "fail" }
    text = text + "{\"name\":\"" + item.name + "\",\"status\":\"" + status + "\"}"
  }
  text + "]}"
}

/// 按格式渲染报告。
pub fn render_suite(cases : Array[WorkerCase], format : ReportFormat) -> String {
  match format {
    Text => render_suite_report(cases)
    Summary => render_summary_report(cases)
    Json => render_json_report(cases)
  }
}

/// 判断测试套件是否全部通过。
pub fn suite_passed(cases : Array[WorkerCase]) -> Bool {
  count_case_failed(cases) == 0
}

/// 列出失败用例。
pub fn failed_cases(cases : Array[WorkerCase]) -> Array[WorkerCase] {
  let result : Array[WorkerCase] = []
  for item in cases {
    if !item.passed() {
      result.push(item)
    }
  }
  result
}

/// 生成空套件报告。
pub fn empty_suite_report() -> String {
  "No test cases."
}
