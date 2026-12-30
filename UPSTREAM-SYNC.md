# pstack 上游同步与维护指南（Antigravity）

本文档记录如何通过本地 Git 双分支从 [`cursor/plugins/pstack`](https://github.com/cursor/plugins/tree/main/pstack) 安全更新上游版本，以及更新与维护时的核心注意事项。

---

## 1. 本地改造清单（上游更新时必须保护的文件）

本插件目录使用 Git 双分支管理：
- `upstream` 分支：只保存从 `cursor/plugins/pstack` 拉取的纯净上游文件快照；
- `main` 分支：在 `upstream` 之上叠加 Antigravity 适配提交。

### 本地新增或改造的文件

| 文件 / 目录 | 状态 | 说明 |
| --- | --- | --- |
| `plugin.json` | 改造 | 清理未知字段，补充 `logo: "assets/logo.png"` 与 `suggestedPrompts` |
| `agents/poteto-agent.md` | 改造 | 改为 Antigravity 原生 subagent frontmatter（`subagent: true`、`mainAgent: false`、`tools`），移除 Cursor 模型 slug 和 `~/.cursor/` 路径 |
| `agents/comment-sicko.md` | 改造 | 补充 Antigravity subagent frontmatter（`subagent: true`、`mainAgent: false`、`tools`） |
| `docs/harness/antigravity.md` | 新增 | Cursor → Antigravity 完整映射手册（工具/子代理/模型/路径/跳过项） |
| `rules/AGENTS.md` | 新增 | 轻量触发指针，仅在调用 pstack 时引导读取 `antigravity.md` |
| `USAGE-ANTIGRAVITY.md` | 新增 | Antigravity 日常项目使用指南 |
| `UPSTREAM-SYNC.md` | 新增 | 本文档 |
| `.gitignore` | 新增 | 排除 `rules/pstack-models.md`、`node_modules/`、`.env` 与临时文件 |
| `.cursor-plugin/`、`automations/benny/`、`skills/make-bot-ui/` | 删除 | 纯 Cursor 专属目录，在 `main` 分支移除 |

> **关键设计**：59 个保留的 `skills/*/SKILL.md` **一字未改**，所有平台差异集中在适配层和 2 个 agent 文件，确保后续 `git merge upstream` 几乎无冲突。

---

## 2. 从上游更新的标准流程（Windows 无锁双分支方式）

> **为什么使用 `--work-tree` 更新 `upstream`？**  
> 在 Windows 上，Antigravity 运行时会持续监听 `~/.gemini/config/plugins/pstack/skills/`。如果直接在插件目录内切换分支并清空重建文件，容易触发文件占用锁错误。使用 `git --git-dir --work-tree` 在临时目录完成 `upstream` 分支提交，可做到零文件锁冲突、零中断实时插件目录。

```powershell
# 1. 进入插件目录，确保 main 分支工作区干净
$repo = "$env:USERPROFILE\.gemini\config\plugins\pstack"
git -C $repo status -sb

# 2. 临时拉取上游最新 pstack
$tmp = Join-Path $env:TEMP "cursor-plugins-sync"
if (Test-Path $tmp) { Remove-Item -Recurse -Force $tmp }
git clone --depth=1 --sparse https://github.com/cursor/plugins.git $tmp
git -C $tmp sparse-checkout set pstack
$upSrc = Join-Path $tmp "pstack"
$ver = (Get-Content (Join-Path $upSrc "plugin.json") -Raw | ConvertFrom-Json).version

# 3. 通过 --work-tree 在不改动插件工作区的前提下，将上游最新快照提交到 upstream 分支
git --git-dir="$repo\.git" --work-tree="$upSrc" checkout upstream
git --git-dir="$repo\.git" --work-tree="$upSrc" add -A
git --git-dir="$repo\.git" --work-tree="$upSrc" commit -m "chore(upstream): sync cursor/plugins pstack v$ver"

# 4. 切回 main 指针并重置索引（不破坏当前工作区），然后执行合并
git -C $repo symbolic-ref HEAD refs/heads/main
git -C $repo reset --mixed main
git -C $repo merge upstream

# 5. 解决可能出现的少量冲突（见第 3 节清单），验证后清理临时目录并按需推送
Remove-Item -Recurse -Force $tmp
# git -C $repo push origin main upstream
```

---

## 3. 合并上游后的必查注意事项

每次 `git merge upstream` 完成后，务必按以下清单复核：

1. **检查 `plugin.json` 冲突**：
   - 更新 `version` 为上游新版本号，但保留 Antigravity 的 `logo` 和 `suggestedPrompts`，不要带回 `$schema`/`license`/`keywords` 等无效顶层字段。
2. **检查 2 个 subagent 文件（`agents/poteto-agent.md`、`agents/comment-sicko.md`）**：
   - 上游更新提示词正文时，合并其改进，但**必须保留** Antigravity 的 `subagent: true`、`mainAgent: false`、`tools: [...]`，**绝不能**把 Cursor 的 `model: claude-opus-...` 或 `is_background: true` 合并回来。
3. **检查上游是否新增了 Cursor 专属技能或目录**：
   - 查看 `git diff --stat upstream~1..upstream`，如果上游新增了依赖 Cursor Automations / `api2.cursor.sh` / Bugbot 的新技能或新目录，按需在 `main` 分支删除并在 `docs/harness/antigravity.md` 记录跳过规则。
4. **检查上游是否变更了模型默认角色或工具名**：
   - 核对 `skills/setup-pstack/SKILL.md` 与 `docs/harness/claude-code.md` 的变动，把新增角色或新 Cursor 工具名同步补充到 `docs/harness/antigravity.md`。
5. **检查本地技能重名与加载状态**：
   - 确认新技能没有与本机 `~/.gemini/config/skills/` 或 `~/.agents/skills/` 重名；
   - 验证 `plugin.json` 可被 `ConvertFrom-Json` 正常解析，Antigravity 会自动热加载新技能（若 UI 列表未刷新，重启桌面端即可）。
6. **关于 `rules/pstack-models.md`**：
   - 如果曾运行 `/setup-pstack` 生成了 `rules/pstack-models.md`（已加入 `.gitignore`），上游新增或改名角色后建议重新跑一次 `/setup-pstack`。
