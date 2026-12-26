# Agent Delivery Playbook

[简体中文](README.md) · English · [Architecture and workflow](docs/architecture.en.md)

Agent Delivery Playbook is a set of skills for AI coding tools. Use a single skill for a specific task, or have a lead agent coordinate requirements, design, implementation, code review, independent testing and release.

## Design

- **Separate responsibilities.** You confirm the business rules, approve the design and test cases, authorize implementation and decide whether to accept the result. The lead agent reviews the changes and verifies the evidence. Development and testing use independent sessions so the developer's assumptions do not determine the expected result.
- **Keep handoffs in the project.** The requirement record links the confirmed scope, design, test cases and evidence. A new session can check the current version and resume unfinished work.
- **Keep the workflow independent of tools and conventions.** The skills define the process. The lead agent can assign work to built-in subagents or local CLIs and read your team's standards as needed. Neither a background scheduler nor a personal rules library is required.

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

Send this request to your local coding tool for the development version. For the latest release, use the [repository root URL](https://github.com/yinghuzhu/agent-delivery-playbook) and request the release channel.

> Install and configure https://github.com/yinghuzhu/agent-delivery-playbook/tree/develop for the current coding tool. Follow the README on that branch. Preserve my existing settings, verify the installed skills and tell me which choices are still open.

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

Use macOS, Linux, WSL or Git Bash on Windows. The installer clones into `${XDG_DATA_HOME:-$HOME/.local/share}/agent-delivery-playbook` by default. Keep this checkout in place because the installer links entire skill directories.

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

## Get started

Open a new session in the target project. Check that your tool discovers the skill you need. If it does not, point it to the installed SKILL.md file. Here are two independent requests you can try.

> Use requirements-analysis to clarify order cancellation rules. Read the existing requirements and list the decisions I need to make. Discuss only. Do not write files.

> Use delivery-workflow to resume the confirmed order cancellation requirement. Check the implementation and prepare a detailed design and test cases for my approval before assigning development.

For a read-only configuration check, ask the agent to report the loaded SKILL.md paths, selected executors, applicable standards and their sources. Mark unverified model access explicitly. See the [architecture guide](docs/architecture.en.md).

## Configure executors

- **Executors.** Set personal preferences in `${XDG_CONFIG_HOME:-$HOME/.config}/agent-playbook/agents.yaml`. A project-root `agent-playbook.yaml` can override them. Use candidate IDs from [agents.yaml](skills/delivery-workflow/agents.yaml) for `selection.development` and `selection.testing`. Each role takes a `primary` and an ordered `fallback` list. You can choose interactively before delegation. See the [configuration examples](skills/delivery-workflow/references/agent-selection.md).
- **Design review.** `delivery.design_review.enabled` defaults to false. When enabled, `selection.review` selects an independent reviewer. The lead agent still reviews the code after implementation.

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

Keep machine-specific links out of Git. No link is needed for the personal fallback. Project rules take precedence over personal preferences on the same topic. If an explicit source is broken, only dependent work pauses. See [discovery and precedence](docs/architecture.en.md#how-standards-are-selected).

## Update

For release or development installations in the default location, run the following command. For a custom checkout, run its script with `--checkout` and the checkout path.

```sh
sh "${XDG_DATA_HOME:-$HOME/.local/share}/agent-delivery-playbook/scripts/install.sh" update
```

Reload the skills after updating. See [installation and version management](docs/architecture.en.md#installation-and-version-management) for missing links, pinned versions and multiple installations.
