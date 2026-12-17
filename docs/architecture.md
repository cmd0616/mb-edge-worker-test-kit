# mb-edge-worker-test-kit 架构说明

## 1. 项目定位

`mb-edge-worker-test-kit` 为 MoonBit 边缘函数提供本地测试底座。它让开发者无需部署到 Cloudflare / Vercel / Deno 等平台，即可在本地构造请求、调用 handler、检查响应和模拟基础运行时资源。

一句话定位：

> 在本地模拟一次边缘函数请求，并测试它的响应。

## 2. 项目边界

本项目不是：

- 完整 Cloudflare Workers 仿真器；
- Durable Objects 实现；
- 部署工具；
- Web 框架；
- 官方 SDK 替代品。

MVP 聚焦：

```text
Request → Handler → Response → Assertions
```

## 3. 核心用户

| 用户 | 使用场景 |
|---|---|
| 边缘函数开发者 | 本地测试 handler |
| Web 框架作者 | 为框架写集成测试 |
| SDK 作者 | 验证 API binding 行为 |
| 教学项目 | 演示 MoonBit 边缘计算开发流程 |

## 4. MVP 能力

### 4.1 Request 构造

```text
TestRequest {
  method
  path
  headers
  body
}
```

### 4.2 Response 模型

```text
TestResponse {
  status
  headers
  body
}
```

### 4.3 Handler 调用

调用用户提供的 worker handler：

```text
handler(request, env, kv) -> response
```

### 4.4 断言

支持：

```text
status equals
header equals
body equals
body contains
```

### 4.5 Env 模拟

```text
TestEnv {
  vars
  region
  worker_name
  version
}
```

### 4.6 内存 KV

提供最小 KV 替身：

```text
get
set
delete
```

## 5. 总体架构

```text
Test Case
   │
   ▼
Request Builder
   │
   ▼
Env Builder ──→ Handler Runner ──→ Response
                                      │
                                      ▼
                                 Assertion Engine
                                      │
                                      ▼
                                  Test Report
```

## 6. 核心数据流

1. 用户定义测试用例；
2. `Request Builder` 构造本地请求；
3. `Env Builder` 构造环境变量和 KV；
4. `Handler Runner` 调用 worker handler；
5. `Assertion Engine` 检查 response；
6. `Test Report` 输出结果。

## 7. 模块分工

| 模块 | 职责 |
|---|---|
| `request.mbt` | 请求模型与构造器 |
| `response.mbt` | 响应模型 |
| `env.mbt` | 环境变量模拟 |
| `kv.mbt` | 内存 KV 替身 |
| `handler.mbt` | handler 调度与内置示例 |
| `assertion.mbt` | 响应断言 |
| `report.mbt` | 测试报告 |

## 8. 关键设计决策

### 8.1 不绑定单一平台

虽然 MVP 以 Cloudflare Worker 风格为主，但核心模型保持通用：

```text
request / response / env / resource
```

后续可加平台 adapter。

### 8.2 先做内存替身

KV、D1、R2 等资源先提供最小内存版本。  
目标是让本地测试闭环成立，而不是完整复刻云平台。

### 8.3 测试报告优先

报告需要明确：

- 用例名；
- 请求；
- 期望响应；
- 实际响应；
- 失败原因。

## 9. 扩展点

- Cloudflare adapter；
- Vercel Edge adapter；
- Deno adapter；
- D1 / R2 本地替身；
- 快照响应；
- 文件系统 fixture；
- CI 集成。

## 10. 验收标准

- 能构造请求；
- 能调用 handler；
- 能断言 status/header/body；
- 能注入环境变量；
- 能提供内存 KV；
- 能输出测试报告；
- 有一个 hello-worker 示例；
- `moon check` / `moon test` 通过。
