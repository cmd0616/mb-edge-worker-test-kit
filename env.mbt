// 边缘运行时环境模拟：环境变量与上下文信息。

/// 环境变量键值对。
#derive(Eq)
pub struct EnvVar {
  name : String
  value : String
}

/// 创建环境变量。
pub fn EnvVar::new(name : String, value : String) -> EnvVar {
  { name: name, value: value }
}

/// 模拟边缘运行时环境。
pub struct TestEnv {
  vars : Array[EnvVar]
  mut region : String
  mut worker_name : String
  mut version : String
}

/// 创建默认环境。
pub fn TestEnv::new() -> TestEnv {
  {
    vars: [],
    region: "local",
    worker_name: "test-worker",
    version: "1.0.0",
  }
}

/// 设置环境变量。
pub fn TestEnv::set_var(self : TestEnv, name : String, value : String) -> TestEnv {
  self.vars.push(EnvVar::new(name, value))
  self
}

/// 读取环境变量。
pub fn TestEnv::get(self : TestEnv, name : String) -> String? {
  for item in self.vars {
    if item.name == name {
      return Some(item.value)
    }
  }
  None
}

/// 读取环境变量，缺失时返回默认值。
pub fn TestEnv::get_or(self : TestEnv, name : String, fallback : String) -> String {
  match self.get(name) {
    Some(value) => value
    None => fallback
  }
}

/// 判断环境变量是否存在。
pub fn TestEnv::has(self : TestEnv, name : String) -> Bool {
  match self.get(name) {
    Some(_) => true
    None => false
  }
}

/// 设置区域。
pub fn TestEnv::with_region(self : TestEnv, region : String) -> TestEnv {
  self.region = region
  self
}

/// 设置 worker 名称。
pub fn TestEnv::with_worker_name(self : TestEnv, name : String) -> TestEnv {
  self.worker_name = name
  self
}

/// 设置版本。
pub fn TestEnv::with_version(self : TestEnv, version : String) -> TestEnv {
  self.version = version
  self
}

/// 环境摘要。
pub fn TestEnv::summary(self : TestEnv) -> String {
  "worker=" + self.worker_name +
  " region=" + self.region +
  " version=" + self.version +
  " vars=" + self.vars.length().to_string()
}

/// 判断是否为生产环境。
pub fn TestEnv::is_production(self : TestEnv) -> Bool {
  match self.get("ENVIRONMENT") {
    Some(value) => value == "production"
    None => false
  }
}

/// 判断是否为本地环境。
pub fn TestEnv::is_local(self : TestEnv) -> Bool {
  self.region == "local" && !self.is_production()
}

/// 从预设创建本地开发环境。
pub fn local_env() -> TestEnv {
  TestEnv::new()
    .with_region("local")
    .set_var("ENVIRONMENT", "development")
    .set_var("LOG_LEVEL", "debug")
}

/// 从预设创建类生产环境。
pub fn staging_env() -> TestEnv {
  TestEnv::new()
    .with_region("ap-east-1")
    .set_var("ENVIRONMENT", "staging")
    .set_var("LOG_LEVEL", "info")
}
