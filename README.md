# Agent Delivery Playbook

简体中文 · [English](README.en.md)

Agent Delivery Playbook 是一组供 AI 编程工具使用的 Skill，覆盖需求澄清、工程设计、开发、代码审查、独立测试和发布。可以单独处理一项任务，也可以让同一主 Agent 协调整个需求的交付。

[架构](#架构与设计思路) · [选择 Skill](#选择入口) · [让 Agent 安装](#让本地-agent-安装) · [安装命令](#安装命令) · [交付流程](#从需求到验收) · [跨会话接续](#需求记录与跨会话恢复) · [执行者](#执行者与会话) · [工程规范](#配置通用工程规范) · [更新](#更新)

## 架构与设计思路

```mermaid
flowchart TB
    U["用户"] <-->|"决策与验收"| L["主 Agent"]
    S["Skill 与交接契约"] --> L
    C["执行者配置与工程规范"] --> L
    L <-->|"版本与证据"| P["目标项目文档"]
    L <-->|"任务与结果"| H["宿主工具"]
    H --> A["内置子 Agent"]
    H --> B["本地 Agent CLI"]
```

- **分开决策、实现和验证。** 用户确认需求、设计与用例，授权实施并最终验收。主 Agent 亲自审查变更、核验证据。开发与测试使用独立会话，测试依据已确认的预期判断结果。
- **用项目文档交接。** 需求入口关联确认范围、设计、用例和执行证据。切换会话后可以核对版本，从未完成的步骤继续。
- **让工作流独立于工具和技术栈。** Skill 定义交付流程，主 Agent 可调用内置子 Agent 或本地 CLI，按需读取团队规范。无需常驻调度服务或个人规范库。

| 组件 | 负责什么 | 在哪里维护 |
|---|---|---|
| 工作流 | 阶段、角色、交接内容、验证条件 | 随版本分发的 SKILL.md 和 references/ |
| 执行者配置 | 候选工具、模型、角色首选与备用、进度间隔 | [内置配置](skills/delivery-workflow/agents.yaml)、用户配置、项目配置 |
| 工程规范 | 语言、数据库、测试工具、发布习惯等技术选择 | 项目或团队维护的文档，可补充个人默认值 |
| 需求记录 | 已确认的版本、未决事项、实际结果和下一步 | 目标项目的需求入口和总索引 |

宿主工具提供会话、权限和可用模型。需求分析和工程交付默认由同一主 Agent 接续，切换 Skill 不会自动创建子 Agent。宿主无法提供独立执行者时，主 Agent 说明限制，取得用户同意后才能调整分工。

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

把下面的请求发给本地编程工具即可。默认安装最新正式版。需要开发版时，在请求中附上“使用 develop 通道”，仓库地址保持不变。

> 请按 https://github.com/yinghuzhu/agent-delivery-playbook 的 README 为当前编程工具安装并配置 Agent Delivery Playbook。保留已有配置，验证安装结果，并列出还需要我决定的选项。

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

适用于 macOS、Linux 或 Windows 的 WSL / Git Bash。[安装器](scripts/install.sh)默认将源码克隆到 `${XDG_DATA_HOME:-$HOME/.local/share}/agent-delivery-playbook` 并链接完整 Skill 目录。请保留源码所在位置。

**最新正式版**　引导脚本选取最新的带注释 `YYYYMMDDNN` 标签，安装清单以该版本为准。例如 `2026121201` 只安装五个 Skill，尚未包含 `requirements-analysis`。

```sh
bootstrap=$(mktemp) &&
curl -fsSL https://raw.githubusercontent.com/yinghuzhu/agent-delivery-playbook/main/scripts/bootstrap.sh -o "$bootstrap" &&
sh "$bootstrap" install --agent shared
```

**开发通道**　使用 `develop` 分支的安装器获取本文列出的六个 Skill。

```sh
installer=$(mktemp) &&
curl -fsSL https://raw.githubusercontent.com/yinghuzhu/agent-delivery-playbook/develop/scripts/install.sh -o "$installer" &&
sh "$installer" install --ref develop --agent shared
```

**复用已有源码**　在选定版本的仓库根执行，直接链接该工作副本。更新后需要补建入口时也可使用。手动克隆的仓库由用户自行维护版本。

```sh
sh scripts/install.sh install --source "$PWD" --agent shared
```


仓库根 AGENTS.md 仅用于维护本仓库。安装器不修改宿主规则。单独复制 Skill 时保留整个目录。仅有 requirements-analysis 时仍可整理需求，完整工程交付需要 delivery-workflow。

## 开始使用

在目标项目打开新会话，确认工具能发现所需的 Skill。若未自动发现，可明确指定已安装目录中的 SKILL.md。以下是两个独立的请求示例。

> 使用 requirements-analysis 梳理订单取消规则。先查已有需求文档，列出需要我决定的问题。本轮只讨论，不写文件。

> 使用 delivery-workflow 接续已确认的订单取消需求。核对现有实现，编写详细设计和测试用例，交我确认后再安排开发。

如需验证配置，可以让 Agent 只读列出实际加载的 SKILL.md 路径、开发与测试首选、适用规范及其来源，标记尚未核实的模型权限。

## 从需求到验收

1. **需求分析。** [requirements-analysis](skills/requirements-analysis/SKILL.md) 结合用户陈述、历史文档和变更关系，记录业务规则（BR）、验收场景（AC）、排除项和待决策项。此阶段不查源码或数据库。业务选择确实依赖未知实现时，交工程阶段限定范围核实。需求由用户确认。
2. **设计与用例。** [delivery-workflow](skills/delivery-workflow/SKILL.md) 核对源码、调用方、数据、配置和版本，标明复用与变更范围。主 Agent 整理同一版本的设计和唯一权威用例。可选的独立设计审查在草稿完成后、最终确认前运行。
3. **确认和派工。** 分别核对需求确认、同版设计与用例确认、实施授权。一次指令可以明确覆盖多项。已有确认继续有效时无需重问。首次开发派工前确定开发和测试执行者及其权限。
4. **实现与复验。** 开发 Agent 交回变更和自测证据，主 Agent 审查实际差异。独立测试按确认用例执行。明确缺陷按下图处理，业务歧义或新增需求交用户裁决，其他不受影响的工作继续。
5. **验收和发布。** 必跑项有实际结果、必修问题已复验关闭、例外已获裁决后，主 Agent 提交人工验收。Git、部署和对外发送各自核对授权。已部署的版本仍需核实目标环境中的实际行为。

```mermaid
flowchart TD
    D["开发会话：实现与自测"] --> R{"主 Agent 审查变更"}
    R -->|"需要修复"| D
    R -->|"通过"| T["独立测试会话：执行确认用例"]
    T --> V{"主 Agent 核验证据"}
    V -->|"确认缺陷"| D
    V -->|"缺少证据"| T
    V -->|"必跑项满足交付条件"| U["待用户验收"]
```

**代码审查与设计审查不同。** 开发后的代码审查由主 Agent 亲自完成。设计审查默认关闭，适用于跨域改造、复杂迁移等高返工风险任务。启用后由独立会话只读审查，主 Agent 核实意见并修订。影响契约或安全的阻断问题需要独立复查。

### 交接示例

以“只有订单所有者可以取消待支付订单”为例，下面展示一个拒绝场景从需求到验证的对应关系。

| 记录 | 内容 |
|---|---|
| BR-01 / AC-02 | 其他用户尝试取消时拒绝操作，订单仍为待支付 |
| 设计 D-03 | 服务端先校验归属，拒绝时返回 HTTP 403，不写订单状态或取消事件 |
| 用例 TC-07 | 用账号 B 请求取消账号 A 的待支付订单，核对响应、操作前后状态和取消事件数量 |
| 测试报告 | 记录受测版本、账号角色、脱敏请求、状态对比和事件查询证据。没有执行时标记未执行 |

开发与测试拿到同一版契约。主 Agent 按修改点、行为传播路径和必要测试层级确定必跑项，包含原失败及受影响的旧用例。修复后重测原失败和新增影响。页面流程通过真实浏览器验证，业务数据按需核对接口、持久化和关联汇总。详见[交接契约](skills/delivery-workflow/references/handoff-contracts.md)和[业务验收](skills/acceptance-qa/SKILL.md)。

## 需求记录与跨会话恢复

优先沿用项目文档布局。以下为获准建档后一个完整需求的默认结构，日期取首次建档日。按阶段创建实际需要的文件。

```text
docs/requirements/
├── README.md
└── 2026-10-30-order-cancellation/
    ├── README.md
    ├── requirements.md
    ├── design.md
    └── test-cases.md
```

总索引用于查找需求。单项 README.md 记录权威状态，分别列出阶段、阻塞、确认与授权、各仓库版本、环境验证和业务生效范围。用例与执行结果分开，报告、运行说明、图表和迁移文件按需关联。阶段或证据变化时由主 Agent 同步入口和索引，只有只读权限时列出待同步项。详见[需求状态规范](skills/delivery-workflow/references/requirement-status.md)。

**恢复会话**时先读单项入口和必要契约，核对确认范围、基线变化、未完成项、旧执行状态及副作用。只重查受变化影响的内容。宿主无法支持嵌套调度时，可按文档顺序接续。

**拆分大型需求**时按业务能力、数据归属、依赖和独立验收价值划分，由用户确认边界和顺序。例如订单、支付和履约可以各自建档，整体协调者维护共享契约、版本、依赖和集成验收。并行前检查共享文件、数据和环境冲突。公共契约变化时逐项核实接收及复验，最后使用实际制品验证完整链路。

## 执行者与会话

主 Agent 按当前明确指令、项目根 `agent-playbook.yaml`、个人 `${XDG_CONFIG_HOME:-$HOME/.config}/agent-playbook/agents.yaml`、内置配置的优先级确定有效值。Agent 读取这些配置，安装脚本只在个人配置缺失时创建初始文件。

| 配置 | 含义 |
|---|---|
| `agents` | 按 ID 合并内置和 CLI 候选。CLI 的 command 是命令名或路径，不含 shell 参数 |
| `selection.development`、`selection.testing` | 分别选择开发和测试执行者。允许同一工具或模型，使用独立会话 |
| `delivery.design_review.enabled` | 布尔值，默认 `false`。开启后通过 `selection.review` 选择审查者 |
| `selection.search`、`selection.review` | [研究草案](skills/evidence-research/SKILL.md)使用的调查与复核选择。设计审查复用 review 配置，单独核对会话、材料、权限和预算 |
| `progress.interval_minutes` | 运行中子任务的最长汇报间隔，默认 10 分钟。受宿主恢复和通知能力限制 |

按[内置配置](skills/delivery-workflow/agents.yaml)或用户新增的候选 ID 为各角色选择执行者。`primary` 为首选，`fallback` 为有序备用。省略字段继承下层，显式 `null` 清除首选，空列表清除备用。未选择时由用户指定或授权在限定范围内自动选择。旧个人配置缺少研究角色时不影响开发和测试。

- **派工前**核对候选能力、权限和实际可用性。本地 CLI 可能调用远程服务。工具已安装不代表模型有权限，默认用首个已授权任务验证。
- **交接时**提供工作目录、确认版本、基线、允许操作、适用规范、必跑项与回传证据。独立会话可能读不到主会话历史或个人目录，必要时提供有权共享的脱敏摘录。
- **切换时**先确认原执行已停止，核对文件、数据副作用及部分结果，再按已选备用交接剩余任务。状态未知时避免重复写入。业务缺陷进入修复流程。

配置格式及异常处理见[执行者选择规则](skills/delivery-workflow/references/agent-selection.md)。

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

指向个人目录的链接请勿提交。仅需个人默认规范时可以省略软链接。

### 如何选择工程规范

主 Agent 逐仓库、逐模块判断适用范围。对同一事项，先查本次明确指定的来源，再查项目指引、项目根配置中的 `standards`、项目根 `standards/`，最后查个人默认入口。项目没有适用约定时才补充个人技术偏好。授权、隐私和独立验证要求始终有效。

例如，项目要求每次数据库集成测试创建临时 schema，个人习惯使用 Testcontainers。测试任务单应交接项目要求、版本和清理证据。没有外部规范时，内置流程仍要求隔离与验证，具体工具按项目条件选择。

- 按配置文件位置解析相对路径，文档内部引用以实际文件所在目录为准。入口可以是文件、目录或软链接。
- 直接检查入口和真实路径，避免文件搜索遗漏软链接。同一来源只读一次。目录有索引时按索引选读，否则先看相关文件名和标题。
- 默认入口不存在时继续。明确指定的入口失效，或冲突无法裁决时，列出来源与影响，仅暂停依赖部分。

详见[完整发现规则](skills/delivery-workflow/references/standards-discovery.md)。

## 更新

通过正式或开发通道按默认路径安装后，运行以下命令。自定义克隆位置请使用该目录下的脚本并传入 `--checkout`。

```sh
sh "${XDG_DATA_HOME:-$HOME/.local/share}/agent-delivery-playbook/scripts/install.sh" update
```

更新后重新加载 Skill。

### 版本通道与入口维护

| 安装方式 | 更新行为 |
|---|---|
| [正式版引导](scripts/bootstrap.sh) | 从最新带注释的十位数字标签获取安装器。无正式标签时停止。更新只前进到历史兼容的更新标签 |
| 使用本版安装器并指定 `--ref develop` | 跟随 develop，仅允许快进 |
| `--ref` 指定标签或提交 | 固定版本，自动更新关闭 |
| `--source` 指向已有源码 | 复用目录，不更改其版本管理方式 |

更新遇到本地改动、历史分叉时停止。已有链接随源码更新，新增 Skill 需要补建链接。将 CHECKOUT 设为已更新的源码根目录绝对路径，DEST 设为原 Skill 目录绝对路径，执行以下命令。先确认这两个目录属于同一安装。

```sh
sh "${CHECKOUT:?}/scripts/install.sh" install --source "$CHECKOUT" --dest "${DEST:?}"
```

存在多个版本时核对实际加载的 SKILL.md 路径、源码提交和引用资源，重新加载或打开新会话。仓库根执行 `sh tests/requirements-delivery.sh` 可验证安装、冲突和资源完整性。另按[行为用例](tests/standards.md)检查实际选择。研究草案不在默认清单，详见[研究审查记录](docs/skill-reviews/2026-11-06-evidence-research/review-report.md)。

本仓库日常开发使用 `develop`，验证后合入 `main`。正式发布在已验证提交上创建带注释的 `YYYYMMDDNN` 标签。创建、推送须明确授权，已发布标签不移动或覆盖。记录标签、提交、变更与验证结果。
