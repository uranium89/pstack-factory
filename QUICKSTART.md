# Quickstart: Software Factory with Pstack Flow

Get up and running with `pstack-factory` in 5 minutes.

## 1. Launch the Live Dashboard

In a separate terminal tab, start the local dashboard server:
```bash
make dashboard
# or: cd factory && python3 -m http.server 8000
```
Open **[http://localhost:8000/dashboard.html](http://localhost:8000/dashboard.html)** in your browser.

To view the example completed jobs immediately, copy the sample jobs into runtime state:
```bash
mkdir -p factory/jobs && cp -R examples/jobs/* factory/jobs/
```
Refresh the dashboard to see cards across all stages, review chip statuses, and round logs.

---

## 2. File an Issue to Build

Create an issue on GitHub with the `factory` label:
```bash
gh issue create \
  --label factory \
  --title "Add hex-to-rgb color converter utility" \
  --body "Implement a pure helper function that converts 6-character hex color codes (#FFFFFF) to {r, g, b} tuples with full input validation and behavior-driven unit tests."
```

---

## 3. Run the Factory

Start the factory orchestrator in your preferred AI environment:

- **Claude Code**:
  ```text
  /factory run
  ```
- **Antigravity CLI / IDE (`agy`)**:
  ```text
  /factory run
  ```
  *(Or set `export FACTORY_RUNTIME=agy` before launching).*
- **OpenAI Codex (`codex`)**:
  ```text
  /factory run
  ```
  *(Or set `export FACTORY_RUNTIME=codex` before launching).*

Watch the pipeline in action:
1. **Intake**: Reads the issue, evaluates risk, trims scope per Laziness Protocol, and posts an acceptance comment on GitHub.
2. **Route**: Assigns reviewer lenses and model tiers based on risk and active runtime (`claude`, `agy`, or `codex`).
3. **Spec-Writer**: Creates `.worktrees/001-...` and writes `spec.md` with explicit data shapes and sequenced criteria.
4. **Builder**: Develops code, runs TDD tests, performs deslop cleanup, pushes the branch, and opens a Draft PR.
5. **Gate**: Deterministically verifies `factory/checks.sh`.
6. **Reviewers**: Parallel thermo-nuclear code quality and security reviews audit the diff.
7. **Approver**: Validates observable evidence and either merges the PR automatically or escalates to you.

---

## 4. Approve or Give Feedback

- If approved, the factory synchronizes with `main`, verifies tests again, and merges the PR automatically.
- If escalated (`factory:needs-human`), review the PR on GitHub and merge it to approve, or supply feedback in Claude Code:
  ```text
  /factory Please support 3-character short hex codes like #FFF as well.
  ```
  The factory will automatically pick up your feedback, increment the round budget, and dispatch the builder for another cycle.
