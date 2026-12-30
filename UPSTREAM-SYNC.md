# pstack 上游同步与维护指南（Antigravity）

本文档记录如何通过本地 Git 双分支从 [`cursor/plugins/pstack`](https://github.com/cursor/plugins/tree/main/pstack) 安全更新上游版本，以及更新与维护时的核心注意事项。

---

## 1. 本地改造清单（上游更新时必须保护的文件）

本插件目录使用 Git 双分支管理：
- `upstream` 分支：只保存从 `cursor/plugins/pstack` 拉取的纯净上游文件快照；
- `main` 分支：在 `upstream` 之上叠加 Antigravity 适配提交。

### 本地新增或改造的文件

| 类别 | 文件 / 目录 | 状态 | 说明 |
| --- | --- | --- | --- |
| 插件清单 | `plugin.json` | 改造 | 清理未知字段，补充 `logo: "assets/logo.png"` 与 `suggestedPrompts` |
| 子代理 | `agents/poteto-agent.md`、`agents/comment-sicko.md` | 改造 | 改为 Antigravity 原生 subagent frontmatter（`subagent: true`、`mainAgent: false`、`tools`），移除 Cursor 模型 slug 和 `~/.cursor/` 路径 |
| 核心高频技能（分级原生化） | `skills/poteto-mode/SKILL.md`、`skills/setup-pstack/SKILL.md`、`skills/arena/SKILL.md`、`skills/swarm/SKILL.md`、`skills/interrogate/SKILL.md`、`skills/poteto-help/SKILL.md` | 改造 | 原生使用 `invoke_subagent` / `ask_question` / `update_steps` / `browser`、Antigravity 模型分层与 `rules/pstack-models.md` |
| 历史检索技能 | `skills/recall/SKILL.md`、`skills/automate-me/SKILL.md`、`skills/poteto-mode/playbooks/session-pickup.md` | 改造 | 改用 `claude-mem` + Antigravity `conversations` + `transcript.jsonl` 混合检索，以及 `agy-customizations` |
| Windows 辅助 | `skills/show-me-your-work/scripts/log.ps1`、`skills/show-me-your-work/SKILL.md` | 新增/改造 | 补齐 Windows 原生 PowerShell TSV 日志脚本与 Antigravity transcript 路径 |
| 适配层与文档 | `docs/harness/antigravity.md`、`rules/AGENTS.md`、`USAGE-ANTIGRAVITY.md`、`UPSTREAM-SYNC.md`、`.gitignore` | 新增 | 覆盖其余 50 个未改写技能的运行时映射、使用与同步指南 |
| Cursor 专属项 | `.cursor-plugin/`、`automations/benny/`、`skills/make-bot-ui/` | 删除 | 纯 Cursor 专属目录，在 `main` 分支移除 |

> **关键设计**：其余 **50 个技能正文**（含 24 个 `principle-*` 原则及大部分专项技能）保持上游原样，所有冲突只可能集中在上面明确列出的 10 个核心技能与 2 个 agent 文件内。

---

## 2. 从上游更新的标准流程（Windows 无锁双分支方式）

> **为什么使用 `--work-tree` 更新 `upstream`？**  
> 在 Windows 上，Antigravity 运行时会持续监听 `~/.gemini/config/plugins/pstack/skills/`。使用 `git --git-dir --work-tree` 在临时目录完成 `upstream` 分支提交，可彻底避开文件占用锁，不中断实时插件目录。

```powershell
# 1. 确保 main 分支工作区干净
$repo = "$env:USERPROFILE\.gemini\config\plugins\pstack"
git -C $repo status -sb

# 2. 临时拉取上游最新 pstack
$tmp = Join-Path $env:TEMP "cursor-plugins-sync"
if (Test-Path $tmp) { Remove-Item -Recurse -Force $tmp }
git clone --depth=1 --sparse https://github.com/cursor/plugins.git $tmp
git -C $tmp sparse-checkout set pstack
$upSrc = Join-Path $tmp "pstack"
$ver = (Get-Content (Join-Path $upSrc "plugin.json") -Raw | ConvertFrom-Json).version

# 3. 通过 --work-tree 将上游最新快照提交到 upstream 分支
git --git-dir="$repo\.git" --work-tree="$upSrc" checkout upstream
git --git-dir="$repo\.git" --work-tree="$upSrc" add -A
git --git-dir="$repo\.git" --work-tree="$upSrc" commit -m "chore(upstream): sync cursor/plugins pstack v$ver"

# 4. 切回 main 指针并合并上游变更
git -C $repo symbolic-ref HEAD refs/heads/main
git -C $repo reset --mixed main
git -C $repo merge upstream

# 5. 解决上述已改写文件的合并冲突（见第 3 节清单），清理临时目录并按需推送
Remove-Item -Recurse -Force $tmp
# git -C $repo push origin main upstream
```

---

## 3. 合并上游后的必查注意事项

每次 `git merge upstream` 完成后，务必按以下清单复核：

1. **`plugin.json`**：更新 `version` 为上游新版本号，保留 Antigravity 的 `logo` 和 `suggestedPrompts`，不要带回 `$schema`/`license`/`keywords`。
2. **2 个 subagent 文件（`agents/poteto-agent.md`、`agents/comment-sicko.md`）**：合入上游正文改进，但必须保留 `subagent: true`、`mainAgent: false`、`tools: [...]`，绝不带回 Cursor 的 `model: claude-opus-...` 或 `is_background: true`。
3. **10 个已原生化的核心技能**：合并上游新增的规则或 playbook 路由时，注意不要把 `~/.cursor/`、`claude-opus-5-5-*`、`AskQuestion`、`generalPurpose`、`cursor-team-kit` 重新混回正文。
4. **上游新增技能/目录检查**：运行 `git diff --stat upstream~1..upstream`，如果新增了纯 Cursor 专属技能（依赖 Cursor Automations / `api2.cursor.sh` / Bugbot），在 `main` 删除并在 `docs/harness/antigravity.md` 记录跳过规则。
5. **本地回归验证**：
   - 验证 `plugin.json` 可解析；
   - 验证 `pwsh -File skills/show-me-your-work/scripts/log.ps1` 可正常运行；
   - 用正则扫描 10 个核心技能确认无 `~/.cursor` 或 `claude-opus-5` 残留。
6. **`rules/pstack-models.md`**：该文件已 `.gitignore`，若上游新增或改名角色，重新跑一次 `/setup-pstack` 即可。
