# pstack 上游同步、注意事项与 DSH 复用指南

本文档记录：
1. 如何通过本地 Git 双分支从 [`cursor/plugins/pstack`](https://github.com/cursor/plugins/tree/main/pstack) 安全更新上游版本；
2. 更新与维护时的核心注意事项；
3. 如何在本机 **DSH（DeepSeek Harness）** 中复用这套技能与适配机制。

---

## 1. 本地改造清单（上游更新时必须保护的文件）

本插件目录使用 Git 双分支管理：
- `upstream` 分支：只保存从 `cursor/plugins/pstack` 拉取的纯净上游文件快照；
- `main` 分支：在 `upstream` 之上叠加 Antigravity / DSH 适配提交。

### 本地新增或改造的文件

| 文件 / 目录 | 状态 | 说明 |
| --- | --- | --- |
| `plugin.json` | 改造 | 清理未知字段，补充 `logo: "assets/logo.png"` 与 `suggestedPrompts` |
| `agents/poteto-agent.md` | 改造 | 改为 Antigravity 原生 subagent frontmatter（`subagent: true`、`mainAgent: false`、`tools`），移除 Cursor 模型 slug 和 `~/.cursor/` 路径 |
| `agents/comment-sicko.md` | 改造 | 补充 Antigravity subagent frontmatter（`subagent: true`、`mainAgent: false`、`tools`） |
| `docs/harness/antigravity.md` | 新增 | Cursor → Antigravity 完整映射手册（工具/子代理/模型/路径/跳过项） |
| `docs/harness/dsh.md` | 新增 | Cursor → DSH（DeepSeek Harness）映射手册 |
| `rules/AGENTS.md` | 新增 | 轻量触发指针，仅在调用 pstack 时引导读取 `antigravity.md` |
| `USAGE-ANTIGRAVITY.md` | 新增 | Antigravity 日常项目使用指南 |
| `UPSTREAM-SYNC.md` | 新增 | 本文档 |
| `.gitignore` | 新增 | 排除临时文件、缓存、`rules/pstack-models.md`（若不想提交个人模型偏好） |
| `.cursor-plugin/`、`automations/benny/`、`skills/make-bot-ui/` | 删除 | 纯 Cursor 专属目录，在 `main` 分支移除 |

> **关键设计**：59 个保留的 `skills/*/SKILL.md` **一字未改**，所有平台差异集中在适配层和 2 个 agent 文件，确保后续 `git merge upstream` 几乎无冲突。

---

## 2. 从上游更新的标准流程（Git 双分支）

假设你想把上游最新版同步到本地插件目录：

```powershell
# 1. 进入插件目录，确保工作区干净
Set-Location "$env:USERPROFILE\.gemini\config\plugins\pstack"
git status

# 2. 临时拉取上游最新 pstack（到系统临时目录）
$tmp = Join-Path $env:TEMP "cursor-plugins-sync"
if (Test-Path $tmp) { Remove-Item -Recurse -Force $tmp }
git clone --depth=1 --sparse https://github.com/cursor/plugins.git $tmp
git -C $tmp sparse-checkout set pstack

# 3. 切到 upstream 分支，用上游最新快照全量替换（保留 .git）
git checkout upstream
Get-ChildItem -Force | Where-Object { $_.Name -ne '.git' } | Remove-Item -Recurse -Force
Copy-Item -Path (Join-Path $tmp 'pstack\*') -Destination '.' -Recurse -Force
if (Test-Path (Join-Path $tmp 'pstack\.cursor-plugin')) {
  Copy-Item -Path (Join-Path $tmp 'pstack\.cursor-plugin') -Destination '.' -Recurse -Force
}
if (Test-Path (Join-Path $tmp 'pstack\.gitignore')) {
  Copy-Item -Path (Join-Path $tmp 'pstack\.gitignore') -Destination '.' -Force
}

# 4. 查看上游改动并提交到 upstream 分支
git status
# 读取上游新版本号用于 commit message
$ver = (Get-Content "$tmp\pstack\plugin.json" -Raw | ConvertFrom-Json).version
git add -A
git commit -m "chore(upstream): sync cursor/plugins pstack v$ver"

# 5. 切回 main 分支合并上游变更
git checkout main
git merge upstream

# 6. 清理临时目录
Remove-Item -Recurse -Force $tmp
```

---

## 3. 合并上游后的必查注意事项

每次 `git merge upstream` 完成后，务必按以下清单复核：

1. **检查 `plugin.json` 冲突**：
   - 更新 `version` 为上游新版本号，但保留 Antigravity 的 `logo` 和 `suggestedPrompts`，不要带回 `$schema`/`license`/`keywords` 等无效顶层字段。
2. **检查 2 个 subagent 文件（`agents/poteto-agent.md`、`agents/comment-sicko.md`）**：
   - 上游更新提示词正文时，合并其改进，但**必须保留** Antigravity 的 `subagent: true`、`mainAgent: false`、`tools: [...]`，**绝不能**把 Cursor 的 `model: claude-opus-...` 或 `is_background: true` 合并回来。
3. **检查上游是否新增了 Cursor 专属技能或目录**：
   - 查看 `git diff --stat upstream~1..upstream`，如果上游新增了依赖 Cursor Automations / `api2.cursor.sh` / Bugbot 的新技能或新目录，按需在 `main` 分支删除并在 `docs/harness/antigravity.md`（及 `dsh.md`）记录跳过规则。
4. **检查上游是否变更了模型默认角色或规则格式**：
   - 核对 `skills/setup-pstack/SKILL.md` 与 `docs/harness/claude-code.md` 的变动，把新增角色或新 Cursor 工具名同步补充到 `docs/harness/antigravity.md` 和 `docs/harness/dsh.md`。
5. **检查本地技能重名与加载状态**：
   - 确认新技能没有与本机 `~/.gemini/config/skills/` 或 `~/.agents/skills/` 重名；
   - 验证 `plugin.json` 可被 `ConvertFrom-Json` 正常解析，Antigravity 会自动热加载新技能（若 UI 列表未刷新，重启桌面端即可）。
6. **关于 `rules/pstack-models.md`**：
   - 如果你曾运行 `/setup-pstack` 生成了 `rules/pstack-models.md`，上游新增或改名角色后建议重新跑一次 `/setup-pstack`。

---

## 4. 在 DSH（DeepSeek Harness）中复用这套机制

本机 DSH（`~/.dsh/profiles/desktop`）已安装 **`@michengai/dsh-skills-manager`** 和 **`superpowers-dsh`**，因此可以分层复用：

### 能力对比：哪些能直接用，哪些需要适配

| 组件 | DSH 可用性 | 原因与处理方式 |
| --- | --- | --- |
| `skills/`（59 个技能） | **可直接复用** | 标准 `SKILL.md` 格式，可由 `dsh-skills-manager` 直接只读挂接 |
| `docs/harness/dsh.md` | **已提供** | 将 Cursor 工具/子代理/transcript/路径映射为 DSH 原生能力（`skill`、`subagent`、`todo_write`、`workflow`、`pwsh` 等） |
| `rules/AGENTS.md` | **不会自动加载** | DSH 不读取 Antigravity 插件目录的 `rules/`；需在 `~/.dsh/AGENTS.md` 手动加一行指针 |
| `agents/*.md` | **非原生命名子代理** | DSH 无命名 subagent 注册机制；在 DSH 中通过 `subagent` 工具引用 `agents/poteto-agent.md` / `agents/comment-sicko.md` 作为提示词模板 |

### 轻量接入步骤（推荐，零重复拷贝、单源维护）

1. **在 DSH 中挂接技能目录**：
   - 打开 DSH 的 **Skills Manager**（侧栏「技能」或「设置 → 技能」）；
   - 点击顶栏 `➕` → **来源目录…**（或外部来源行上的「修改技能目录」），将外部来源指向：
     ```text
     C:\Users\XIAOZHU\.gemini\config\plugins\pstack\skills
     ```
   - 该挂载是只读的，后续在 Antigravity 里用 Git 更新 `pstack` 后，DSH 侧自动同步最新技能。
2. **在 `~/.dsh/AGENTS.md` 添加轻量触发规则**（可选，但强烈建议，否则 DSH 会直接看到 Cursor 工具名）：
   ```markdown
   ## pstack DSH Adapter

   When a task invokes any pstack skill (such as `poteto-mode`, `interrogate`, `arena`, `swarm`, `recall`, `no-comments`), read `C:\Users\XIAOZHU\.gemini\config\plugins\pstack\docs\harness\dsh.md` first and apply its tool, subagent, path, and skip mappings throughout the session.
   ```
3. **验证技能调用**：
   - 在 DSH 中输入需要调用 `poteto-mode` 或 `interrogate` 的任务，确认它先通过 `skill(name: "...")` 加载正文并参考 `docs/harness/dsh.md`。

### 进阶方向（若未来希望像 `superpowers-dsh` 一样做成独立 DSH 插件）

如果你后续想把 `pstack` 打包成可在 DSH 插件市场或 profile 直接安装的原生 Cordis 插件（类似本机已装的 `superpowers-dsh`）：
- 参考 `~/.dsh/profiles/desktop/node_modules/superpowers-dsh/` 的三件套结构：
  1. `lib/index.js`：向 `ctx.skills` 注册 `SkillProvider`（`PACKAGED_SKILL_RANK = 550`），并将 `disable-model-invocation: true` 映射到 `invocation: { modelInvocable: false, userInvocable: true }`；
  2. `cordis.patch.yml`：将插件挂载到宿主层；
  3. `scripts/check-dsh-compat.mjs`：对照 `@deepseek-ai/dsh-skill` 做契约校验。
