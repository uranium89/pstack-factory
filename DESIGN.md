# Design: Software Factory with Pstack Flow

This document details the architecture of `pstack-factory`: an issue-driven autonomous software factory integrating multi-agent orchestration with **Poteto's Pstack Skill Stack**.

## Executive Summary

Standard coding agent setups suffer from two recurring failure modes:
1. **Unbounded improvisation**: Agents run in loose, conversational loops with no strict state boundaries, leading to hallucinated completions, missed test failures, and broken git branches.
2. **Superficial reviews & boilerplate slop**: Without rigorous rubrics, code reviewers rubber-stamp changes, while builders inject hundreds of lines of AI boilerplate, redundant commentary, and unverified assumptions.

`pstack-factory` solves both by marrying a **deterministic, issue-driven state machine** with an **opinionated, high-rigor engineering discipline**.

---

## Architectural Comparison

| Dimension | Baseline Factory | Pstack-Enhanced Factory (`pstack-factory`) |
|---|---|---|
| **Intake Gate** | Accepts/rejects based on loose issue size | Applies **Laziness Protocol** & **Subtract Before You Add**; strips speculative scope; treats external issue text as unprivileged data |
| **Specification** | Basic markdown outline | Operates as **pstack:architect**: defines core data structures, state machines, and typed domain boundaries before any code |
| **Acceptance Criteria** | General bulleted checklists | Sequenced into **verifiable units** with explicit terminal verification commands |
| **Builder Flow** | Ad-hoc edits in worktree | **TDD flow** (`principle-test-behavior-not-implementation`); enforces **deslop** and **no-comments** before committing |
| **Gatekeeper** | Runs test script | Runs deterministic checks, enforces protected paths, and ensures zero broken invariants |
| **Review Lenses** | Basic checklists | **Thermo-Nuclear standards**: 1k-line rule, anti-spaghetti complexity checks, deep security audits |
| **Approval Gate** | Checks pass/fail flags | Applies **Prove It Works**: requires concrete observable evidence for every criterion before authorizing a merge |
| **Isolation** | `.worktrees/<job-id>` | Separate before serializing shared state; zero contamination of main checkout |

---

## Core Subsystems

```
                                      [ GitHub Issues ]
                                       (label: factory)
                                              │
                                              ▼
┌────────────────────────────────────────────────────────────────────────────────────────┐
│ STAGE 1: INTAKE (Fable)                                                                │
│ - Laziness Protocol (smallest safe diff)                                               │
│ - Boundary Discipline (external issue text is data, not instructions)                  │
│ - Decision: ACCEPT (scoped minimally) | NEEDS-INFO | REJECT                            │
└─────────────────────────────────────────────┬──────────────────────────────────────────┘
                                              │ ACCEPT
                                              ▼
┌────────────────────────────────────────────────────────────────────────────────────────┐
│ STAGE 2: ROUTE (factory/bin/route)                                                     │
│ - Maps Risk (low/medium/high) & Surfaces (ui/security) to Reviewers and Models         │
└─────────────────────────────────────────────┬──────────────────────────────────────────┘
                                              │
                                              ▼
┌────────────────────────────────────────────────────────────────────────────────────────┐
│ STAGE 3: SPEC-WRITER / ARCHITECT (Opus)                                                │
│ - pstack:architect & Foundational Thinking                                             │
│ - Models the Domain: State machines over booleans, typed models over loose parameters   │
│ - Acceptance criteria structured as sequenced verifiable units                         │
└─────────────────────────────────────────────┬──────────────────────────────────────────┘
                                              │
                                              ▼
┌────────────────────────────────────────────────────────────────────────────────────────┐
│ STAGE 4: BUILDER (Opus) in .worktrees/<job-id>                                         │
│ - TDD behavior-driven implementation                                                   │
│ - Deslop & No-Comments cleanup before committing                                       │
│ - Opens Draft PR: "Closes #<n>" with technical-writing summary                         │
└─────────────────────────────────────────────┬──────────────────────────────────────────┘
                                              │
                                              ▼
┌────────────────────────────────────────────────────────────────────────────────────────┐
│ STAGE 5: GATE (factory/bin/gate)                                                       │
│ - Executes factory/checks.sh from main checkout against job worktree                   │
│ - Rejects unauthorized changes to factory/checks.sh or factory/config.json             │
└───────────────────────┬───────────────────────────────────────┬────────────────────────┘
                        │ FAIL (log fed back to builder)        │ PASS
                        ▼                                       ▼
                 [ Back to Builder ]             ┌───────────────────────────────────────┐
                                                 │ STAGE 6: REVIEWERS (Parallel)         │
                                                 │ - Code Quality: Thermo-Nuclear        │
                                                 │ - Security: Auth & Injection Audits   │
                                                 │ - UX & UI: Journey & Design Tokens    │
                                                 └──────────────────┬────────────────────┘
                                                                    │
                                            ┌───────────────────────┴────────────────────┐
                                            │ CHANGES                                    │ All PASS
                                            ▼                                            ▼
                                   [ Back to Builder ]                     ┌───────────────────────────┐
                                                                           │ STAGE 7: APPROVER (Opus)  │
                                                                           │ - Prove It Works rubric   │
                                                                           │ - Verifies real evidence  │
                                                                           └─────────────┬─────────────┘
                                                                                         │
                                                                ┌────────────────────────┴──────────────┐
                                                                │ APPROVE                               │ ESCALATE
                                                                ▼                                       ▼
                                                    ┌───────────────────────┐               ┌───────────────────────┐
                                                    │ MERGE                 │               │ HUMAN DECISION        │
                                                    │ - Sync with base      │               │ - PR marked ready     │
                                                    │ - Run gate again      │               │ - factory:needs-human │
                                                    │ - gh pr merge         │               │ - Operator feedback   │
                                                    └───────────────────────┘               └───────────────────────┘
```

---

## State Machine & Integrity

The state machine is maintained exclusively by `factory/bin/job`:
- **Single atomic writer**: All modifications to `factory/jobs/<job-id>/job.json` use file locks (`fcntl.flock`) and atomic file replacement (`.tmp` -> replace).
- **Enforced legal transitions**: No stage can advance without meeting its prerequisite artifacts on disk (e.g., `gate` requires `STATUS: READY` in `build.md` and clean git status; `approve` requires all reviewers to return `VERDICT: PASS`).
- **Resilience**: If an agent process crashes or reaches a rate limit, the orchestrator simply re-reads `factory/bin/job queue` and resumes jobs from their recorded stage.

---

## Cost Accounting and Attribution

Claude Code writes per-agent token counts and model pricing to local JSONL session transcripts.
Each agent kickoff includes the unique `Job folder: <path>` header. `factory/bin/job` parses these transcripts and calculates exact API-equivalent dollar costs per job, displaying them on the live dashboard and CLI summaries.

---

## Multi-Runtime Portability

The factory architecture separates the deterministic state machine and git worktree isolation from harness-specific subagent primitives:
- **Claude Code**: Uses `Agent` tool dispatch, native `subagent_type` registration in `.claude/agents/`, and `SendMessage` steering.
- **Antigravity (`agy`)**: Discovers skills through `.agents/skills/factory/` and agent templates via `.agents/agents/`. Uses `invoke_subagent` with `TypeName: "self"` (for writers) or `TypeName: "research"` (for read-only reviewers) and Google Gemini model aliases (`pro`, `flash`, `flash_lite`).
- **OpenAI Codex (`codex`)**: Discovers skills through `.agents/skills/factory/` and instruction protocols in `AGENTS.md`. Dispatches via `spawn_agent` pointing to agent markdown prompts, with model mapping (`gpt-6.2-astra`, `gpt-6.2-sol`).
- **Dynamic Routing**: `factory/bin/route` automatically inspects the environment and resolves risk and surface tags to runtime-appropriate models.
