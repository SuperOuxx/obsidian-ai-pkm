# Codex 概念对照表

这份表只对应 OpenAI Codex 官方文档里的三个原生概念：

- `AGENTS.md`
- `.codex/agents/*.toml`
- `.agents/skills/*/SKILL.md`

结论先说：

- `AGENTS.md` 不是 agent 定义文件。
- `.codex/agents/*.toml` 对应 Codex 的 `custom agents` / `subagents`。
- `.agents/skills/*/SKILL.md` 对应 Codex 的 `skills`。

## 对照表

| 维度 | `AGENTS.md` | `.codex/agents/*.toml` | `.agents/skills/*/SKILL.md` |
|---|---|---|---|
| 官方概念 | Project instructions | Custom agents / subagents | Skills |
| 作用 | 给 Codex 整个仓库或目录树提供持续生效的说明 | 定义一个可被调用的专门 agent | 定义一组可复用的工作流或能力包 |
| 是否是 agent 实体 | 否 | 是 | 否 |
| 官方主文档 | `Agents.md` guide | `Subagents` | `Skills` |
| 典型位置 | 仓库根或子目录中的 `AGENTS.md` | `.codex/agents/*.toml` 或 `~/.codex/agents/*.toml` | `.agents/skills/*/SKILL.md` 或 `~/.agents/skills/*/SKILL.md` |
| 生效范围 | 当前目录及其子目录 | 当前 Codex 会话中可调用的专用 agent | 当前 Codex 会话中可发现和使用的 skill |
| 文件格式 | Markdown | TOML | Markdown |
| 是否用于“定义角色” | 间接，是全局说明 | 直接，是 agent 定义 | 间接，是 skill 行为说明 |
| 是否适合放仓库约定 | 是 | 不适合，除非这些约定只属于某个 agent | 只适合放 workflow 级约定 |
| 是否可配置模型/沙箱/MCP | 否 | 是 | 不是主机制 |
| 是否会直接引用 skill | 不直接引用 | 可通过 `skills.config` 继承/覆盖 skill 可见性，但不是把 skill 当成 agent 主体 | 自身就是 skill |
| 在本仓库中的对应 | `vault-template/AGENTS.md` | `vault-template/.codex/agents/*.toml` | `vault-template/skills/*/SKILL.md`，安装后暴露为 `.agents/skills/*/SKILL.md` |

## 三者关系

### 1. `AGENTS.md`

适合放：

- 仓库目标
- 目录约定
- 编辑规则
- 工作方式
- 何时去读某个 skill

不适合放：

- 某个专门 agent 的模型配置
- subagent 的沙箱配置
- skill 的完整执行细节

在这个仓库里，它更像：

- Codex 进入 vault 后的根级说明书

## 2. `.codex/agents/*.toml`

这是 Codex 原生的 custom agent / subagent 定义。

每个文件至少要有：

- `name`
- `description`
- `developer_instructions`

还可以带常见配置项，例如：

- `model`
- `model_reasoning_effort`
- `sandbox_mode`
- `mcp_servers`
- `skills.config`

这说明它本质上是：

- 一个专门 agent 的会话配置

不是：

- 通用仓库说明
- skill 本身

### `.toml` 与 skills 的关系

`.toml` 不是直接 `import` 某个 `SKILL.md`。

更准确地说：

- agent 默认可以继承父会话的 skills 环境
- agent 也可以用 `skills.config` 覆盖某些 skill 的启用状态
- agent 的 `developer_instructions` 可以要求它在适当时机使用某个 skill

但官方没有把 `.codex/agents/*.toml` 定义成：

- `skill = "daily"`
- `skills = ["daily"]`
- “把 skill 文件当 agent 文件的一部分”

## 3. `.agents/skills/*/SKILL.md`

这是 Codex 原生 skills 的位置。

适合放：

- 可复用 workflow
- 分步骤操作说明
- 触发条件
- 产出模板
- 某类任务的稳定执行方法

不适合放：

- subagent 的模型或沙箱配置
- 全仓库持续生效的根级指令

在这个仓库里：

- skills 的单一事实来源是 `vault-template/skills/*/SKILL.md`
- 安装后的 vault 会通过 `.agents/skills` 暴露给 Codex
- `.claude/skills` 暴露给 Claude

## 本仓库建议映射

| 仓库需求 | 推荐放置位置 |
|---|---|
| vault 根级说明、编辑边界、目录规则 | `vault-template/AGENTS.md` |
| Codex 专门 agent，如 weekly reviewer / inbox processor | `vault-template/.codex/agents/*.toml` |
| daily / weekly / monthly / project 等共享工作流 | `vault-template/skills/*/SKILL.md` |

## 一句话区分

- `AGENTS.md`: 告诉 Codex“这个仓库怎么协作”
- `.codex/agents/*.toml`: 告诉 Codex“有哪些专门 agent 可以调用”
- `.agents/skills/*/SKILL.md`: 告诉 Codex“有哪些可复用 workflow 可以执行”

## 官方来源

- AGENTS.md guide: https://developers.openai.com/codex/guides/agents-md
- Subagents: https://developers.openai.com/codex/subagents
- Skills: https://developers.openai.com/codex/skills
- Config reference: https://developers.openai.com/codex/config-reference
