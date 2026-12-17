# MoonBit Edge Worker Local Test Kit

> 为 MoonBit 边缘计算项目提供本地请求模拟、运行状态检查和响应断言能力。

## 项目定位

`mb-edge-worker-test-kit` 面向 MoonBit 的 Cloudflare Workers、Vercel Edge、Deno Edge 等边缘函数场景。

MoonBit 生态里已经有 Cloudflare Workers bindings、D1 驱动、Edge Fetch adapter 和 Web 框架适配层，但缺少统一的**本地测试入口**。

本项目不重复实现边缘平台 SDK，而是提供：

```text
本地 Request
本地 handler 调用
Response 断言
环境变量模拟
KV / D1 / R2 等资源的本地替身
统一测试报告
```

通俗地说：

```text
不用先部署到云端
在本地就能模拟一次边缘请求
看 handler 返回了什么
看环境变量、KV、D1 是否按预期工作
```

## 直接效用

解决的问题：

1. 边缘函数每次测试都要部署，反馈慢；
2. 云端环境难以稳定复现；
3. 请求、响应、KV、D1 等上下文缺少统一测试方式；
4. 本地开发体验弱于 Node/TypeScript 生态。

## 目标用户

- 写 Cloudflare Workers 的 MoonBit 开发者；
- 使用 Vercel Edge / Deno Edge 的项目；
- MoonBit Web 框架作者；
- 需要为边缘函数写自动化测试的团队。

## MVP 范围

首版只承诺：

### 1. Request 构造器

支持构造常见 HTTP 请求：

```text
method
url/path
headers
body
```

### 2. Handler 调用器

调用用户提供的 worker handler，并返回响应结果。

### 3. Response 断言

支持基础断言：

```text
status
header
body contains
body equals
```

### 4. Env 模拟

支持注入键值环境变量。

### 5. KV 本地替身

提供内存版 KV：

```text
get
set
delete
```

### 6. 测试报告

输出用例通过/失败情况。

## 非目标

首版不做：

- 完整 Cloudflare 运行时仿真；
- 完整 Durable Objects；
- 完整 D1/R2 行为；
- 真实网络部署；
- 多平台适配器大战；
- 替代官方 SDK。

## 对应其他生态

| 生态 | 对应工具 |
|---|---|
| Cloudflare Workers | `wrangler dev`、`miniflare` |
| Vercel | `vercel dev` |
| Node/TypeScript | supertest、本地 dev server |
| Go/Rust Serverless | local invoke / lambda local test |

本项目的定位是 MoonBit 边缘函数开发体验中的本地测试层。

### 与生态已有能力的差异

诚实说明重合边界（初审反馈）：本地请求/环境注入与 `unmbt/ciallo-testing` 有交集，内存 KV/路由匹配与 `unmbt/ciallo` 有交集。差异不在单点能力，而在组合与定位：

| 维度 | 本项目 | ciallo / ciallo-testing | unmbt/moontide |
|---|---|---|---|
| 测试对象 | 用户 handler 纯函数 `(Request, Env, KV) -> Response`，不绑定框架 | `TestClient` 面向已用 ciallo 搭建的应用，走框架请求管线 | 面向运行中 API 的声明式测试与高并发压测 |
| 跨步骤状态 | `Scenario` 把同一个 `env`/`kv` 顺序传给多步骤，验证"先写后读" | 以单请求测试与事务回滚为主 | 请求级测试 |
| KV 过期 | `set_with_ttl` + `expire_before(now)`，由调用方显式传入 now 做过期清理（无真实时钟依赖） | 生产级 `RedisKvStore` / D1 / ORM | 不涉及 |
| 断言与报告 | 独立断言引擎 + 文本/摘要/JSON 报告，结构化 `AssertResult` | 框架内测试辅助 | 声明式断言 + 压测报告 |

本项目的非目标：不做生产级路由运行时、类型化路由/OpenAPI/ORM/Redis（属于 `ciallo`），也不做 API 压测（属于 `moontide`）。它只占"边缘 handler 的本地、无服务、可注入依赖的单元验证"这一层。

## 目录结构

```text
mb-edge-worker-test-kit/
├── README.md
├── docs/
│   ├── architecture.md   # 架构设计
│   ├── usage.md          # 使用指南
│   └── handlers.md       # handler 与上下文参考
├── request.mbt           # 请求模型
├── response.mbt          # 响应模型
├── env.mbt               # 环境变量模拟
├── kv.mbt                # 内存 KV 存储
├── assertion.mbt         # 响应断言引擎
├── handler.mbt           # handler 调用与内置示例
├── router.mbt            # 路由匹配
├── case.mbt              # 测试用例编排
├── report.mbt            # 报告生成
├── cli.mbt               # 命令解析与演示套件
├── scenario.mbt          # 多步骤场景
├── *_test.mbt            # 单元测试与集成测试
└── examples/
    └── worker-test.md
```

当前阶段：MVP 已实现，`moon check` 与 `moon test` 均通过，共 46 个测试。

## 验收标准

MVP 完成时至少满足：

1. 能构造一个本地 Request；
2. 能调用一个简单 worker handler；
3. 能对 status/header/body 做断言；
4. 能注入环境变量；
5. 能提供内存 KV；
6. 能输出统一测试报告；
7. `moon check` 与 `moon test` 通过。
