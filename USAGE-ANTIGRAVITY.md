# PStack-AGY 使用指导（Antigravity 专版）

本仓库是 [`cursor/plugins/pstack`](https://github.com/cursor/plugins/tree/main/pstack)（当前基线 `v0.15.51`）的 **Antigravity 原生适配版**，采用分级适配架构，在保证 Antigravity + Windows 开箱好用的同时，保留清晰的 Git 双分支上游同步能力。

- **仓库地址**：`https://github.com/jugolink/PStack-AGY`
- **本机插件目录**：`~/.gemini/config/plugins/pstack`（Windows：`%USERPROFILE%\.gemini\config\plugins\pstack`）
- **管理与开关**：在 Antigravity 对话中点击 `customization://pstack` 或进入 **Customizations / Plugins**
- **相关文档**：[上游同步与维护指南](./UPSTREAM-SYNC.md) · [Antigravity 运行时映射表](./docs/harness/antigravity.md)

---

## 1. 在新机器安装 / 启用

直接克隆到 Antigravity 全局插件目录即可，Language Server 会自动发现（无需手动改 `config.json`）：

```powershell
git clone https://github.com/jugolink/PStack-AGY.git "$env:USERPROFILE\.gemini\config\plugins\pstack"
```

- **生效时机**：Agent 侧下一轮对话自动生效；如果打开 `customization://pstack` 桌面端列表尚未刷新，刷新界面或重启一次 Antigravity 即可。
- **上下文开销控制**：59 个技能中有 58 个带 `disable-model-invocation: true`，默认不会注入日常系统提示词，只有你显式调用（如 `/poteto-mode`）或通过 `/setup-pstack` 时才加载。

---

## 2. 适配状态一览（哪些已原生化，哪些走映射层）

| 层级 | 覆盖范围 | 说明 |
| --- | --- | --- |
| **原生改写（10 个核心技能 + 2 个子代理）** | `poteto-mode`、`setup-pstack`、`arena`、`swarm`、`interrogate`、`poteto-help`、`recall`、`automate-me`、`show-me-your-work`、`session-pickup`、`poteto-agent`、`comment-sicko` | 零 Cursor 残留；原生使用 `invoke_subagent` / `send_message` / `ask_question` / `update_steps` / `browser`、Antigravity 模型分层、混合历史检索和 Windows `log.ps1` |
| **零改动直接可用（34 个纯方法论/原则）** | 全部 24 个 `principle-*`、`tdd`、`unslop`、`why`、`blast-radius`、`teach`、`bro`、`in-your-own-words`、`reframe`、`typescript-best-practices` 等 | 无平台依赖，原生可用 |
| **运行时映射层覆盖（其余约 15 个专项技能/playbooks）** | `architect`、`how`、`correct`、`figure-it-out`、`no-comments`、`no-prose`、`reflect`、`create-verification-skill`、`babysit`、`shipping` 等 | 由 [rules/AGENTS.md](./rules/AGENTS.md) 引导自动读取 [docs/harness/antigravity.md](./docs/harness/antigravity.md) 映射执行 |

---

## 3. 日常项目高频用法

### 3.1 主入口：`/poteto-mode`（覆盖 80% 工程任务）

在非平凡任务开头直接调用 `/poteto-mode`，它会自动从 22 套 Playbooks 匹配流程、打开 `update_steps` 检查单、调用 `poteto-agent` 子代理并要求用真实运行结果验真：

```text
# 修 Bug（先复现、定位根因、修复并验证）
/poteto-mode 列表滚动时偶发卡顿，先复现定位根因，再修复并验证

# 做新功能（先定数据结构与模块边界）
/poteto-mode 给导出接口加增量同步支持，先定好数据结构和边界再实现

# 重构（保持外部行为不变并验证测试）
/poteto-mode 拆分 auth 中间件，保持行为不变并验证现有测试

# 性能优化（先测基线找瓶颈）
/poteto-mode 首屏渲染耗时 2 秒，先测基线找瓶颈再优化

# 拿不准用哪个流程
/poteto-help 我想评估一个小改动的风险并做代码评审，该用什么？
```

> **提示**：Antigravity 没有 Cursor 的 `Alt+Enter` Custom Mode，每个新的严谨任务开头显式带一次 `/poteto-mode` 即可；需要长时间无人值守跑完时，搭配 Antigravity 的 `/goal` 使用。

### 3.2 高频独立技能速查

| 你的目标 | 调用命令 | 实际行为（Antigravity） |
| --- | --- | --- |
| 搞懂一段代码怎么跑 | `/how` | 梳理真实执行链路并给文件行号证据 |
| 搞懂为什么这样设计 | `/why` | 从 git 历史、PR 和文档回溯原始决策 |
| 改动前测影响面 | `/blast-radius` | 找出受影响调用方并用运行证明安全性 |
| 写代码前先定接口/类型 | `/architect` | 跨函数边界前先敲定调用方形态与数据结构 |
| 对抗式审查当前 diff | `/interrogate` | 多档位并行子代理在隔离工作区尝试打破改动，只保留跑出实证的问题 |
| 多方案比稿再取长补短 | `/arena` | 多个子代理并行产出候选方案，交叉评审选底稿并手工嫁接最优部分 |
| 大范围分片并行检查 | `/swarm` | 用 `invoke_subagent` 并行扇出分片并汇总一份报告（区别于 Antigravity 原生 `/swarm` 看板） |
| 找回最近项目上下文 | `/recall` | 优先查 `claude-mem` MCP，再结合 `conversations` + `transcript.jsonl` 和 `git`/`gh` 输出状态胶囊 |
| 提交前删废话注释 | `/no-comments` | 召唤 `comment-sicko` 清理冗余注释并标出 `MUST KILL` 重构点 |
| 去 AI 味 / 写技术文档 | `/unslop` / `/technical-writing` | 清理套话，按工程文档规范收紧 PR/README/RFC |
| 记录长任务决策审计轨 | `/show-me-your-work` | Windows 直接运行 `scripts/log.ps1` 追加防注入 TSV 决策日志 |
| 沉淀个人习惯或项目规则 | `/automate-me` / `/correct` / `/reflect` | 生成个人 `-mode` 技能，或把重复踩坑固化到 lint/测试/类型检查 |
| 给项目生成端到端验证技能 | `/create-verification-skill` | 为当前项目生成可复跑的 `verify-*` 技能 |

---

## 4. 模型分层与 `/setup-pstack`

无需手工配置即可直接使用内建的 Antigravity 默认分层：

| 角色 | 默认 `invoke_subagent` 模型 |
| --- | --- |
| `feature, refactoring` / `bug-fix` / `perf-issue` / `hillclimb` / `judgment and prose` | `inherit`（跟随当前主对话模型） |
| `swarm workers`（机械编辑、并行切片、验证） | `flash` |
| `arena runners` / `interrogate reviewers`（多视角评审面板） | `Gemini Neon (High)`, `Gemini Carbon (High)`, `pro` |
| `arena cross-judge pool`（交叉评审候选池） | `Gemini Carbon (High)`, `pro`, `Gemini Neon (High)` |

**自定义预算或模型**：运行 `/setup-pstack`，按交互选项选择 `large` / `medium` / `small` 预算或单角色覆盖，配置会写入：
```text
~/.gemini/config/plugins/pstack/rules/pstack-models.md
```
该文件已被 `.gitignore` 忽略，不干扰上游同步；删除它或删除其中某行即恢复上述默认。

---

## 5. Windows 与专项能力注意事项

1. **决策日志脚本（Windows 原生）**：
   ```powershell
   pwsh -File "$env:USERPROFILE\.gemini\config\plugins\pstack\skills\show-me-your-work\scripts\log.ps1" decisions.tsv frame "选定方案A" "减少外部依赖" "commit 1a2b3c4" "tests green"
   ```
   已处理 PowerShell 以 `-` 开头的参数解析及表格公式注入转义（`=`, `+`, `-`, `@`）。
2. **UI / 前端验证**：上游 `control-ui`（`cursor-team-kit`）已原生替换为 Antigravity 内置 `browser` 子代理。
3. **历史检索（混合模式）**：`recall`、`automate-me`、`session-pickup` 会优先查 `claude-mem` MCP；若未安装 `claude-mem` 或需要核查原始工具输出，自动通过 Antigravity `conversations` API 定位工作区会话并读取 `brain/<conversation-id>/.system_generated/logs/transcript.jsonl`。
4. **缺少 `bun` 时的回退**：`babysit` / `shipping` 中的 `watch-pr` 依赖 `bun`，本机未装 `bun` 时会自动改用 `gh pr view` / `gh pr checks`；`worktree-cleanup` 的 macOS `simctl` 步骤在 Windows 自动跳过。
5. **重型可选技能**：`statechart`（需 `bun` + TLA+ / Lean 4）和 `ketchup-video`（需视频渲染链）按需使用，未安装对应工具时会明确提示而非静默失败。

---

## 6. 常见问题排查

| 现象 | 处理方式 |
| --- | --- |
| 在插件页打开 `customization://pstack` 提示未找到 | 桌面端缓存尚未刷新，刷新界面或重启一次 Antigravity 即可 |
| 技能没有自动触发 | 58 个技能故意设置了 `disable-model-invocation: true`，显式输入 `/技能名` 或通过 `/poteto-mode` 触发 |
| `/setup-pstack` 改完模型本轮没生效 | 规则文件对**新对话**生效，开一个新会话即可 |
| 想同步上游 `cursor/plugins/pstack` 新版本 | 按 [UPSTREAM-SYNC.md](./UPSTREAM-SYNC.md) 中的 Windows `--work-tree` 无锁双分支流程合并 |
