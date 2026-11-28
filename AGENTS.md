# AGENTS.md — Workspace Conventions for pstack-factory

Welcome to `pstack-factory`, an issue-driven autonomous software factory powered by the `pstack` flow and principles.

## Fresh Checkout Setup
1. Verify Python 3.10+ is available: `python3 --version`.
2. Ensure GitHub CLI (`gh`) is authenticated and authorized to access issues/PRs: `gh auth status`.
3. No external Python packages are required (pure standard library).

## Validation Commands
Run the canonical verification gate before committing or finishing any task:
```bash
bash factory/checks.sh
```
This script executes:
- Config JSON syntax and schema validation (`factory/config.json`)
- Python script byte-compilation (`factory/bin/job`, `factory/bin/gate`, `factory/bin/route`)
- Agent frontmatter conformance checks (`.claude/agents/*.md`)
- Unit test suite (`tests/test_*.py`)

## Software Factory Pipeline
The software factory works through GitHub issues labeled `factory`:
- `/factory run`: drain the issue queue, up to `concurrency` jobs at once.
- `/factory run <n>`: process one specific issue number.
- `/factory <anything>`: interact with the factory (query status, supply operator feedback, file features).

### Pipeline Stages
1. **Intake** (`.claude/agents/intake.md` · fable): Evaluates issues against `principle-laziness-protocol` and `principle-boundary-discipline`. Rates risk and surfaces.
2. **Route** (`factory/bin/route`): Selects reviewer agents and models based on risk and surfaces from `config.json`.
3. **Spec Writer / Architect** (`.claude/agents/spec-writer.md` · opus): Operates under `pstack:architect` and `principle-foundational-thinking` to define data models and sequenced verifiable acceptance criteria.
4. **Builder** (`.claude/agents/builder.md` · opus): Operates inside `.worktrees/<job-id>` under `pstack:tdd` and `principle-prove-it-works`. Strips slop and comments before committing.
5. **Gate** (`factory/bin/gate`): Runs `factory/checks.sh` deterministically. Rejects branches that modify `protected_paths`.
6. **Reviewers** (`.claude/agents/reviewer-*.md`): Parallel review lenses incorporating thermo-nuclear code quality and security standards.
7. **Approver** (`.claude/agents/approver.md` · opus): Final gate validating concrete observable evidence. Merges PR via `gh pr merge` or escalates to operator.

## Git & Worktree Isolation
- Job state is stored in `factory/jobs/<job-id>/` (gitignored).
- Each job executes in an isolated git worktree at `.worktrees/<job-id>/` (gitignored).
- Never edit files in the main repository while working on a job worktree.

## Multi-Runtime Support (Claude Code, Antigravity, Codex)

`pstack-factory` supports execution across major AI developer runtimes:
- **Claude Code** (`claude`)
- **Antigravity CLI / IDE** (`agy`)
- **OpenAI Codex** (`codex`)

The runtime can be specified explicitly via `FACTORY_RUNTIME=claude|agy|codex`, configured in `factory/config.json` (`"runtime": "auto"`), or passed directly to `factory/bin/route <job-id> [runtime]`.

### Tool Mapping Table

| Action | Claude Code | Antigravity (`agy`) | OpenAI Codex (`codex`) |
|---|---|---|---|
| Read file | `Read` | `read_file` | `shell` (`cat`) / direct read |
| Write / Edit file | `Write` / `Edit` | `write_file` / `edit_file` | `apply_patch` / `shell` |
| Execute command | `Bash` | `run_command` | `shell` |
| Invoke factory skill | `/factory` (`.claude/skills/factory/`) | `/factory` or `read_file` (`.agents/skills/factory/`) | `/factory` (`.agents/skills/factory/`) |
| Dispatch subagent | `Agent(subagent_type: "<role>")` | `invoke_subagent(TypeName: "self"|"research")` | `spawn_agent` |
| Subagent instructions | Bundled in `.claude/agents/<role>.md` | Point `Prompt` to `.agents/agents/<role>.md` | Direct in `instructions` to read `.agents/agents/<role>.md` |
| Resume subagent | `SendMessage` | `send_message` | Send message / resume agent turn |
| Await subagent | Automatic completion notice | End turn (notified on completion) | `wait_agent` |
| Task tracking | `TaskCreate` / `TaskUpdate` | `update_steps` | `update_plan` |

### Model Matrix per Runtime

| Role | Claude Code (`claude`) | Antigravity (`agy`) | OpenAI Codex (`codex`) |
|---|---|---|---|
| **Intake** | `fable` | `flash_lite` | `gpt-6.2-sol` |
| **Spec-Writer** | `opus` | `pro` | `gpt-6.2-astra` |
| **Builder** | `opus` | `pro` | `gpt-6.2-astra` |
| **Reviewer: Code** | `sonnet` / `haiku` | `pro` / `flash` / `flash_lite` | `gpt-6.2-astra` / `gpt-6.2-sol` |
| **Reviewer: Security** | `opus` | `pro` | `gpt-6.2-astra` |
| **Reviewer: UX** | `sonnet` | `flash` | `gpt-6.2-sol` |
| **Reviewer: UI** | `haiku` | `flash_lite` | `gpt-6.2-sol` |
| **Approver** | `opus` | `pro` | `gpt-6.2-astra` |

