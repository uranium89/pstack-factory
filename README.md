# pstack-factory

An autonomous, issue-driven software factory supporting Claude Code, Antigravity (`agy`), and OpenAI Codex (`codex`), combining an issue-driven state machine architecture with **Poteto's Pstack Skill Stack**.

Label a GitHub issue `factory`, run `/factory run`, and specialized agents evaluate the issue, architect the data models, implement via TDD, enforce deterministic test gates, perform multi-lens reviews (thermo-nuclear quality, security, UX, UI), and open a pull request that closes the issue. The approver merges what passes and escalates what needs human judgment.

---

## Architecture

The factory operates through a deterministic multi-stage pipeline:

1. **Autonomous Factory Foundation**:
   - Issue-driven autonomous development pipeline (Queue: GitHub issues labeled `factory`)
   - Deterministic finite state machine (`job.json`, `factory/bin/job`) with atomic file locking
   - Parallel worktree isolation (`.worktrees/<job-id>`)
   - Real-time local card dashboard (`factory/dashboard.html`)
   - Deterministic test gate (`factory/checks.sh`) protecting primary branches

2. **[Pstack for Claude Code](https://github.com/michael-denyer/pstack-claude)**:
   - **Laziness Protocol**: Smallest diff, minimal abstractions, bias toward deletion
   - **Foundational Thinking & pstack:architect**: Explicit data structures and state machines before logic
   - **Boundary Discipline**: Clean separation between external untrusted data and internal types
   - **Model the Domain**: Discriminated unions and state charts over scattered boolean flags
   - **TDD & Prove It Works**: Test observable behavior with verifiable terminal evidence
   - **Thermo-Nuclear Review Standards**: 1k-line rule, anti-spaghetti checks, deep security audits
   - **Deslop & No-Comments**: Clean, idiomatic code without AI commentary bloat

---

## Pipeline Flow

```
issues labeled `factory`
        │
        ▼
intake (fable) ── NEEDS-INFO → asks author on issue, waits for reply
        │         REJECT     → posts reason on issue, removes label
        ▼ ACCEPT, scoped minimally (Laziness Protocol)
route (script)    picks reviewers and models from config.json
        ▼
spec-writer (opus) → spec.md (pstack:architect, data shapes, state models)
        ▼
builder (opus) ── commits, pushes, opens draft PR "Closes #<n>"
        ▼            ▲
gate (script) ─FAIL──┤  factory/checks.sh; deterministic checks
        ▼ PASS       │
reviewers ─CHANGES───┘  parallel review lenses (thermo-nuclear quality, security, UX, UI)
        ▼ all PASS
approver (opus) ── APPROVE  → sync with main, gate again, gh pr merge
                └─ ESCALATE → PR ready for operator, labeled factory:needs-human
```

---

## Project Structure

```text
.claude/
  skills/
    factory/SKILL.md          the orchestrator: queue, concurrency, pipeline
  agents/
    intake.md                 fable    rates risk & surfaces, Laziness Protocol scoping
    spec-writer.md            opus     architects data shapes & sequenced verifiable criteria
    builder.md                opus     TDD implementation in worktree, /deslop & /no-comments
    reviewer-code.md          routed   thermo-nuclear code quality (1k-line rule, anti-spaghetti)
    reviewer-security.md      opus     thermo-nuclear security & boundary audit
    reviewer-ux.md            sonnet   user journey, cognitive load, error states
    reviewer-ui.md            haiku    design tokens, theme consistency, visual fit
    approver.md               opus     final verification of concrete evidence (Prove It Works)
factory/
  config.json                 concurrency, rounds, labels, routing, protected paths, prices
  checks.sh                   deterministic test, lint, typecheck and build script
  dashboard.html              local web board displaying live job cards and round details
  bin/
    job                       sole atomic state writer; enforces legal stage transitions
    gate                      executes checks.sh in worktree and checks protected paths
    route                     maps intake risk and surfaces to reviewers and models
examples/
  jobs/                       sample completed jobs showcasing full pipeline artifacts
tests/
  test_factory_spine.py       unit tests verifying state machine transitions and routing
AGENTS.md                     workspace instructions and setup guide for coding agents
CLAUDE.md                     quick reference commands and conventions
DESIGN.md                     in-depth architectural explanation and trade-offs
INSTALL.md                    instructions for installing into another repository
QUICKSTART.md                 5-minute getting started guide
```

---

## Quickstart

### 1. View the Live Dashboard
```bash
make dashboard
```
Open [http://localhost:8000/dashboard.html](http://localhost:8000/dashboard.html). To see example jobs, copy `examples/jobs/` into `factory/jobs/`.

### 2. Run Verification Checks
```bash
make checks
```

### 3. Build an Issue
Label any open issue `factory`, then in Claude Code run:
```text
/factory run
```

---

## Commands

| Command | Action |
|---|---|
| `/factory run` | Drains the issue queue, `concurrency` jobs at a time; resumes pending jobs |
| `/factory run <n>` | Runs or resumes one specific issue number |
| `/factory <anything>` | Interacts with the factory (query status, supply feedback on an escalated PR) |

---

## Multi-Runtime Support

`pstack-factory` runs across three major AI agent environments:

| Harness | Skill Invocation | Subagent Dispatch | Default Models |
|---|---|---|---|
| **Claude Code** (`claude`) | `/factory` | `Agent(subagent_type: ...)` | Fable, Opus, Sonnet, Haiku |
| **Antigravity** (`agy`) | `/factory` / `.agents/skills/` | `invoke_subagent(TypeName: ...)` | Pro, Flash, Flash-Lite |
| **OpenAI Codex** (`codex`) | `/factory` / `.agents/skills/` | `spawn_agent` | GPT-6.2 Astra, GPT-6.2 Sol |

Set the runtime via environment variable (`export FACTORY_RUNTIME=agy`), config setting (`factory/config.json`), or pass it directly (`factory/bin/route <job-id> codex`).

---

## Attribution & Licenses

- **pstack-claude**: Based on [pstack-claude](https://github.com/michael-denyer/pstack-claude) by Michael Denyer (MIT) and Lauren Tan's original pstack.
