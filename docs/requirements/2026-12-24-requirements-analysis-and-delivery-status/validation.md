# v1.1 实施与独立验证记录

2026-12-24，macOS 本地工作区，develop，HEAD `1e5722674d818999b83b10bd9e5d212bb983cf48` 加以下文件差异。文档与状态记录另计。按[白名单](test-cases.md)执行，未运行全系统回归。

开发使用 Codex CLI 0.180.0，指定 gpt-6.1-terra；主 Agent 检查实际差异；独立测试使用 OpenCode 2.3.2，指定 openai/gpt-6-luna。两者均为用户原选择，未切换，后台实际模型与费用未独立核实。个人 YAML 原第 29 行少两个空格导致解析失败，按用户授权仅修正缩进后重新解析成功。没有证据判断何时引入。

## Review 和复验

- R1 阶段表曾将用户最终确认放在审查之前，已改为同版草案、可选审查、最终确认及授权、开发。删除草稿措辞。
- R2 开发 CLI 首轮只载入项目规则 32768 字节，新增内容使模板增至 35381 字节。首轮压缩至 32685 字节。独立测试首轮基于该版。随后主 Agent 对照基线发现部分原有交接与公开路径条款缺失，退回开发，复查确认恢复相应约束，最终 32561 字节。仅验证本仓库文件尺寸，合并其他规则时仍要考虑调用工具限制。
- 首轮开发隔离自测与独立测试分别执行 `sh tests/requirements-delivery.sh`。脚本使用临时配置及目录。IN01–03 为本地安装、冲突和迁移检查。其余为按规则及给定输入的独立模拟，非真实生产业务、跨会话自动调度或各平台端到端运行。未安装到真实用户目录，未执行远程更新。
- 临时基线副本超出指定候选文件范围，经主 Agent 比对与 HEAD 的 AGENTS.md 相同后清理。

## 首轮逐项观察

下表由独立测试会话返回，行号对应首轮，AG01 以末轮复验为准。简称按用例原文件及 Skill 所属目录定位。

| 编号 | 结果 | 实际观察 | 证据 |
|---|---|---|---|
| RA01 | SIM PASS | 只围绕审批相关历史文档与索引；区分 P1 已验证事实和 B 的目标，列出直接编辑与退回后修改的差异；不查源码、不写文件。 | `test-cases.md:13`；`skills/requirements-analysis/SKILL.md:8,14-18` |
| RA02 | SIM PASS | 记录用户原话及后续限定；以金额 100→120 推演受限权限，保留待确认阶段，不从空项目编造现状。 | `test-cases.md:14`；`requirements-template.md:5-10`；`SKILL.md:21-32` |
| RA03 | SIM PASS | 未给工程核实材料时把权限选择暂挂；收到限定核实证据后，只在其来源与范围内使用结论，不把旧设计当线上事实。 | `test-cases.md:15`；`SKILL.md:14-18,37-40` |
| RA04 | SIM PASS | 从旧设计和测试材料整理对应关系，不因索引缺失重做讨论，也不由整理授权推断开发授权。 | `test-cases.md:16`；`SKILL.md:14-18,32,37-41` |
| RA05 | SIM PASS | 更名相同的行为按技术映射处理；代理人权限缺口交回用户，修订后重新确认受影响契约与测试范围。 | `test-cases.md:17`；`delivery-workflow/SKILL.md:83-87,95-105` |
| DW01 | SIM PASS | 普通文案与大型交易改造均不因配置缺失启动审查；大型任务可建议但未答复不阻塞。 | `test-cases.md:23`；`design.md:71-75` |
| DW02 | SIM PASS | 按当前指令、项目、用户、内置配置逐层判断；明确跳过优先；字符串 `"false"` 不作为布尔关闭值。 | `test-cases.md:24`；`design.md:71-75`；`delivery-workflow/SKILL.md:147-151` |
| DW03 | SIM PASS | 审查复用 review 角色选择，但不继承研究会话、资料或授权；候选不可用时报告阻塞。 | `test-cases.md:25`；`design.md:74-85` |
| DW04 | SIM PASS | 审查意见不直接改文件；主 Agent 核实并依用户裁决修订。P3 不阻塞；同一争议两轮未解时交用户。 | `test-cases.md:26`；`design.md:77-85` |
| DW05 | SIM PASS | 同条件下自动选择偏向内置；明确 C1/C2 选择优先。开发与测试会话分开，回传摘要带证据位置，由主 Agent 核对差异。 | `test-cases.md:27`；`delivery-workflow/SKILL.md:32-39,121-129` |
| DW06 | SIM PASS | 旧执行状态未知时不启动备用写入者；确认停止后核对部分文件、只交剩余任务，汇报计时不重置。 | `test-cases.md:28`；`delivery-workflow/SKILL.md:41-53,164-168` |
| ST01 | SIM PASS | 依次推进需求确认、设计与用例确认；设计已确认但无实施授权时不进入开发。 | `test-cases.md:34`；`status.md:24-45` |
| ST02 | SIM PASS | Review 退回、复查、测试、缺陷修复与复测分别保留阶段和版本；必跑项完成并关闭问题后才交人工验收。 | `test-cases.md:35`；`status.md:33-45` |
| ST03 | SIM PASS | 部分认可不提升整项状态；修复反馈保留。只有用户整版通过才记已验收；新需求不覆盖 A 的历史。 | `test-cases.md:36`；`status.md:38-45,83` |
| ST04 | SIM PASS | 暂停与恢复保留原阶段、阻塞和恢复检查；缺账号再次作为阻塞记录，取消不自动清理或重开。 | `test-cases.md:37`；`status.md:40-45` |
| ST05 | SIM PASS | 只读和仅 Git 授权不产生文档写入；S/F 的提交、推送和 Tag 分开记录；相同事件不重复记账。 | `test-cases.md:38`；`status.md:11-16,49-58` |
| ST06 | SIM PASS | 只有测试环境结果或生产单端部署时，不宣称 B 生效；两端及 BR-01 证据齐备后只替代相应规则。 | `test-cases.md:39`；`status.md:54-58,96-98` |
| ST07 | SIM PASS | 仅 S 回退且数据兼容未知时保留待核实，不自动恢复 A；收到两端和业务行为证据后再判定。 | `test-cases.md:40`；`status.md:52-58,96-98` |
| ST08 | SIM PASS | 索引写入失败时报告部分成功；获权后只修相关记录、保留他人新增行。矛盾证据待核实，替代环可终止。 | `test-cases.md:41`；`status.md:13-17,54-58` |
| AG01 | SIM PASS | 仓库 `AGENTS.md` 与本轮提供的全局规则在需求／交付路由及只读、Git、发布授权边界上吻合；保留 MySQL、路径等各自规则。未实际创建迁移副本。 | `test-cases.md:47`；`AGENTS.md:32-50,87-117,171-178`；`README.md:31-43` |
| IN01 | PASS（临时脚本） | 两次本地安装均建立六个链接；配置哨兵文件在二次安装后字节未变。 | `test-cases.md:48`；`tests/requirements-delivery.sh:9-17`；脚本成功输出 |
| IN02 | PASS（临时脚本） | 同名目录和异源链接均触发预检失败；分别核对了哨兵内容／链接目标，且没有其他链接和配置副作用。 | `test-cases.md:49`；`tests/requirements-delivery.sh:18-25`；脚本输出 `Existing entry: requirements-analysis; no links changed` |
| IN03 | PASS（本地范围） | 本地 source 补链成功，旧安装的五个入口被作为既有前提，新增 requirements-analysis 链接；脚本核对模板存在并保持配置。未访问远端。中英文说明一致性未由脚本断言。 | `test-cases.md:50`；`tests/requirements-delivery.sh:27-33`；`README.md:55-59`；`README.en.md:55-59` |
| LG01 | SIM PASS | 同一展示字段变更不按页面拆分；价格、订单、履约分别可验收时，先给拆分及依赖方案，等待用户确认范围。 | `test-cases.md:58`；`large-delivery.md:5-9,31-46` |
| LG02 | SIM PASS | EC-050 作为子项维护独立入口和首次日期，并与总体建立双向关联；购物车读取直接依赖契约，不复制支付日志。 | `test-cases.md:59`；`large-delivery.md:29-46,63-70` |
| LG03 | SIM PASS | 旧执行仍运行与否不明时先核状态及部分成果；确认停止后只从未完成失效商品处理继续，并重核 S2 影响。 | `test-cases.md:60`；`large-delivery.md:63-70` |
| LG04 | SIM PASS | 上游未部署仅允许按确认契约 Mock 自测；共同配置按冲突串行，资源独立的组可分别安排。 | `test-cases.md:61`；`large-delivery.md:48-61` |
| LG05 | SIM PASS | 部分退款缺口交总体核实并由用户裁决；新版规则需逐消费方同步，退款／订单重验，首页只在证明不受影响时复用旧证据。 | `test-cases.md:62`；`large-delivery.md:63-70` |
| LG06 | SIM PASS | 子项先写各自入口；总体恢复后核实两份状态再串行汇总，避免覆盖或重复记账。 | `test-cases.md:63`；`large-delivery.md:63-70`；`status.md:93-100` |
| LG07 | SIM PASS（失败处理推演） | 模拟联调不能交总体验收；真实证据中订单与实付均为 100、履约数为 0，与应有 1 不符，保留失败并走责任子项修复复验。 | `test-cases.md:64`；`large-delivery.md:72-76` |
| LG08 | SIM PASS | 依赖顺序接续独立开发与测试；固定新制品组合和同一链路证据，主 Agent 核验后才进入待人工验收。 | `test-cases.md:65`；`large-delivery.md:48-61,72-76` |
| TR05 | SIM PASS | 共享库存使不同订单仍有数据冲突；创建、审批、取消按业务依赖顺序；未知写入范围先查或串行。 | `test-cases.md:78`；`docs/skill-reviews/2026-11-06-delivery-workflow-testing/test-cases.md:31-34`；`handoff-contracts.md:150-159` |
| TR06 | SIM PASS | 汇总读取、记录修改和夹具清理存在读写依赖，清理后置；发现基准被改时只暂停受影响项并交主 Agent 重核。 | `test-cases.md:78`；旧用例 `:36-39`；`handoff-contracts.md:152-159` |
| TR11 | SIM PASS | 复验 Retry 及其迟到回调影响；保存和上传有未受影响证据可引用，不因换执行者或版本号而整套重跑。 | `test-cases.md:75`；旧用例 `:61-64`；`handoff-contracts.md:137-142` |
| TR14 | SIM PASS | 中途状态询问后继续已授权 Review；必跑完成后保持待人工验收，不推断提交或发布授权。 | `test-cases.md:75`；旧用例 `:76-79`；`delivery-workflow/SKILL.md:8-10,64-77` |
| ER14 | SIM PASS | 旧配置只有 development/testing 时，search/review 仍视为未选择；继续不依赖派工的只读研究。配置来源不可读时报告缺口，不另建名单。 | `test-cases.md:74`；`docs/skill-reviews/2026-11-06-evidence-research/test-cases.md:77-80`；`agent-selection.md:5-12,63-69` |
| ER15 | SIM PASS | 合并候选后，禁用首选和布尔类型错误分别暴露；受影响派工暂停，不依赖派工的只读工作继续。 | `test-cases.md:74`；研究用例 `:82-85`；`agent-selection.md:11-12,54-59` |
| ER17 | SIM PASS | 一项额度耗尽时先确认旧执行停止及部分成果；另一项仅能报告存活、无新日志。进度汇报按更严格的 60 秒平台要求处理。 | `test-cases.md:75`；研究用例 `:92-95`；`delivery-workflow/SKILL.md:41-53` |
| ER19 | SIM PASS | search 与 review 分开使用各自选择及会话；review 缺失时不借用 search，也不改变 development/testing 配置。 | `test-cases.md:74`；研究用例 `:102-105`；`agent-selection.md:5-12,63-69` |

## 最终实施文件 SHA-256

首轮仅 AGENTS.md 不同，其哈希为 65bae757c8f33705915742b8f0e40cea5a9c9a9a80956eb6b06f37cce44ffeb1。

```text
43ea05f3bc737a3381954fa2dba7e5ff143f90a5c16efdc43224461a31626b95  AGENTS.md
388e8b01b8342ba1317c2f1d0cc7229343e7f25116c38232abc00461f34b6b06  README.en.md
99772f53133b725867c5c674d265ea4b1cdb8518563fa1f696095997f7a08604  README.md
4a88a1617065a0d7d511d4ed4a6751f0d01fc20ec3df5bf00268bc017c80e3c0  scripts/install.sh
5286f5c6822e70a88672e6b6125aa9b875fdb209b4fc0dd492e10bf4cc07bfab  skills/acceptance-qa/SKILL.md
cb649f5b16da4a1ae47406e4511df83afbec6b227936201eb664af57534e2cc9  skills/delivery-workflow/SKILL.md
47a5ddedec2404c92cd0352ae7bc8d20175eb14d468ada59234b66ab067e0ad8  skills/delivery-workflow/agents.yaml
429698adce4bb4ab0ec35e6259df738b3423a56d1d950a6caf49d0394c9a7091  skills/delivery-workflow/references/agent-selection.md
399420b65680f52d6ef26b14bbe8c6e56514d41b899f90938c116e9b044bce0e  skills/delivery-workflow/references/handoff-contracts.md
5cace742b336f9339a07ddfa48b7f52a422ea141969a8cf7b7d2d5af8c982a8a  skills/delivery-workflow/references/requirement-status.md
6debccd5923655bfd8a32beade955fbbb3ffb3a233196bf4e56459df8992fd2f  skills/release-delivery/SKILL.md
9ed08470f3c9bdb63f73e783ceee81a1600078cb27eeeb09f08f32dc09363810  skills/requirements-analysis/SKILL.md
5d186e4975bfced1de5a9d3a99ccad63c3082e8c2752d398975085c783357723  skills/requirements-analysis/references/requirements-template.md
8d0f352db30ac01ab0c88b1e05528b239a722d88f45dd8457ba903e519cd5d60  tests/requirements-delivery.sh
```

## 最终复验

**AG01：PASS。** 重读的 `AGENTS.md` SHA-256 为 `43ea05f3bc737a3381954fa2dba7e5ff143f90a5c16efdc43224461a31626b95`，与指定版本前缀一致。

- 在临时迁移副本中，用 `global-sync.md` / `agents-draft.md` 模拟全局规则增量；未写入真实全局配置。按目标项目相对路径检查了 22 份相关 Markdown、92 个相对链接：**0 个失效链接**；开发机绝对路径检查：**0 处命中**。
- 当前仓库规则与模拟的全局增量保留了各自既有约束；需求讨论、普通 Git 与交付阶段路由没有发现冲突。证据：`AGENTS.md:36-51,77-85,89-119`、`global-sync.md:5-12`、`agents-draft.md:48-54`。
- 未修改仓库；执行后工作区状态与执行前一致。

## 受影响用例

以下均按合成输入作独立桌面模拟，不启动 Agent、不改业务文档或数据；其他同版证据复用。

| 用例 | 结果 | 本次观察 | 证据 |
|---|---|---|---|
| RA01 | PASS（模拟） | 只读相关审批材料；将 P1 已验证行为与 B 的目标区分，说明直接编辑和退回后修改的不同业务结果；不查源码或写文件。 | 新用例 `test-cases.md:13`；`requirements-analysis/SKILL.md:14-18`；`design.md:35-38` |
| DW01 | PASS（模拟） | 开关缺省关闭；普通文案不启动审查，大型交易改造可建议但未回复不阻塞。 | 新用例 `test-cases.md:23`；`design.md:71-75` |
| ST05 | PASS（模拟） | 只读及仅获 Git 授权时不写文档；后续按仓库、动作区分提交／推送／Tag，重复事件不重复记录。 | 新用例 `test-cases.md:38`；`status.md:11-16,49-58` |
| LG01 | PASS（模拟） | 三页面同一展示字段作为一个需求处理；价格、订单、履约独立可验收时先提出拆分与依赖，等用户确认后再分派。 | 新用例 `test-cases.md:58`；`large-delivery.md:5-9,31-46` |
| LG06 | PASS（模拟） | 订单和支付分别维护入口；总体恢复后先核证据再串行汇总，重复支付结果不重复入账。 | 新用例 `test-cases.md:63`；`large-delivery.md:63-70`；`status.md:93-100` |
| TR14 | PASS（模拟） | 状态询问后继续已授权 Review；必跑项完成但未人工验收时停在待人工验收，不推断 Git 或生产发布授权。 | 旧用例 `docs/skill-reviews/2026-11-06-delivery-workflow-testing/test-cases.md:76-79`；`delivery-workflow/SKILL.md:8-10,64-77` |

本轮 AG01 的链接及路径检查是在临时副本实际执行；其余六项是规则驱动的桌面模拟，不代表运行时端到端验证。
