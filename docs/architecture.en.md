# Agent Delivery Playbook architecture and workflow

[Back to README](../README.en.md) · [简体中文](architecture.md)

Skills define the delivery process. The target project holds the progress and evidence for each requirement. The lead agent reads both to decide what it can do next within the user's authorization. The installer links skills into a directory the host can read. The host provides sessions, permissions and access to models.

## Components and responsibilities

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

| Component | Responsibility | Maintained in |
|---|---|---|
| Workflow | Stages, roles, handoffs and verification criteria | SKILL.md and references/ shipped with the selected version |
| Executor settings | Candidate tools, models, preferred executors, fallbacks and reporting interval | [Bundled defaults](../skills/delivery-workflow/agents.yaml), user and project configuration |
| Engineering standards | Languages, databases, testing tools and release conventions | Project or team documents, with optional personal defaults |
| Requirement records | Confirmed revisions, open decisions, actual results and next steps | The requirement's README and the project index |

The lead agent can use a skill in the current session. Switching skills does not spawn an agent. For a typical requirement, the same lead continues from analysis into engineering. Roles that require independence run in separate sessions. If the host cannot provide them, the lead explains the limitation and obtains the user's agreement before changing the division of work.

## From requirements to acceptance

1. **Clarify the requirement.** [requirements-analysis](../skills/requirements-analysis/SKILL.md) uses the user's input, earlier documents and change history to record business rules (BR), acceptance scenarios (AC), exclusions and open decisions. It does not inspect source code or databases. When a decision depends on unknown implementation details, engineering checks that specific question. The user confirms the requirement.
2. **Design and specify tests.** [delivery-workflow](../skills/delivery-workflow/SKILL.md) checks source code, callers, data, configuration and versions. The lead identifies what to reuse or change, then prepares a design and one authoritative set of test cases for the same revision. Optional independent design review takes place after both drafts exist and before final approval.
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

Both executors receive the same revision. The lead selects required cases based on each change, how its effects propagate and the necessary test level. Include the original failure and affected existing behavior. After a fix, retest the failure and any newly affected paths. Verify UI flows in a real browser and reconcile APIs, persisted data and aggregates where applicable. See [handoff contracts](../skills/delivery-workflow/references/handoff-contracts.md) and [business acceptance](../skills/acceptance-qa/SKILL.md).

## Executors and sessions

The lead resolves settings in descending priority from explicit instructions, project-root `agent-playbook.yaml`, personal `${XDG_CONFIG_HOME:-$HOME/.config}/agent-playbook/agents.yaml` and bundled defaults. The agent interprets these settings. The installer creates the initial personal configuration only when absent.

| Setting | Meaning |
|---|---|
| `agents` | Merge built-in and CLI candidates by ID. A CLI command is a name or path without shell arguments. |
| `selection.development`, `selection.testing` | Select the developer and tester independently. They may use the same tool or model in separate sessions. |
| `delivery.design_review.enabled` | Boolean, default `false`. When enabled, use `selection.review` to select the reviewer. |
| `selection.search`, `selection.review` | Investigation and review choices for the [research draft](../skills/evidence-research/SKILL.md). Design review shares the reviewer selection and has its own session, materials, permissions and budget. |
| `progress.interval_minutes` | Maximum reporting interval for active assignments, 10 minutes by default, subject to the host's ability to resume and report. |

Each role has a `primary` and an ordered `fallback` list. Omitted fields inherit lower-priority values. An explicit `null` clears the primary and an empty list clears fallbacks. If no choice is set, the user can select an executor or authorize automatic selection within a defined scope and budget. Missing research roles in older personal configurations do not affect development or testing.

- **Before assignment**, check capabilities, permissions and availability. A local CLI can call a remote service. An installed command does not establish model access. Verify it with the first authorized task by default.
- **At handoff**, provide the working directory, confirmed revision, baseline, allowed actions, applicable standards, required tests and expected evidence. If a separate session lacks access to conversation history or personal files, provide authorized, redacted excerpts as needed.
- **Before switching executors**, confirm that the previous run stopped, check changed files, data side effects and partial results, then hand off remaining work to the selected fallback. Avoid duplicate writes when the previous run's status is unknown. Route product defects through the fix and retest cycle.

See [executor selection](../skills/delivery-workflow/references/agent-selection.md) for the configuration format and error handling.

## How standards are selected

The lead checks each repository and module separately. For a given topic, consult explicit instructions, project guidance, the project configuration's `standards` path, the project-root `standards/` directory and finally the personal default. Apply personal technical preferences only where project rules leave a gap. Authorization, privacy and independent verification remain in force.

For example, a project may require a temporary schema for each database integration test while an individual prefers Testcontainers. The test assignment should carry the project's requirement, revision and cleanup evidence criteria. Without external standards, the workflow still requires isolation and verification. The project can choose the tools.

- Resolve configuration paths from the declaring file and document references from the actual file location. An entry can be a file, directory or symlink.
- Check entries and physical paths directly because file search may skip symlinks. Read a shared source once. Use an index if available, otherwise inspect relevant file names and headings first.
- Continue if the default location is absent. If an explicit path fails or a conflict cannot be resolved, report the sources and impact and pause only dependent work.

See the [README examples](../README.en.md#use-shared-engineering-standards) and [discovery rules](../skills/delivery-workflow/references/standards-discovery.md).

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

The index helps locate requirements. Each requirement's README is the authoritative status record. It tracks stage, blockers, decisions, authorization, repository versions, environment verification and which business rules are in effect. Keep results separate from repeatable cases. Link reports, runbooks, diagrams and migrations as needed. The lead updates the entry and index when stages or evidence change. With read-only access, report pending updates. See [requirement status](../skills/delivery-workflow/references/requirement-status.md).

**To resume**, read the entry and relevant contracts. Check the confirmed scope, changes to the baseline, unfinished work, previous runs and side effects. Recheck only affected items. If the host lacks nested delegation, separate sessions can continue sequentially from the records.

**To split a large requirement**, identify business capabilities, data ownership, dependencies and independently testable outcomes. The user confirms boundaries and order. For example, orders, payments and fulfillment can have separate records. A coordinator maintains shared contracts, versions, dependencies and integration acceptance. Check for conflicts in shared files, data and environments before parallel work. After a shared change, verify adoption and retesting by each consumer. Finish with an end-to-end check using actual artifacts.

## Installation and version management

The [installer](../scripts/install.sh) links each skill directory into the target location. The default checkout is `${XDG_DATA_HOME:-$HOME/.local/share}/agent-delivery-playbook`. The repository's AGENTS.md guides maintainers. Installation leaves host instructions intact. Keep the whole directory when copying an individual skill. Requirements analysis can run on its own. Full engineering delivery requires delivery-workflow.

| Installation method | Update behavior |
|---|---|
| [Release bootstrap](../scripts/bootstrap.sh) | Fetch the installer from the latest annotated ten-digit tag. Stop if none exists. Advance only to a newer tag with compatible history. |
| This version's installer with `--ref develop` | Track develop using fast-forward updates only. |
| `--ref` with a tag or commit | Pin the version and disable automatic updates. |
| `--source` with an existing checkout | Reuse the directory and preserve its version management. |

Updates stop on local changes or divergent history. Existing links follow the checkout. Newly added skills require new links. Set CHECKOUT to the updated checkout's absolute root and DEST to the original skills directory's absolute path. Confirm that both belong to the same installation before running the command.

```sh
sh "${CHECKOUT:?}/scripts/install.sh" install --source "$CHECKOUT" --dest "${DEST:?}"
```

With multiple installations, verify the SKILL.md path actually loaded, its commit and referenced resources. Reload the skills or start a fresh session. Run `sh tests/requirements-delivery.sh` from the repository root to verify installation, conflicts and packaged resources. Use the [behavior cases](../tests/standards.md) to check the agent's decisions separately. The research draft is outside the default install list. See its [review record](skill-reviews/2026-11-06-evidence-research/review-report.md).

Maintainers work on `develop` and merge validated changes into `main`. Releases use an annotated `YYYYMMDDNN` tag on a verified commit. Creating and pushing tags require explicit authorization. Keep published tags immutable and record the tag, commit, changes and verification results.
