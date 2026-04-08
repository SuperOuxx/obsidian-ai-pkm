---
name: project
description: Create, track, and archive projects linked to goals. The bridge between goals and daily tasks. Use for project creation, status dashboards, and archiving completed work.
allowed-tools: Read, Write, Edit, Glob, Grep, Bash, TaskCreate, TaskUpdate, TaskList, TaskGet
user-invocable: true
---

# Project Skill

Create, track, and archive projects that bridge the gap between goals and daily tasks.

## Usage

```
/project              # Interactive: create new project or view status
/project new          # Create a new project
/project status       # Dashboard of all active projects
/project archive <name>  # Archive a completed project
```

### Environment Context Protocol

Identify the current environment:
1. **Detection**:
   - If tool is 'claude': `PRIMARY_CONTEXT = "CLAUDE.md"`
   - If tool is 'codex': `PRIMARY_CONTEXT = "AGENTS.md"`
2. **Read Priority**:
   - Prefer `PRIMARY_CONTEXT`. Fall back to the other if missing.
3. **Glob Patterns**:
   - Use `Projects/*/{CLAUDE,AGENTS}.md` to scan projects.

## Commands

### `/project` or `/project new`

Creates a new project folder with the appropriate context file (`PRIMARY_CONTEXT`), interactively linked to a goal.

**Steps:**
1. Read `Goals/1. Yearly Goals.md` to list available goals
2. Ask user which goal this project supports (or "none" for standalone)
3. Ask for project name
4. Create `Projects/<ProjectName>/${PRIMARY_CONTEXT}` (and optionally the other context file for cross-agent compatibility) with structure below
5. If linked to a goal, add `[[Projects/<ProjectName>]]` reference in the yearly goals file

**项目上下文模板：**
```markdown
# 项目：<名称>

## 概览
[简要描述此项目实现的成果]

## 目标链接
支撑目标：[[1. Yearly Goals#<目标名称>]]

## 状态
- **阶段：** 规划中 | 活跃 | 评审 | 已完成
- **进度：** 0%
- **启动日期：** <日期>
- **目标日期：** <日期>

## 关键决策
- [决策 1] - [日期] - [依据/理由]

## 后续行动
- [ ] [第一个具体的行动步骤]
- [ ] [第二个步骤]

## 备注
[运行中的更新日志、阻碍因素、学习心得]
```

### `/project status`

扫描所有 `Projects/*/{CLAUDE,AGENTS}.md` 文件并显示仪表盘。

**步骤：**
1. 全局匹配 `Projects/*/{CLAUDE,AGENTS}.md`
2. 读取每个文件（若同一目录下两个都存在，按 `PRIMARY_CONTEXT` 优先），提取：名称、状态/阶段、进度%、目标链接、后续行动
3. 显示仪表盘表格

**输出格式：**
```markdown
## 项目仪表盘

| 项目 | 阶段 | 进度 | 目标 | 下一步行动 |
|---------|-------|----------|------|-------------|
| 项目 A | 活跃 | 60% | [[目标 1]] | 评审 PR |
| 项目 B | 规划中 | 10% | [[目标 3]] | 起草规范 |

### 摘要
- 活跃项目：N
- 总进度 (加权)：X%
- 无目标链接的项目：[列表]
- 停滞项目 (14天以上未更新)：[列表]
```

### `/project archive <name>`

Moves a completed project to the archives.

**Steps:**
1. Verify `Projects/<name>/` exists
2. Confirm with user before archiving
3. Update project CLAUDE.md status to "Complete" and progress to 100%
4. Move folder: `mv Projects/<name> Archives/Projects/<name>`
5. Create `Archives/Projects/` directory if it doesn't exist
6. Update any goal references to note completion
7. Report what was archived

## Project Naming Conventions

- Use PascalCase for folder names: `Projects/LearnSpanish/`
- Keep names concise but descriptive
- Avoid special characters

## Cascade Integration

Projects are the critical middle layer:

```
Goals/1. Yearly Goals.md     <- "What I want to achieve"
    |
    v
Projects/*/CLAUDE.md         <- "How I'll achieve it" (THIS SKILL)
    |
    v
Daily Notes/*.md             <- "What I'm doing today"
```

When creating tasks in daily notes, reference the project:
```markdown
- [ ] Draft API spec — [[Projects/MyApp/CLAUDE.md|MyApp]]
```

## Task-Based Progress Tracking

### New Project Tasks
```
TaskCreate:
  subject: "Read yearly goals"
  description: "Load goals for project linking"
  activeForm: "Reading yearly goals..."

TaskCreate:
  subject: "Create project structure"
  description: "Create folder and context file for new project"
  activeForm: "Creating project structure..."

TaskCreate:
  subject: "Link project to goal"
  description: "Add project reference to yearly goals file"
  activeForm: "Linking project to goal..."
```

### Status Dashboard Tasks
```
TaskCreate:
  subject: "Scan project files"
  description: "Glob and read all Projects/*/{CLAUDE,AGENTS}.md files"
  activeForm: "Scanning project files..."

TaskCreate:
  subject: "Generate dashboard"
  description: "Compile status dashboard from project data"
  activeForm: "Generating project dashboard..."
```

Mark each task `in_progress` when starting, `completed` when done.

## Integration

Works with:
- `/daily` - Surface project next-actions in morning routine
- `/weekly` - Project status in weekly review
- `/goal-tracking` - Project progress feeds goal calculations
- `/onboard` - Discover and load project context
- `/push` - Commit project changes
