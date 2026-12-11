// 响应断言引擎：对模拟响应执行声明式断言。

/// 断言结果。
#derive(Eq)
pub struct AssertResult {
  name : String
  passed : Bool
  detail : String
}

/// 创建断言结果。
pub fn AssertResult::new(name : String, passed : Bool, detail : String) -> AssertResult {
  { name: name, passed: passed, detail: detail }
}

/// 断言结果转文本。
pub fn AssertResult::to_text(self : AssertResult) -> String {
  let flag = if self.passed { "PASS" } else { "FAIL" }
  flag + " " + self.name + ": " + self.detail
}

/// 断言状态码。
pub fn assert_status(response : TestResponse, expected : Int) -> AssertResult {
  if response.status == expected {
    AssertResult::new("status", true, "expected " + expected.to_string() + ", got " + response.status.to_string())
  } else {
    AssertResult::new("status", false, "expected " + expected.to_string() + ", got " + response.status.to_string())
  }
}

/// 断言响应成功。
pub fn assert_ok(response : TestResponse) -> AssertResult {
  if response.is_success() {
    AssertResult::new("ok", true, "status " + response.status.to_string())
  } else {
    AssertResult::new("ok", false, "status " + response.status.to_string() + " is not 2xx")
  }
}

/// 断言响应体完全相等。
pub fn assert_body(response : TestResponse, expected : String) -> AssertResult {
  if response.body == expected {
    AssertResult::new("body", true, "body matches")
  } else {
    AssertResult::new("body", false, "expected '" + expected + "', got '" + response.body + "'")
  }
}

/// 断言响应体包含子串。
pub fn assert_body_contains(response : TestResponse, needle : String) -> AssertResult {
  if response.body_contains(needle) {
    AssertResult::new("body-contains", true, "found '" + needle + "'")
  } else {
    AssertResult::new("body-contains", false, "body does not contain '" + needle + "'")
  }
}

/// 断言响应体为空。
pub fn assert_empty_body(response : TestResponse) -> AssertResult {
  if response.body.length() == 0 {
    AssertResult::new("empty-body", true, "body is empty")
  } else {
    AssertResult::new("empty-body", false, "body has " + response.body.length().to_string() + " bytes")
  }
}

/// 断言响应头存在。
pub fn assert_header(response : TestResponse, name : String) -> AssertResult {
  if response.has_header(name) {
    AssertResult::new("header", true, "header " + name + " exists")
  } else {
    AssertResult::new("header", false, "header " + name + " is missing")
  }
}

/// 断言响应头值。
pub fn assert_header_value(response : TestResponse, name : String, expected : String) -> AssertResult {
  match response.get_header(name) {
    Some(value) => {
      if value == expected {
        AssertResult::new("header-value", true, name + "=" + value)
      } else {
        AssertResult::new("header-value", false, name + " expected '" + expected + "', got '" + value + "'")
      }
    }
    None => AssertResult::new("header-value", false, "header " + name + " is missing")
  }
}

/// 断言响应耗时不超过阈值。
pub fn assert_duration(response : TestResponse, limit_ms : Int) -> AssertResult {
  if response.duration_ms <= limit_ms {
    AssertResult::new("duration", true, response.duration_ms.to_string() + "ms <= " + limit_ms.to_string() + "ms")
  } else {
    AssertResult::new("duration", false, response.duration_ms.to_string() + "ms > " + limit_ms.to_string() + "ms")
  }
}

/// 统计通过的断言数。
pub fn count_passed(results : Array[AssertResult]) -> Int {
  let mut count = 0
  for result in results {
    if result.passed {
      count += 1
    }
  }
  count
}

/// 统计失败的断言数。
pub fn count_failed(results : Array[AssertResult]) -> Int {
  results.length() - count_passed(results)
}

/// 判断是否全部通过。
pub fn all_assertions_passed(results : Array[AssertResult]) -> Bool {
  count_failed(results) == 0
}

/// 渲染断言结果列表。
pub fn render_assertions(results : Array[AssertResult]) -> String {
  let mut text = ""
  for result in results {
    if text.length() > 0 {
      text = text + "\n"
    }
    text = text + result.to_text()
  }
  text
}
