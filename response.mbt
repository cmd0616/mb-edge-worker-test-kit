// HTTP 响应模型与构造器。

/// 模拟 HTTP 响应。
pub struct TestResponse {
  status : Int
  body : String
  headers : Array[Header]
  mut duration_ms : Int
}

/// 创建响应。
pub fn TestResponse::new(status : Int, body : String) -> TestResponse {
  { status: status, body: body, headers: [], duration_ms: 0 }
}

/// 创建 200 响应。
pub fn TestResponse::ok(body : String) -> TestResponse {
  TestResponse::new(200, body)
}

/// 创建 404 响应。
pub fn TestResponse::not_found() -> TestResponse {
  TestResponse::new(404, "Not Found")
}

/// 创建 500 响应。
pub fn TestResponse::server_error(message : String) -> TestResponse {
  TestResponse::new(500, message)
}

/// 添加响应头。
pub fn TestResponse::header(self : TestResponse, name : String, value : String) -> TestResponse {
  self.headers.push(Header::new(name, value))
  self
}

/// 设置执行耗时。
pub fn TestResponse::with_duration(self : TestResponse, ms : Int) -> TestResponse {
  self.duration_ms = ms
  self
}

/// 查找响应头。
pub fn TestResponse::get_header(self : TestResponse, name : String) -> String? {
  for item in self.headers {
    if item.name == name {
      return Some(item.value)
    }
  }
  None
}

/// 判断响应头是否存在。
pub fn TestResponse::has_header(self : TestResponse, name : String) -> Bool {
  match self.get_header(name) {
    Some(_) => true
    None => false
  }
}

/// 判断状态码是否为成功。
pub fn TestResponse::is_success(self : TestResponse) -> Bool {
  self.status >= 200 && self.status < 300
}

/// 判断状态码是否为重定向。
pub fn TestResponse::is_redirect(self : TestResponse) -> Bool {
  self.status >= 300 && self.status < 400
}

/// 判断状态码是否为客户端错误。
pub fn TestResponse::is_client_error(self : TestResponse) -> Bool {
  self.status >= 400 && self.status < 500
}

/// 判断状态码是否为服务端错误。
pub fn TestResponse::is_server_error(self : TestResponse) -> Bool {
  self.status >= 500 && self.status < 600
}

/// 判断响应体是否包含子串。
pub fn TestResponse::body_contains(self : TestResponse, needle : String) -> Bool {
  contains_text(self.body, needle)
}

/// 响应描述。
pub fn TestResponse::describe(self : TestResponse) -> String {
  "HTTP " + self.status.to_string() + " (" + self.body.length().to_string() + " bytes, " +
  self.duration_ms.to_string() + "ms, " + self.headers.length().to_string() + " headers)"
}

/// 判断文本是否包含子串。
fn contains_text(text : String, needle : String) -> Bool {
  let t = text.to_array()
  let n = needle.to_array()
  if n.length() == 0 {
    return true
  }
  let mut i = 0
  while i + n.length() <= t.length() {
    let mut ok = true
    let mut j = 0
    while j < n.length() {
      if t[i + j] != n[j] {
        ok = false
      }
      j += 1
    }
    if ok {
      return true
    }
    i += 1
  }
  false
}

/// 空响应。
pub fn empty_response() -> TestResponse {
  TestResponse::new(0, "")
}
