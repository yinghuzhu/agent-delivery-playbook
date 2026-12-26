# Agent Delivery Playbook

简体中文 · [English](README.en.md) · [架构与工作流程](docs/architecture.md)

Agent Delivery Playbook 是一组供 AI 编程工具使用的 Skill，覆盖需求澄清、工程设计、开发、代码审查、独立测试和发布。可以单独处理一项任务，也可以让同一主 Agent 协调整个需求的交付。

## 设计思路

- **分开决策、实现和验证。** 用户确认需求、设计与用例，授权实施并最终验收。主 Agent 亲自审查变更、核验证据。开发与测试使用独立会话，测试依据已确认的预期判断结果。
- **用项目文档交接。** 需求入口关联确认范围、设计、用例和执行证据。切换会话后可以核对版本，从未完成的步骤继续。
- **让工作流独立于工具和技术栈。** Skill 定义交付流程，主 Agent 可调用内置子 Agent 或本地 CLI，按需读取团队规范。无需常驻调度服务或个人规范库。

## 选择入口

| 要完成的任务 | Skill | 主要产出 |
|---|---|---|
| 梳理业务需求、确认边界 | [requirements-analysis](skills/requirements-analysis/SKILL.md) | 业务规则、验收场景、待确认事项 |
| 从已确认需求开始或接续交付 | [delivery-workflow](skills/delivery-workflow/SKILL.md) | 同版设计与用例、开发变更、审查与测试证据 |
| 验证业务行为和关联数据 | [acceptance-qa](skills/acceptance-qa/SKILL.md) | 逐项结果、缺陷与复验证据 |
| 记录已发现的问题 | [bug-record](skills/bug-record/SKILL.md) | 带稳定编号、复现步骤和证据的缺陷记录 |
| 排查故障原因 | [root-cause-investigation](skills/root-cause-investigation/SKILL.md) | 根因、触发条件及尚未核实的环节 |
| 准备或执行获授权的发布 | [release-delivery](skills/release-delivery/SKILL.md) | 制品与迁移清单、验证结果、回退步骤 |

小修或只读调查可以只用对应的 Skill。提交、推送、部署和对外发送分别核对授权。

## 让本地 Agent 安装

把下面的请求发给本地编程工具即可安装开发版。如需最新正式版，把链接换成[仓库根地址](https://github.com/yinghuzhu/agent-delivery-playbook)，并指定“安装最新正式版”。

> 请按 https://github.com/yinghuzhu/agent-delivery-playbook/tree/develop 的 README 为当前编程工具安装并配置开发版。保留已有配置，验证安装结果，告诉我还有哪些选项待确定。

**本地 Agent 执行步骤**

1. **识别目标。** 仅收到 URL 时先查看项目，明确安装意图后再写入。按用户指定的版本和宿主操作。检查 Git、POSIX shell、符号链接支持及在线安装所需的 curl，核对已有 Skill 链接和源码目录。
2. **选择目录。** 按下表替换安装命令中的 `--agent shared`。先解析共享软链接，避免重复安装。无法确定宿主目录时再询问。
3. **选择一种安装方式。** 未指定版本时默认正式版。若该版本缺少用户要求的 Skill，说明差异，确认通道后再安装。首次安装按下方通道读取对应脚本并执行。已有源码时核对远程、版本与本地差异，匹配则复用。遇到冲突保留原入口，未经授权不切换通道或升级旧版。
4. **按已知选择配置。** 安装器会创建缺失的个人配置。保留已有字段，按下文应用用户指定的执行者及规范路径。未知模型留待派工前选择。不要写入凭据、覆盖 AGENTS.md 或虚构团队规范库。
5. **验证并反馈。** 对照所用安装脚本的 `names` 清单，逐项核对链接、SKILL.md、引用资源及个人配置。汇报通道、提交、安装位置、可用入口、保留项和待定项。区分文件检查与新会话实际发现结果。安装本身不授权付费探测或项目修改。

| 宿主 | 安装选项 | 目标目录 |
|---|---|---|
| Codex | `--agent codex` | `${CODEX_HOME:-$HOME/.codex}/skills` |
| Claude Code | `--agent claude` | `~/.claude/skills` |
| 支持共享目录的工具 | `--agent shared` | `~/.agents/skills` |
| 其他工具 | `--dest "$DEST"` | 先将 `DEST` 设为宿主实际读取的 Skill 目录绝对路径 |

## 安装命令

适用于 macOS、Linux 或 Windows 的 WSL / Git Bash。安装器默认将源码克隆到 `${XDG_DATA_HOME:-$HOME/.local/share}/agent-delivery-playbook` 并链接完整 Skill 目录。请保留源码所在位置。

**最新正式版**　引导脚本选取最新的带注释 `YYYYMMDDNN` 标签，安装清单以该版本为准。例如 `2026121201` 只安装五个 Skill，尚未包含 `requirements-analysis`。

```sh
bootstrap=$(mktemp) &&
curl -fsSL https://raw.githubusercontent.com/yinghuzhu/agent-delivery-playbook/main/scripts/bootstrap.sh -o "$bootstrap" &&
sh "$bootstrap" install --agent shared
```

**开发通道**　使用 `develop` 分支的安装器获取上表中的六个 Skill。

```sh
installer=$(mktemp) &&
curl -fsSL https://raw.githubusercontent.com/yinghuzhu/agent-delivery-playbook/develop/scripts/install.sh -o "$installer" &&
sh "$installer" install --ref develop --agent shared
```

**复用已有源码**　在选定版本的仓库根执行，直接链接该工作副本。更新后需要补建入口时也可使用。手动克隆的仓库由用户自行维护版本。

```sh
sh scripts/install.sh install --source "$PWD" --agent shared
```

## 开始使用

在目标项目打开新会话，确认工具能发现所需的 Skill。若未自动发现，可明确指定已安装目录中的 SKILL.md。以下是两个独立的请求示例。

> 使用 requirements-analysis 梳理订单取消规则。先查已有需求文档，列出需要我决定的问题。本轮只讨论，不写文件。

> 使用 delivery-workflow 接续已确认的订单取消需求。核对现有实现，编写详细设计和测试用例，交我确认后再安排开发。

如需验证配置，可以让 Agent 只读列出实际加载的 SKILL.md 路径、开发与测试首选、适用规范及其来源，标记尚未核实的模型权限。详见[架构文档](docs/architecture.md)。

## 配置执行者

- **执行者**　个人配置位于 `${XDG_CONFIG_HOME:-$HOME/.config}/agent-playbook/agents.yaml`。项目根的 `agent-playbook.yaml` 可覆盖个人选择。按 [agents.yaml](skills/delivery-workflow/agents.yaml) 中的候选 ID 分别配置 `selection.development` 和 `selection.testing`。每个角色用 `primary` 指定首选，用 `fallback` 列出有序备用。未指定时可在派工前交互选择。详见[配置示例](skills/delivery-workflow/references/agent-selection.md)。
- **设计审查**　`delivery.design_review.enabled` 默认关闭。启用后复用 `selection.review` 选择独立审查者。开发后的主 Agent 代码审查始终保留。

## 配置通用工程规范

交付流程随 Skill 提供。团队可以按需补充语言、数据库、中间件、测试等约定。**同一套规范选一个入口即可。**

| 使用场景 | 配置方式 |
|---|---|
| 项目已有规范指引 | 在项目 AGENTS.md 中直接引用文件或目录。需要 Skill 路由时可合并[示例片段](templates/AGENTS.example.md)。 |
| 团队在仓库内维护规范 | 放在项目根 `standards/`，或用下方 YAML 指向已有位置。 |
| 个人跨项目复用 | 放在 `${XDG_CONFIG_HOME:-$HOME/.config}/agent-playbook/standards/`，项目没有对应约定时自动选用。 |

例如，团队规范已有目录 `docs/engineering/`，在项目根 `agent-playbook.yaml` 增加一个顶层字段即可。

```yaml
standards: docs/engineering
```

相对路径从配置文件所在目录解析。入口支持单文件、目录或软链接。可以用 README.md 说明任务与文件的对应关系，例如改表时读 `database.md`。索引、分类和文件名均可自定，Agent 按任务选读相关内容。

**可选的本机软链接**　若希望项目明确采用个人规范库，可在项目根执行以下命令。示例适用于 macOS 或 Linux，假定使用默认配置目录、个人规范库已存在，且项目根尚无 `standards` 入口。

```sh
test -d "$HOME/.config/agent-playbook/standards" &&
test ! -e standards && test ! -L standards &&
ln -s "$HOME/.config/agent-playbook/standards" standards
```

指向个人目录的链接请勿提交。仅需个人默认规范时可以省略软链接。同一事项优先采用项目约定，显式指定的入口失效时只暂停依赖项。详见[规范选择与优先级](docs/architecture.md#如何选择工程规范)。

## 更新

通过正式或开发通道按默认路径安装后，运行以下命令。自定义克隆位置请使用该目录下的脚本并传入 `--checkout`。

```sh
sh "${XDG_DATA_HOME:-$HOME/.local/share}/agent-delivery-playbook/scripts/install.sh" update
```

更新后重新加载 Skill。旧安装新增入口、固定版本及多版本检查见[安装与版本管理](docs/architecture.md#安装与版本管理)。
