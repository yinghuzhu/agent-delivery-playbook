# Agent Delivery Playbook

[简体中文](README.md) · English

Agent Delivery Playbook is a set of skills for AI coding tools. Use a single skill for a specific task, or have a lead agent coordinate requirements, design, implementation, code review, independent testing and release.

[Architecture](#architecture-and-design) · [Skills](#choose-a-skill) · [Agent setup](#install-with-a-local-agent) · [Install](#installation-commands) · [Workflow](#from-requirements-to-acceptance) · [Resume work](#project-records-and-session-recovery) · [Executors](#executors-and-sessions) · [Standards](#use-shared-engineering-standards) · [Updates](#update)

## Architecture and design

```mermaid
flowchart TB
    U["User"] <-->|"Decisions and acceptance"| L["Lead agent"]
    S["Skills and handoff rules"] --> L
    C["Executor settings and standards"] --> L
    L <-->|"Versions and evidence"| P["Project records"]
    L <-->|"Tasks and results"| H["Host tool"]
    H --> A["Built-in subagents"]
    H --> B["Local agent CLIs"]
```

- **Separate responsibilities.** You confirm the business rules, approve the design and test cases, authorize implementation and decide whether to accept the result. The lead agent reviews the changes and verifies the evidence. Development and testing use independent sessions so the developer's assumptions do not determine the expected result.
- **Keep handoffs in the project.** The requirement record links the confirmed scope, design, test cases and evidence. A new session can check the current version and resume unfinished work.
- **Keep the workflow independent of tools and conventions.** The skills define the process. The lead agent can assign work to built-in subagents or local CLIs and read your team's standards as needed. Neither a background scheduler nor a personal rules library is required.

| Component | Responsibility | Maintained in |
|---|---|---|
| Workflow | Stages, roles, handoffs and verification criteria | SKILL.md and references/ shipped with the selected version |
| Executor settings | Candidate tools, models, preferred executors, fallbacks and reporting interval | [Bundled defaults](skills/delivery-workflow/agents.yaml), user and project configuration |
| Engineering standards | Languages, databases, testing tools and release conventions | Project or team documents, with optional personal defaults |
| Requirement records | Confirmed revisions, open decisions, actual results and next steps | The requirement's README and the project index |

The host provides sessions, permissions and model access. The same lead normally continues from requirements analysis into engineering. Switching skills does not spawn an agent. If the host cannot provide them, the lead explains the limitation and obtains the user's agreement before changing the division of work.

## Choose a skill

| Task | Skill | Main outputs |
|---|---|---|
| Clarify business requirements and scope | [requirements-analysis](skills/requirements-analysis/SKILL.md) | Business rules, acceptance scenarios and open decisions |
| Start or resume delivery from confirmed requirements | [delivery-workflow](skills/delivery-workflow/SKILL.md) | Design and tests for the same revision, implementation, review and test evidence |
| Verify business behavior and related data | [acceptance-qa](skills/acceptance-qa/SKILL.md) | Per-case results, defects and retest evidence |
| Document a known problem | [bug-record](skills/bug-record/SKILL.md) | A stable defect ID, reproduction steps and evidence |
| Investigate a failure | [root-cause-investigation](skills/root-cause-investigation/SKILL.md) | Root cause, triggering conditions and remaining uncertainties |
| Prepare or execute an authorized release | [release-delivery](skills/release-delivery/SKILL.md) | Artifact and migration checklist, verification results and rollback steps |

For a small fix or a read-only investigation, use only the relevant skill. Commits, pushes, deployments and external messages each require authorization.

## Install with a local agent

Send the request below to your local coding tool. The default is the latest release. To use the development version, add “Use the develop channel” to the request and keep the same repository URL.

> Follow the README at https://github.com/yinghuzhu/agent-delivery-playbook to install and configure Agent Delivery Playbook for my current coding tool. Preserve my existing settings, verify the installation and list any choices I still need to make.

**Instructions for the installing agent**

1. **Identify the target.** A bare URL allows inspection. Confirm installation intent before writing. Honor the requested version and host. Check Git, a POSIX shell, symlink support and curl for online installation. Inspect existing skill targets and the checkout before making changes.
2. **Choose the destination.** Replace `--agent shared` in the selected command below with the appropriate option. Resolve shared symlinks first. Ask for the destination only if it cannot be determined.
3. **Choose one installation method.** Default to a release unless a version is specified. If the release lacks a requested skill, explain the difference and resolve the channel choice first. Read the installer for the selected version. If the checkout already exists, verify its origin, revision and local changes. Reuse a matching checkout. Do not overwrite conflicting links, change channels or update an existing version without authorization.
4. **Configure only known choices.** The installer creates missing user configuration. Keep existing fields. Apply explicit executor choices and standards paths as described below. Leave unknown models unselected until delegation. Never copy credentials, replace AGENTS.md or invent a team library.
5. **Verify and report.** Compare the actual links and readable SKILL.md files against the selected installer's `names` list. Check referenced resources and personal configuration. Report the channel, commit, destination, discovered skills, preserved settings and any unresolved choices. Distinguish file checks from discovery in a new session. Installation alone does not authorize paid probes or project changes.

| Host | Option | Destination |
|---|---|---|
| Codex | `--agent codex` | `${CODEX_HOME:-$HOME/.codex}/skills` |
| Claude Code | `--agent claude` | `~/.claude/skills` |
| Shared discovery | `--agent shared` | `~/.agents/skills` |
| Other tools | `--dest "$DEST"` | Set `DEST` to the host's absolute skills directory first. |

## Installation commands

Use macOS, Linux, WSL or Git Bash on Windows. The [installer](scripts/install.sh) clones into `${XDG_DATA_HOME:-$HOME/.local/share}/agent-delivery-playbook` by default. Keep this checkout in place because the installer links entire skill directories.

**Latest release.** The bootstrap selects the latest annotated `YYYYMMDDNN` tag. The tagged installer determines which skills you get. For example, `2026121201` installs five skills and predates `requirements-analysis`.

```sh
bootstrap=$(mktemp) &&
curl -fsSL https://raw.githubusercontent.com/yinghuzhu/agent-delivery-playbook/main/scripts/bootstrap.sh -o "$bootstrap" &&
sh "$bootstrap" install --agent shared
```

**Development channel.** Use the installer from `develop` to get the six skills listed above.

```sh
installer=$(mktemp) &&
curl -fsSL https://raw.githubusercontent.com/yinghuzhu/agent-delivery-playbook/develop/scripts/install.sh -o "$installer" &&
sh "$installer" install --ref develop --agent shared
```

**Existing checkout.** Run this from the root of the chosen version to link it directly. This also adds missing links after an update. You manage updates for a manually cloned repository.

```sh
sh scripts/install.sh install --source "$PWD" --agent shared
```


The repository AGENTS.md guides maintainers. Installation leaves host instructions intact. Keep the whole directory when copying an individual skill. Requirements analysis can run on its own. Full engineering delivery requires delivery-workflow.

## Get started

Open a new session in the target project. Check that your tool discovers the skill you need. If it does not, point it to the installed SKILL.md file. Here are two independent requests you can try.

> Use requirements-analysis to clarify order cancellation rules. Read the existing requirements and list the decisions I need to make. Discuss only. Do not write files.

> Use delivery-workflow to resume the confirmed order cancellation requirement. Check the implementation and prepare a detailed design and test cases for my approval before assigning development.

For a read-only configuration check, ask the agent to report the loaded SKILL.md paths, selected executors, applicable standards and their sources. Mark unverified model access explicitly.

## From requirements to acceptance

1. **Clarify the requirement.** [requirements-analysis](skills/requirements-analysis/SKILL.md) uses the user's input, earlier documents and change history to record business rules (BR), acceptance scenarios (AC), exclusions and open decisions. It does not inspect source code or databases. When a decision depends on unknown implementation details, engineering checks that specific question. The user confirms the requirement.
2. **Design and specify tests.** [delivery-workflow](skills/delivery-workflow/SKILL.md) checks source code, callers, data, configuration and versions. The lead identifies what to reuse or change, then prepares a design and one authoritative set of test cases for the same revision. Optional independent design review takes place after both drafts exist and before final approval.
3. **Confirm and delegate.** Check requirements approval, approval of the matching design and test cases, and permission to implement separately. One instruction may explicitly cover multiple decisions. Reuse valid approvals. Select development and test executors and establish their permissions before the first development assignment.
4. **Implement and retest.** The developer returns changes and self-test evidence for the lead to review. An independent tester runs the confirmed cases. The diagram shows how to handle verified defects. Refer business ambiguities and new requests to the user while continuing unaffected work.
5. **Accept and release.** The lead requests human acceptance once required cases have actual results, mandatory fixes have passed retesting and the user has decided any exceptions. Check authorization separately for Git operations, deployment and external messages. Verify actual behavior in the target environment after deployment.

```mermaid
flowchart TD
    D["Developer implements and tests"] --> R{"Lead reviews changes"}
    R -->|"Fix required"| D
    R -->|"Approved"| T["Independent tester runs agreed cases"]
    T --> V{"Lead verifies evidence"}
    V -->|"Confirmed defect"| D
    V -->|"Missing evidence"| T
    V -->|"Delivery criteria met"| U["Awaiting user acceptance"]
```

**Code review and design review serve different purposes.** The lead personally reviews implementation changes. Design review is off by default and can help with cross-domain changes or complex migrations. When enabled, a separate session reviews the drafts read-only. The lead verifies findings and revises the drafts. Blocking safety or contract findings require independent rechecking.

### Example handoff

Assume a confirmed rule permits only the owner to cancel an order awaiting payment. This table traces one rejection scenario.

| Record | Content |
|---|---|
| BR-01 / AC-02 | Reject cancellation by another user. The order remains awaiting payment. |
| Design D-03 | Check ownership on the server first. Return HTTP 403 on rejection without changing the order or emitting a cancellation event. |
| Test TC-07 | As user B, try to cancel user A's unpaid order. Check the response, compare order state before and after, and count cancellation events. |
| Test report | Record the version, user roles, redacted request, state comparison and event query evidence. Mark unexecuted cases as such. |

Both executors receive the same revision. The lead selects required cases based on each change, how its effects propagate and the necessary test level. Include the original failure and affected existing behavior. After a fix, retest the failure and any newly affected paths. Verify UI flows in a real browser and reconcile APIs, persisted data and aggregates where applicable. See [handoff contracts](skills/delivery-workflow/references/handoff-contracts.md) and [business acceptance](skills/acceptance-qa/SKILL.md).

## Project records and session recovery

Use the project's existing document layout when available. The default example below uses the first documentation date. Create only the files needed for the authorized stage.

```text
docs/requirements/
├── README.md
└── 2026-10-30-order-cancellation/
    ├── README.md
    ├── requirements.md
    ├── design.md
    └── test-cases.md
```

The index helps locate requirements. Each requirement's README is the authoritative status record. It tracks stage, blockers, decisions, authorization, repository versions, environment verification and which business rules are in effect. Keep results separate from repeatable cases. Link reports, runbooks, diagrams and migrations as needed. The lead updates the entry and index when stages or evidence change. With read-only access, report pending updates. See [requirement status](skills/delivery-workflow/references/requirement-status.md).

**To resume**, read the entry and relevant contracts. Check the confirmed scope, changes to the baseline, unfinished work, previous runs and side effects. Recheck only affected items. If the host lacks nested delegation, separate sessions can continue sequentially from the records.

**To split a large requirement**, identify business capabilities, data ownership, dependencies and independently testable outcomes. The user confirms boundaries and order. For example, orders, payments and fulfillment can have separate records. A coordinator maintains shared contracts, versions, dependencies and integration acceptance. Check for conflicts in shared files, data and environments before parallel work. After a shared change, verify adoption and retesting by each consumer. Finish with an end-to-end check using actual artifacts.

## Executors and sessions

The lead resolves settings in descending priority from explicit instructions, project-root `agent-playbook.yaml`, personal `${XDG_CONFIG_HOME:-$HOME/.config}/agent-playbook/agents.yaml` and bundled defaults. The agent interprets these settings. The installer creates the initial personal configuration only when absent.

| Setting | Meaning |
|---|---|
| `agents` | Merge built-in and CLI candidates by ID. A CLI command is a name or path without shell arguments. |
| `selection.development`, `selection.testing` | Select the developer and tester independently. They may use the same tool or model in separate sessions. |
| `delivery.design_review.enabled` | Boolean, default `false`. When enabled, use `selection.review` to select the reviewer. |
| `selection.search`, `selection.review` | Investigation and review choices for the [research draft](skills/evidence-research/SKILL.md). Design review shares the reviewer selection and has its own session, materials, permissions and budget. |
| `progress.interval_minutes` | Maximum reporting interval for active assignments, 10 minutes by default, subject to the host's ability to resume and report. |

Choose an executor by ID from the [bundled configuration](skills/delivery-workflow/agents.yaml) or your own candidates. Each role has a `primary` and an ordered `fallback` list. Omitted fields inherit lower-priority values. An explicit `null` clears the primary and an empty list clears fallbacks. If no choice is set, the user can select an executor or authorize automatic selection within a defined scope and budget. Missing research roles in older personal configurations do not affect development or testing.

- **Before assignment**, check capabilities, permissions and availability. A local CLI can call a remote service. An installed command does not establish model access. Verify it with the first authorized task by default.
- **At handoff**, provide the working directory, confirmed revision, baseline, allowed actions, applicable standards, required tests and expected evidence. If a separate session lacks access to conversation history or personal files, provide authorized, redacted excerpts as needed.
- **Before switching executors**, confirm that the previous run stopped, check changed files, data side effects and partial results, then hand off remaining work to the selected fallback. Avoid duplicate writes when the previous run's status is unknown. Route product defects through the fix and retest cycle.

See [executor selection](skills/delivery-workflow/references/agent-selection.md) for the configuration format and error handling.

## Use shared engineering standards

The skills include the delivery rules. Add your own conventions for languages, databases, middleware or testing only where needed. **Choose one entry point** for a given set of rules.

| Where the rules live | How to use them |
|---|---|
| Your project already documents them | Reference the file or directory in the project's AGENTS.md. See the [optional routing snippet](templates/AGENTS.example.md). |
| Your team keeps them in the repository | Put them in `standards/` at the project root, or point to an existing location using the YAML below. |
| You reuse them across projects | Put them in `${XDG_CONFIG_HOME:-$HOME/.config}/agent-playbook/standards/`. They apply when the project has no rule for that topic. |

For example, if your team keeps its documents in `docs/engineering/`, add a single top-level field to the project-root `agent-playbook.yaml`.

```yaml
standards: docs/engineering
```

Paths resolve from the configuration file. Files, directories and symlinks are supported. A README.md can map tasks to documents, such as schema changes to `database.md`. The index, layout and file names are optional. The agent reads only the relevant sections.

**Optional local link.** To explicitly select your personal library for this project, run the following at the project root on macOS or Linux. This example assumes the default configuration directory, an existing library and no existing `standards` entry.

```sh
test -d "$HOME/.config/agent-playbook/standards" &&
test ! -e standards && test ! -L standards &&
ln -s "$HOME/.config/agent-playbook/standards" standards
```

Keep machine-specific links out of Git. No link is needed for the personal fallback.

### How standards are selected

The lead checks each repository and module separately. For a given topic, consult explicit instructions, project guidance, the project configuration's `standards` path, the project-root `standards/` directory and finally the personal default. Apply personal technical preferences only where project rules leave a gap. Authorization, privacy and independent verification remain in force.

For example, a project may require a temporary schema for each database integration test while an individual prefers Testcontainers. The test assignment should carry the project's requirement, revision and cleanup evidence criteria. Without external standards, the workflow still requires isolation and verification. The project can choose the tools.

- Resolve configuration paths from the declaring file and document references from the actual file location. An entry can be a file, directory or symlink.
- Check entries and physical paths directly because file search may skip symlinks. Read a shared source once. Use an index if available, otherwise inspect relevant file names and headings first.
- Continue if the default location is absent. If an explicit path fails or a conflict cannot be resolved, report the sources and impact and pause only dependent work.

See the [discovery rules](skills/delivery-workflow/references/standards-discovery.md).

## Update

For release or development installations in the default location, run the following command. For a custom checkout, run its script with `--checkout` and the checkout path.

```sh
sh "${XDG_DATA_HOME:-$HOME/.local/share}/agent-delivery-playbook/scripts/install.sh" update
```

Reload the skills after updating.

### Channels and skill links

| Installation method | Update behavior |
|---|---|
| [Release bootstrap](scripts/bootstrap.sh) | Fetch the installer from the latest annotated ten-digit tag. Stop if none exists. Advance only to a newer tag with compatible history. |
| This version's installer with `--ref develop` | Track develop using fast-forward updates only. |
| `--ref` with a tag or commit | Pin the version and disable automatic updates. |
| `--source` with an existing checkout | Reuse the directory and preserve its version management. |

Updates stop on local changes or divergent history. Existing links follow the checkout. Newly added skills require new links. Set CHECKOUT to the updated checkout's absolute root and DEST to the original skills directory's absolute path. Confirm that both belong to the same installation before running the command.

```sh
sh "${CHECKOUT:?}/scripts/install.sh" install --source "$CHECKOUT" --dest "${DEST:?}"
```

With multiple installations, verify the SKILL.md path actually loaded, its commit and referenced resources. Reload the skills or start a fresh session. Run `sh tests/requirements-delivery.sh` from the repository root to verify installation, conflicts and packaged resources. Use the [behavior cases](tests/standards.md) to check the agent's decisions separately. The research draft is outside the default install list. See its [review record](docs/skill-reviews/2026-11-06-evidence-research/review-report.md).

Maintainers work on `develop` and merge validated changes into `main`. Releases use an annotated `YYYYMMDDNN` tag on a verified commit. Creating and pushing tags require explicit authorization. Keep published tags immutable and record the tag, commit, changes and verification results.
