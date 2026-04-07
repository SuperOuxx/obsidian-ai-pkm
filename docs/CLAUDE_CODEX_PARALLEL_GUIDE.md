# Claude 与 Codex 并排使用手册

本手册说明如何在同一个 Obsidian vault 中同时使用 Claude Code 和 Codex。

适用范围：
- 已通过 `scripts/setup.sh` 或 `scripts\setup.bat` 安装的 vault
- 同时保留 `CLAUDE.md` 与 `AGENTS.md`
- 共享工作流定义来自 `skills/*/SKILL.md`

---

## 1. 总体原则

同一个 vault 下，两套入口并存：

- Claude 使用 `CLAUDE.md` 作为主上下文
- Codex 使用 `AGENTS.md` 作为主上下文
- 两者共享同一套 workflow 定义：`skills/*/SKILL.md`

安装后的目录关系：

```text
CLAUDE.md
AGENTS.md
skills/
.claude/skills   -> skills
.agents/skills   -> skills
.codex/skills    -> .agents/skills   # 迁移期兼容
```

结论：
- 工作流内容基本相同
- 触发方式不同
- Codex 额外有原生 `.codex/` 配置层

---

## 2. 两者怎么启动

### Claude

在 vault 根目录运行：

```bash
claude
```

常用方式：

```bash
claude code /onboard
claude code /daily
claude code /weekly
claude code /monthly
claude code /project
claude code /push
```

特点：
- 直接使用 slash skills
- 更接近“开箱即用”
- 这是当前项目的默认主路径

### Codex

在 vault 根目录运行：

```bash
codex
```

启动后第一条建议直接说：

```text
Read AGENTS.md first.
```

随后按 workflow 调用：

```text
Read AGENTS.md and run the onboarding workflow from .agents/skills/onboard/SKILL.md
Read AGENTS.md and run the daily workflow from .agents/skills/daily/SKILL.md
Read AGENTS.md and run the weekly review from .agents/skills/weekly/SKILL.md
Read Projects/MyProject/AGENTS.md and help me update the next actions
```

特点：
- 不直接使用 Claude 风格的 `/daily`
- 需要显式让它读 `AGENTS.md` 和对应 `SKILL.md`
- 更接近“指令式调度”

---

## 3. 常见任务对照表

| 场景 | Claude 用法 | Codex 用法 |
|------|-------------|------------|
| 首次上手 | `claude code /onboard` | `Read AGENTS.md and run the onboarding workflow from .agents/skills/onboard/SKILL.md` |
| 创建今日日志 | `claude code /daily` | `Read AGENTS.md and run the daily workflow from .agents/skills/daily/SKILL.md` |
| 周回顾 | `claude code /weekly` | `Read AGENTS.md and run the weekly review from .agents/skills/weekly/SKILL.md` |
| 月回顾 | `claude code /monthly` | `Read AGENTS.md and run the monthly review from .agents/skills/monthly/SKILL.md` |
| 项目管理 | `claude code /project` | `Read AGENTS.md and use .agents/skills/project/SKILL.md for this project` |
| 智能 review 路由 | `claude code /review` | `Read AGENTS.md and use .agents/skills/review/SKILL.md to choose the right review flow` |
| 迁移已有 vault | `claude code /adopt` | `Read AGENTS.md and run the adopt workflow from .agents/skills/adopt/SKILL.md` |
| 升级模板 | `claude code /upgrade` | `Read AGENTS.md and run the upgrade workflow from .agents/skills/upgrade/SKILL.md` |
| Git 保存/推送 | `claude code /push` | `Read AGENTS.md and run the push workflow from .agents/skills/push/SKILL.md` |

---

## 4. 目录和配置分别看哪里

### Claude 主要看这些

- `CLAUDE.md`
- `.claude/skills`
- `.claude/agents/*.md`
- `.claude/rules/*.md`
- `.claude/output-styles/*`
- `.claude/hooks/*`

### Codex 主要看这些

- `AGENTS.md`
- `.agents/skills`
- `.codex/config.toml`
- `.codex/hooks.json`
- `.codex/agents/*.toml`
- `.codex/rules/*.rules`

一句话区分：
- Claude：上下文 + slash skills
- Codex：上下文 + native config/hooks/subagents/rules

---

## 5. 实际使用上的主要区别

### 5.1 入口不同

- Claude 直接 `/daily`
- Codex 需要显式读 `AGENTS.md` 再执行 skill

如果你想要最省操作：
- 选 Claude

如果你想更明确控制“这一步按哪个 skill 跑”：
- 选 Codex

### 5.2 配置方式不同

Claude 更偏向：
- `CLAUDE.md`
- `.claude/*` 目录约定

Codex 更偏向：
- `.codex/config.toml`
- `.codex/hooks.json`
- `.codex/agents/*.toml`
- `.codex/rules/*.rules`
- `AGENTS.md`

### 5.3 技能发现方式不同

Claude：
- 通过 `/daily` 这样的技能入口触发

Codex：
- 通过 `AGENTS.md` 明确告诉它去读 `.agents/skills/<name>/SKILL.md`

说明：
- 当前仓库中 `.codex/skills` 只是迁移期兼容路径
- Codex 主路径应视为 `.agents/skills`

### 5.4 Windows 表现不同

Claude：
- 当前项目中仍是更完整的主路径

Codex：
- 原生 Windows session 不运行 hooks
- 即使 `.codex/hooks.json` 已配置，native Windows Codex 也不会执行 hooks

这意味着：
- 如果你在 Windows 原生终端下使用，Claude 体验通常更完整
- 如果你在 Linux 或 WSL 下使用 Codex，原生 `.codex` 能力更值得用起来

---

## 6. 推荐使用方式

### 模式 A：Claude 主用，Codex 补充

适合：
- 想最省操作
- 日常主要跑 `/daily`、`/weekly`
- 在 Windows 原生环境工作

建议：
- 日常规划与回顾用 Claude
- 需要更严格的 agent/rules/config 控制时再切到 Codex

### 模式 B：Codex 主用，Claude 兜底

适合：
- 你更习惯显式指令
- 想使用 `.codex/config.toml`、rules、subagents
- 在 Linux/WSL 里工作

建议：
- 所有工作先从 `Read AGENTS.md first.` 开始
- 需要更快触发固定流程时，再临时切回 Claude 的 slash skills

### 模式 C：同一个 vault 分工使用

推荐分工：
- Claude：`/daily`、`/weekly`、`/monthly`
- Codex：复杂整理、批量修改、带规则约束的操作、显式多步骤 workflow

---

## 7. 推荐开场模板

### Claude 开场

```text
/onboard
```

或

```text
/daily
```

### Codex 开场

```text
Read AGENTS.md first.
Then read .agents/skills/daily/SKILL.md and run the daily workflow.
```

### Codex 进入项目上下文

```text
Read AGENTS.md first.
Then read Projects/MyProject/AGENTS.md.
Then help me update next actions for this project.
```

---

## 8. 如何避免两套上下文打架

请遵守这几个规则：

- 根目录同时保留 `CLAUDE.md` 和 `AGENTS.md`
- 项目目录如果有 AI 上下文，也同时保留两份并保持一致
- 共享 workflow 只维护一份：`skills/*/SKILL.md`
- 不要把 Claude 和 Codex 各维护一套不同的业务流程

建议：
- 修改工作流时，先改 `skills/*/SKILL.md`
- 修改 agent 使用说明时，再同步更新 `CLAUDE.md` 和 `AGENTS.md`

---

## 9. 平台建议

### Windows 原生

建议优先：
- Claude

原因：
- 当前项目把 Claude 作为更成熟的主路径
- Codex hooks 在 native Windows session 下不执行

### WSL / Linux / macOS

建议：
- Claude 和 Codex 都可以用
- 如果你想用 Codex hooks、rules、subagents，优先在非 Windows 原生环境运行 Codex

---

## 10. 最短决策版

如果你只想记住最少内容：

- 想快：用 Claude，直接 `/daily`
- 想可控：用 Codex，先 `Read AGENTS.md first.`
- Claude 和 Codex 共用同一套 workflow，本质差别在触发方式和原生配置层
- Codex 主 skills 路径是 `.agents/skills`
- Windows 原生下，Codex hooks 不工作

---

## 11. 示例工作流

### 示例 1：早晨规划

Claude：

```text
/daily
```

Codex：

```text
Read AGENTS.md first.
Read .agents/skills/daily/SKILL.md and run the daily workflow.
```

### 示例 2：周回顾

Claude：

```text
/weekly
```

Codex：

```text
Read AGENTS.md first.
Read .agents/skills/weekly/SKILL.md and run the weekly review workflow.
```

### 示例 3：管理某个项目

Claude：

```text
/project
```

Codex：

```text
Read AGENTS.md first.
Read Projects/Example Project/AGENTS.md.
Read .agents/skills/project/SKILL.md and use that workflow for this project.
```

---

## 12. 当前仓库的现实边界

按当前实现，以下判断最准确：

- Claude 仍然是本项目的默认原生体验
- Codex 已具备可用的原生化结构
- 两者已能在同一个 vault 中协作
- 公开文档中仍有少量旧 `.codex/skills` 文案残留，但实际实现应以 `.agents/skills` 为准

如果文档和目录不一致，优先相信以下事实：

1. Claude 入口：`CLAUDE.md` + `.claude/skills`
2. Codex 入口：`AGENTS.md` + `.agents/skills`
3. Codex 原生配置：`.codex/config.toml`、`.codex/hooks.json`、`.codex/agents/*.toml`、`.codex/rules/*.rules`
