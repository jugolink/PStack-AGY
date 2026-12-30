# pstack 在 Antigravity 中的使用指南

本插件改编自 [`cursor/plugins/pstack`](https://github.com/cursor/plugins/tree/main/pstack)（当前基线 `v0.15.51`），已通过 [antigravity.md](./docs/harness/antigravity.md) 和 [AGENTS.md](./rules/AGENTS.md) 适配到 Antigravity。

- 插件位置：`~/.gemini/config/plugins/pstack`（Windows：`%USERPROFILE%\.gemini\config\plugins\pstack`）
- 管理入口：在 Antigravity 对话中点击 `customization://pstack` 或进入 **Customizations / Plugins** 开关

---

## 1. 最省心的日常用法

### 80% 场景只记一个入口：`/poteto-mode`

在任何非平凡工程任务开头调用 `/poteto-mode`（或直接说“用 poteto-mode 来做……”），它会自动：
1. 从 22 套 Playbooks 中匹配流程，并用 `update_steps` 列出检查单；
2. 按步骤自动调用底层原则（`principle-*`）与子技能（`architect`、`tdd`、`unslop`、`no-comments` 等）；
3. 用 `poteto-agent` 派发子任务，先验证真实运行结果再汇报。

**常用示例：**
- **修 Bug（先复现再修）**：`/poteto-mode 列表滚动时偶发卡顿，先复现定位根因，再修复并验证`
- **做新功能（先定数据结构）**：`/poteto-mode 给导出接口加增量同步支持，先定好数据结构和边界再实现`
- **做重构**：`/poteto-mode 拆分 auth 中间件，保持行为不变并验证现有测试`
- **性能优化**：`/poteto-mode 首屏渲染耗时 2 秒，先测基线找瓶颈再优化`
- **拿不准该用哪个技能**：`/poteto-help 我想重构一个模块并做代码评审，该用哪个流程？`

---

## 2. 高频独立技能速查

除 `/poteto-mode` 外，以下技能在日常项目中最常单独调用：

| 场景 | 技能 | 说明 |
| --- | --- | --- |
| 搞懂代码怎么跑的 | `/how` | 梳理某个子系统的真实执行路径 |
| 搞懂为什么这么写 | `/why` | 从 git 历史、PR 和文档追溯设计原因 |
| 改动前评估影响面 | `/blast-radius` | 找出可能受影响的调用方并用运行证明安全性 |
| 跨模块设计先定接口 | `/architect` | 写代码前先敲定调用方式、类型和模块边界 |
| 对抗式审查当前 diff | `/interrogate` | 多视角尝试打破当前改动，只保留跑出实证的问题 |
| 多方案并行比稿再融合 | `/arena` | 让多个子代理独立出方案，挑底稿并嫁接最优部分 |
| 大范围并行排查/检查 | `/swarm` | 按分片并行跑多个子代理并汇总一份报告（走 `invoke_subagent`，区别于 Antigravity 原生 `/swarm`） |
| 提交前清掉废话注释 | `/no-comments` | 召唤 `comment-sicko` 清理无用注释并标出可重构的怪代码 |
| 写文档/PR 说明去 AI 味 | `/unslop` / `/technical-writing` | 去除模板化表达，按工程文档标准收紧文字 |
| 复盘并沉淀到项目规范 | `/correct` / `/reflect` | 把反复踩坑的规则编码进 lint/测试/技能里 |
| 给项目生成验证技能 | `/create-verification-skill` | 在当前项目中生成可重复执行的端到端验证技能 |

---

## 3. 模型配置策略

- **默认策略（当前）**：未预置 `rules/pstack-models.md`，所有角色默认使用 `inherit`（跟随当前对话主模型），不硬编码 Cursor 的模型名，开箱不报错。
- **按需细化模型预算**：当你想给不同角色（写代码 / 评审面板 / 轻量扇出）分配不同模型档位时，直接运行：
  ```text
  /setup-pstack
  ```
  按 [antigravity.md](./docs/harness/antigravity.md) 的映射，它会将你的选择写入本插件目录下的 `rules/pstack-models.md`（纯 Markdown，不写 `.mdc`）。想恢复默认只需删除该文件或对应行。

---

## 4. 在具体业务项目中的落地建议

1. **先做小范围验证再上重型流程**：第一次在新项目使用时，建议先从 `/how`、`/interrogate` 或一个小型 `/poteto-mode` Bug 修复开始，确认子代理和本地测试命令都跑顺。
2. **UI/前端项目的验证替代**：上游 `poteto-mode` 提到的 `control-ui`（属于 `cursor-team-kit`）在 Antigravity 中不可用，适配层已将其映射为使用 Antigravity 内置的 `browser` 子代理做页面交互验证。
3. **不污染日常非 pstack 对话**：
   - 58 个带 `disable-model-invocation: true` 的技能不会常驻模型目录，不会挤占上下文；
   - [rules/AGENTS.md](./rules/AGENTS.md) 仅 482 字节，明确约束“只有调用 pstack 技能或子代理时才加载适配手册”。
4. **避免和 Antigravity 原生命令混淆**：
   - 需要 Antigravity 原生多 Agent 协作看板时，显式使用 `/swarm`；
   - 只是想让 `pstack` 用子代理分片扇出时，直接说“用 pstack 的 swarm 技能并行检查……”或在 `/poteto-mode` 中自动触发。
5. **Windows 环境注意点**：
   - `skills/poteto-mode/scripts/` 和 `skills/statechart/scripts/` 中的 `.ts` 辅助脚本默认使用 `bun`；若本机未安装 `bun`，可改用 `node` / `gh` / `git` 或安装 Bun 后再运行。
   - 涉及 macOS iOS Simulator 清理的步骤（`worktree-cleanup`）在 Windows 上会自动跳过。
