# CLAUDE.md

This repository hosts `pstack-factory`: an issue-driven autonomous software factory integrating the `pstack` flow with an autonomous multi-agent factory architecture.

## Commands
- Run verification checks: `bash factory/checks.sh`
- Run unit test suite: `python3 -m unittest discover -s tests -p "test_*.py"`
- Start real-time dashboard: `cd factory && python3 -m http.server 8000` (open http://localhost:8000/dashboard.html)
- Inspect factory queue: `factory/bin/job queue`
- View job summary: `factory/bin/job summary`

## Code Guidelines
- Follow the `pstack` philosophy: Laziness Protocol (smallest safe diff), Foundational Thinking (data shapes first), Boundary Discipline, Model the Domain, Prove It Works.
- Keep Python code pure standard library (no unnecessary external dependencies).
- Never modify files in `factory/jobs/` or `.worktrees/` manually — all state transitions must be performed atomically via `factory/bin/job`.
- Always verify changes with `bash factory/checks.sh` before declaring completion.
