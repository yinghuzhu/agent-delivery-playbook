# 实施计划与交接清单 v1.1

送审稿，未实施。文件路径除明确注明外相对仓库根。业务依据为[需求](requirements.md)，执行契约见[设计](design.md)、[状态表](status.md)、[规则拟稿](agents-draft.md)。用例编号均对应[本版唯一用例](test-cases.md)。

## 当前基线及适用范围

2026-12-24 核对 develop，HEAD `1e5722674d818999b83b10bd9e5d212bb983cf48`。开始前只有 `docs/requirements/2026-11-06-daily-update-check/` 下 design.md 与 test-cases.md 两份未跟踪历史文档，无已暂存变化。本稿新增总索引与本需求目录，未改旧文件。旧条目仅注明本地相对位置，不引入依赖未跟踪文件的链接。

核对仓库文件、当前全局规则及可读取的安装副本。安装版 SKILL.md 和 handoff-contracts.md 与仓库相同，agent-selection.md 的配置示例存在差异，实施以复核后的仓库为准。未核实远程分支、已发布版本、其他项目的覆盖规则、各提供商模型权限或真实部署环境。本任务不需要生产连接或业务数据库。若基线变化，先复核影响项。

## 逐项变更

| 项目及目标 | 现状与依据 | 处理及调用方影响 | 用例 |
|---|---|---|---|
| I1 文档优先的需求分析 | [现有阶段表](../../../skills/delivery-workflow/SKILL.md#L64)将需求和现状放在首阶段。检查 skills 目录、安装名单、路由及交接契约，未见独立的人工业务确认入口。evidence-research 以调查取证为目标 | 新增 skills/requirements-analysis/SKILL.md 和 references/requirements-template.md。按设计第 1 节实现检索、澄清、人工确认、独立和连续入口。已有项目认可等价文件。模板自含最小交接字段，不依赖安装其他 Skill 才能讨论 | RA01–05 |
| I2 工程接收和证据复用 | [delivery-workflow](../../../skills/delivery-workflow/SKILL.md#L77) 要求按真实实现核对计划。[交接契约](../../../skills/delivery-workflow/references/handoff-contracts.md)有设计确认基线和角色任务单 | 修改启动、阶段、交接和回退说明。增加 BR、AC、需求确认、技术待核实项和复用来源。保留逐项源码核实、同版用例、开发授权及缺陷闭环。旧入口可直接接入已确认版本 | RA03–05、DW01、DW06 |
| I3 可选设计审查 | [默认配置](../../../skills/delivery-workflow/agents.yaml) 有四类选择。[选择规则](../../../skills/delivery-workflow/references/agent-selection.md)和[研究调用方](../../../skills/evidence-research/SKILL.md)明确 search/review 分工，代码 Review 仍由主 Agent 执行 | 只新增布尔开关 delivery.design_review.enabled，缺省关闭。将 selection.review 的说明扩展为通用独立审查选择，研究与设计分别授权和建会话。修改上述默认配置、选择规则、交接契约和阶段表，按设计第 2 节列输入、审查单、角色时机、判定与退出。旧配置缺省兼容，原研究角色及权限不变，不另建 YAML | DW01–04、ER14/15/19 |
| I4 控制上下文与复用会话 | 现有 SKILL.md 的派工、进度和切换段已有最小任务边界与进度时限，交接契约第 95 行起要求可恢复状态，未规定同角色恢复优先及摘要格式 | 修改相同章节，按设计第 3 节补齐内置同等优先、同角色恢复检查和 CLI 回传字段。保留显式选择、授权备用、真实验证、隔离和合并进度。无新增统计服务 | DW05–06、TR11/14、ER17 |
| I5 状态入口与单写入者 | 仓库 [AGENTS.md](../../../AGENTS.md) 有命名，现有交接契约提供目录示意和过渡约束。全局已有 README 及索引要求。仓库检索未见统一状态触发表、索引模板和回退有效性规则 | 新增 skills/delivery-workflow/references/requirement-status.md，承载[状态表](status.md)的正式规则与入口、索引模板。工程 SKILL.md、handoff-contracts.md 引用。需求 Skill 通过已发现的 delivery-workflow 位置按需读取；缺失时依 AGENTS.md 与自身最小入口字段运行，不增加硬依赖 | ST01–08、AG01 |
| I6 关联验收、发布及独立动作 | [acceptance-qa](../../../skills/acceptance-qa/SKILL.md#L76) 仅交付待验收。[release-delivery](../../../skills/release-delivery/SKILL.md#L41) 已区分发布动作，未明确同步需求入口 | 在两者结束段增加回传版本、范围、证据给主 Agent 的动作，独立接入按相同归档约束。复用现有报告，不复制完整结果。发布不自行宣布验收，记录不触发 Git | ST03–08 |
| I7 统一跨项目规则 | 仓库模板技能路由仍含普通 Git 使用 ship，全局已按明确指定区分。两侧均缺文档优先需求入口和全套事件同步 | 按[拟稿](agents-draft.md)修改仓库模板，另生成全局增量对照。若明确授权全局写入，重新读取实际目标、审查差异并仅合并适用段。默认不覆盖任何项目规则或个人安装 | AG01、ST05 |
| I8 安装与使用说明 | [install.sh](../../../scripts/install.sh#L95) 固定五项，预检后链接，个人配置只在缺失时复制。[update 分支](../../../scripts/install.sh#L44) 更新后直接退出。[bootstrap](../../../scripts/bootstrap.sh) 仅定位发布安装器。[中文](../../../README.md)和[英文](../../../README.en.md)均列五项 | 修改安装名单为原五项加 requirements-analysis，沿用预检、幂等和个人配置保护。update 成功提示旧用户显式补链，不自动猜安装目标。同步中英文数量、职责、配置、恢复说明，bootstrap 无需变更，研究草案仍不安装 | IN01–03 |
| I9 验证覆盖 | 已检索仓库可跟踪脚本、docs/skill-reviews、既有需求和本地草案。现有 TR、ER 合成用例覆盖测试范围和研究配置，无可复用的本项自动化安装测试 | 复用指定 TR/ER 编号，其余新增。实施时新增 tests/requirements-delivery.sh，POSIX shell 暂存目录内检查本地安装、幂等、冲突保护、配置保留和模板引用。人工判断业务语义和流程，不以文本命中替代 | IN01–03、AG01、回归清单 |
| I10 分解与接续 | 当前阶段表面向单需求，交接契约的多仓库清单和用例冲突检查已覆盖分支与测试资源，未定义总体和子需求的契约版本、恢复及集成验收 | 扩展 I1 的拆分入口，I2 的同会话接续和技术依赖，I5 的父子摘要与恢复字段，I7 的职责边界。按[大型需求方案](large-delivery.md)增补 delivery-workflow/references/handoff-contracts.md，复用现有仓库清单与报告，不新增调度程序。I8 中英文说明补两种模式及开关 | LG01–08、TR05/06 |

## 安装及兼容操作

新增 Skill 与原五项使用相同符号链接方式。安装预检全部通过才创建链接。同源重复安装保持原链接，不同来源冲突停止。保持原配置复制策略。update 的源码更新行为不扩展为安装，提供补入口说明，旧安装完成更新后亦可查看新版 README。固定旧版本需按用户选择切换到含新 Skill 的版本才可使用。

以下仅为未来迁移说明，本轮不执行。操作人须先将 CHECKOUT 设为包含新版安装脚本的已核实仓库绝对目录，DEST 设为现有目标 Skill 目录的绝对路径，均必填，无默认值。当前用户配置根与原安装保持一致，检查原链接来源，获得安装授权后执行。操作会补齐缺失的默认入口，若只需独立 Skill 则按平台已有单项安装方式处理，不自动覆盖。

```sh
sh "${CHECKOUT:?}/scripts/install.sh" install --source "$CHECKOUT" --dest "${DEST:?}"
```

## 实施与独立验证顺序

1. 主 Agent 核对 v1.1 需求及同版设计、用例人工确认和实施范围，特别区分仓库编辑与全局写入。若有改版，重核差异及适用确认。实施前按现行规则确定开发和测试执行者；本稿不自行启用尚未实施的审查配置。
2. 开发按 I5、I1、I2–I4、I6–I10 实施。先统一字段再连接入口。交回实际差异、目标位置、同版用例映射、定向自测和未完成项。不得改真实个人配置或无关历史文件。
3. 主 Agent 亲查入口、条件、授权、读写边界、配置兼容、状态异常及真实差异，核对用例与规则。未通过交开发修订。记录 HEAD、变更差异和未跟踪文件哈希，不用提交固定版本。
4. 独立测试按[白名单](test-cases.md)逐项执行，使用独立临时目录和合成输入，状态序列按编号内部顺序执行，禁止访问真实服务。实施后在仓库根运行拟新增的 `sh tests/requirements-delivery.sh`，仅覆盖 IN01–03 可自动化部分和模板静态检查。该脚本本轮尚不存在。报告另存，记录版本、环境、执行者、每例证据、问题及例外。
5. 复验原失败和关联路径，主 Agent 核对后交付待人工验收。无页面功能变更，无数据库及部署操作。不运行全量回归，不触发真实 CLI 付费探测。若后续实现范围发生变化，重新确定验证层级。

**当前执行状态**　以上实施、自测、独立行为测试及旧用例回归全部未执行。文档自身的引用、格式和图形检查不等同于实施验收。
