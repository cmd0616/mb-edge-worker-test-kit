// 命令行解析与示例套件编排（纯字符串层，不依赖平台 IO）。

/// 命令类型。
#derive(Eq)
pub enum CliCommand {
  Run
  ListHandlers
  Help
}

/// 构造 run 命令。
pub fn CliCommand::run_cmd() -> CliCommand {
  Run
}

/// 构造 list-handlers 命令。
pub fn CliCommand::list_handlers() -> CliCommand {
  ListHandlers
}

/// 构造 help 命令。
pub fn CliCommand::help() -> CliCommand {
  Help
}

/// 命令转文本。
pub fn CliCommand::to_text(self : CliCommand) -> String {
  match self {
    Run => "run"
    ListHandlers => "list-handlers"
    Help => "help"
  }
}

/// 命令行请求。
pub struct CliRequest {
  command : CliCommand
  format : ReportFormat
  case_name : String
}

/// 创建请求。
pub fn CliRequest::new(command : CliCommand, format : ReportFormat, case_name : String) -> CliRequest {
  { command: command, format: format, case_name: case_name }
}

/// 解析命令行参数。
pub fn parse_cli(args : Array[String]) -> CliRequest? {
  if args.length() == 0 {
    return Some(CliRequest::new(Help, Text, ""))
  }
  let command = match args[0] {
    "run" => Run
    "list-handlers" => ListHandlers
    "help" => Help
    "-h" => Help
    "--help" => Help
    _ => return None
  }
  if command == Help || command == ListHandlers {
    return Some(CliRequest::new(command, Text, ""))
  }
  let mut format = Text
  let mut case_name = ""
  let mut i = 1
  while i < args.length() {
    let arg = args[i]
    if arg == "--format" && i + 1 < args.length() {
      let value = args[i + 1]
      if value == "json" {
        format = Json
      } else if value == "summary" {
        format = Summary
      } else {
        format = Text
      }
      i += 2
    } else if case_name.length() == 0 {
      case_name = arg
      i += 1
    } else {
      return None
    }
  }
  Some(CliRequest::new(command, format, case_name))
}

/// 帮助文本。
pub fn help_text() -> String {
  "mb-edge-worker-test-kit\n\nUsage:\n" +
  "  run [case-name] [--format text|summary|json]\n" +
  "  list-handlers\n  help\n"
}

/// 列出内置 handler。
pub fn list_handlers_text() -> String {
  "Built-in handlers:\n" +
  "- hello_handler\n- echo_handler\n- kv_read_handler\n- kv_write_handler\n" +
  "- env_handler\n- health_handler\n- not_found_handler\n" +
  "- method_not_allowed_handler\n- error_handler\n"
}

/// 请求摘要。
pub fn request_summary(req : CliRequest) -> String {
  "command=" + req.command.to_text() + " format=" + req.format.to_text() + " case=" + req.case_name
}

/// 构建演示用例套件。
pub fn demo_cases() -> Array[WorkerCase] {
  let cases : Array[WorkerCase] = []
  cases.push(WorkerCase::new("hello", TestRequest::get("/?name=MoonBit"), hello_handler))
  cases.push(WorkerCase::new("echo", TestRequest::post("/echo").with_body("payload"), echo_handler))
  cases.push(WorkerCase::new("health", TestRequest::get("/health"), health_handler))
  cases.push(WorkerCase::new("env", TestRequest::get("/env"), env_handler))
  cases
}

/// 按名称筛选用例。
pub fn select_cases(cases : Array[WorkerCase], name : String) -> Array[WorkerCase] {
  if name.length() == 0 {
    return cases
  }
  let result : Array[WorkerCase] = []
  for item in cases {
    if item.name == name {
      result.push(item)
    }
  }
  result
}

/// 执行命令行请求。
pub fn execute_request(req : CliRequest) -> String {
  match req.command {
    Help => help_text()
    ListHandlers => list_handlers_text()
    Run => {
      let cases = select_cases(demo_cases(), req.case_name)
      if cases.length() == 0 {
        return empty_suite_report()
      }
      let env = local_env()
      let kv = MemoryKv::new()
      let executed = run_cases(cases, env, kv)
      render_suite(executed, req.format)
    }
  }
}
