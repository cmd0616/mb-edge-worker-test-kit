// 请求路由匹配：支持精确路径、通配路径与路径参数占位符。

/// 一条路由规则。
#derive(Eq)
pub struct Route {
  pattern : String
  name : String
}

/// 创建路由。
pub fn Route::new(pattern : String, name : String) -> Route {
  { pattern: pattern, name: name }
}

/// 路径段拆分。
pub fn split_segments(path : String) -> Array[String] {
  let result : Array[String] = []
  let chars = path.to_array()
  let mut start = 0
  let mut i = 0
  while i < chars.length() {
    if chars[i] == '/' {
      if i > start {
        result.push(String::from_array(chars[start:i]))
      }
      start = i + 1
    }
    i += 1
  }
  if start < chars.length() {
    result.push(String::from_array(chars[start:chars.length()]))
  }
  result
}

/// 判断路径段是否为参数占位符。
pub fn is_placeholder(segment : String) -> Bool {
  segment.length() > 1 && segment.to_array()[0] == ':'
}

/// 两段路径是否匹配。
fn segment_matches(pattern : String, actual : String) -> Bool {
  pattern == "*" || is_placeholder(pattern) || pattern == actual
}

/// 路由是否匹配路径。
pub fn route_matches(route : Route, path : String) -> Bool {
  let p = split_segments(route.pattern)
  let s = split_segments(path_only(path))
  let wildcard_tail = p.length() > 0 && p[p.length() - 1] == "*"
  if wildcard_tail {
    if s.length() < p.length() - 1 {
      return false
    }
  } else if p.length() != s.length() {
    return false
  }
  let mut i = 0
  while i < p.length() {
    if i == p.length() - 1 && wildcard_tail {
      return true
    }
    if !segment_matches(p[i], s[i]) {
      return false
    }
    i += 1
  }
  true
}

/// 在路由列表中查找首个匹配。
pub fn find_route(routes : Array[Route], path : String) -> Route? {
  for route in routes {
    if route_matches(route, path) {
      return Some(route)
    }
  }
  None
}

/// 统计匹配的路由数量。
pub fn match_count(routes : Array[Route], path : String) -> Int {
  let mut count = 0
  for route in routes {
    if route_matches(route, path) {
      count += 1
    }
  }
  count
}

/// 提取路径参数。
pub fn path_params(pattern : String, path : String) -> Array[(String, String)] {
  let result : Array[(String, String)] = []
  let p = split_segments(pattern)
  let s = split_segments(path_only(path))
  if p.length() != s.length() {
    return result
  }
  let mut i = 0
  while i < p.length() {
    if is_placeholder(p[i]) {
      let name = String::from_array(p[i].to_array()[1:p[i].length()])
      result.push((name, s[i]))
    }
    i += 1
  }
  result
}

/// 查找命名参数的值。
pub fn param_value(params : Array[(String, String)], name : String) -> String {
  for param in params {
    if param.0 == name {
      return param.1
    }
  }
  ""
}

/// 渲染路由列表。
pub fn render_routes(routes : Array[Route]) -> String {
  let mut text = ""
  for route in routes {
    if text.length() > 0 {
      text = text + "\n"
    }
    text = text + route.name + " -> " + route.pattern
  }
  text
}
