// HTTP 请求模型与构造器。

/// HTTP 方法。
#derive(Eq)
pub enum HttpMethod {
  Get
  Post
  Put
  Patch
  Delete
  Head
  Options
}

/// 构造 GET。
pub fn HttpMethod::get() -> HttpMethod {
  Get
}

/// 构造 POST。
pub fn HttpMethod::post() -> HttpMethod {
  Post
}

/// 构造 PUT。
pub fn HttpMethod::put() -> HttpMethod {
  Put
}

/// 构造 PATCH。
pub fn HttpMethod::patch() -> HttpMethod {
  Patch
}

/// 构造 DELETE。
pub fn HttpMethod::delete() -> HttpMethod {
  Delete
}

/// 构造 HEAD。
pub fn HttpMethod::head() -> HttpMethod {
  Head
}

/// 构造 OPTIONS。
pub fn HttpMethod::options() -> HttpMethod {
  Options
}

/// 方法转文本。
pub fn HttpMethod::to_text(self : HttpMethod) -> String {
  match self {
    Get => "GET"
    Post => "POST"
    Put => "PUT"
    Patch => "PATCH"
    Delete => "DELETE"
    Head => "HEAD"
    Options => "OPTIONS"
  }
}

/// 判断方法是否可携带请求体。
pub fn HttpMethod::allows_body(self : HttpMethod) -> Bool {
  match self {
    Get => false
    Head => false
    Options => false
    _ => true
  }
}

/// 从文本解析 HTTP 方法。
pub fn parse_method(text : String) -> HttpMethod? {
  if text == "GET" {
    Some(Get)
  } else if text == "POST" {
    Some(Post)
  } else if text == "PUT" {
    Some(Put)
  } else if text == "PATCH" {
    Some(Patch)
  } else if text == "DELETE" {
    Some(Delete)
  } else if text == "HEAD" {
    Some(Head)
  } else if text == "OPTIONS" {
    Some(Options)
  } else {
    None
  }
}

/// 请求头键值对。
#derive(Eq)
pub struct Header {
  name : String
  value : String
}

/// 创建请求头。
pub fn Header::new(name : String, value : String) -> Header {
  { name: name, value: value }
}

/// 模拟 HTTP 请求。
pub struct TestRequest {
  verb : HttpMethod
  path : String
  mut body : String
  headers : Array[Header]
  mut client_ip : String
}

/// 创建 GET 请求。
pub fn TestRequest::get(path : String) -> TestRequest {
  { verb: Get, path: path, body: "", headers: [], client_ip: "127.0.0.1" }
}

/// 创建 POST 请求。
pub fn TestRequest::post(path : String) -> TestRequest {
  { verb: Post, path: path, body: "", headers: [], client_ip: "127.0.0.1" }
}

/// 创建通用请求。
pub fn TestRequest::new(verb : HttpMethod, path : String) -> TestRequest {
  { verb: verb, path: path, body: "", headers: [], client_ip: "127.0.0.1" }
}

/// 设置请求体。
pub fn TestRequest::with_body(self : TestRequest, body : String) -> TestRequest {
  self.body = body
  self
}

/// 设置客户端 IP。
pub fn TestRequest::with_client_ip(self : TestRequest, ip : String) -> TestRequest {
  self.client_ip = ip
  self
}

/// 添加请求头。
pub fn TestRequest::header(self : TestRequest, name : String, value : String) -> TestRequest {
  self.headers.push(Header::new(name, value))
  self
}

/// 查找请求头。
pub fn TestRequest::get_header(self : TestRequest, name : String) -> String? {
  for item in self.headers {
    if item.name == name {
      return Some(item.value)
    }
  }
  None
}

/// 判断请求头是否存在。
pub fn TestRequest::has_header(self : TestRequest, name : String) -> Bool {
  match self.get_header(name) {
    Some(_) => true
    None => false
  }
}

/// 请求描述。
pub fn TestRequest::describe(self : TestRequest) -> String {
  self.verb.to_text() + " " + self.path + " (" + self.client_ip + ") headers=" + self.headers.length().to_string()
}

/// 从查询参数中取值。
pub fn query_value(path : String, key : String) -> String {
  let marker = key + "="
  let chars = path.to_array()
  let pat = marker.to_array()
  let mut i = 0
  while i + pat.length() <= chars.length() {
    let mut matched = true
    let mut j = 0
    while j < pat.length() {
      if chars[i + j] != pat[j] {
        matched = false
      }
      j += 1
    }
    if matched {
      let mut end = i + pat.length()
      while end < chars.length() && chars[end] != '&' {
        end += 1
      }
      return String::from_array(chars[i + pat.length():end])
    }
    i += 1
  }
  ""
}

/// 去掉 URL 查询串。
pub fn path_only(path : String) -> String {
  let chars = path.to_array()
  let mut end = chars.length()
  let mut i = 0
  while i < chars.length() {
    if chars[i] == '?' {
      end = i
    }
    i += 1
  }
  String::from_array(chars[0:end])
}
