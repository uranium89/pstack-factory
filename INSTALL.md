# Installing pstack-factory into a Repository

This guide describes how to install and configure `pstack-factory` in your own repository.

## Prerequisites

1. **GitHub CLI (`gh`)**: Authenticated and authorized to push branches, manage labels, and open/merge pull requests:
   ```bash
   gh auth status
   ```
2. **AI Harness**: Any of:
   - Claude Code (2.1.257 or later)
   - Antigravity CLI / IDE (`agy`)
   - OpenAI Codex (`codex`)
3. **Python**: 3.10 or later (standard library only).

---

## Option A: Automated One-Line Install (Recommended)

From this `pstack-factory` repository, run the installer pointing to your existing project:

```bash
./scripts/install-to.sh /path/to/your-existing-repo
```

The script automatically:
1. Copies all factory binaries (`factory/bin/job`, `gate`, `route`), `checks.sh`, and `dashboard.html`.
2. Copies all agent briefs (`.claude/agents/*.md`) and the orchestrator skill (`.claude/skills/factory/`).
3. Establishes `.agents/skills/factory` and `.agents/agents` discovery symlinks for `agy` and `codex`.
4. Adds worktree and job state exclusions to the target's `.gitignore`.
5. Creates the `factory`, `factory:needs-info`, and `factory:needs-human` labels on your GitHub repository.

Then proceed directly to [Step 2: Configure for Your Project](#2-configure-for-your-project).

---

## Option B: Manual File Copy

Copy the factory structure into your target repository:

```text
.claude/
  skills/factory/SKILL.md
  agents/
    intake.md
    spec-writer.md
    builder.md
    reviewer-code.md
    reviewer-security.md
    reviewer-ux.md
    reviewer-ui.md
    approver.md
.agents/
  skills/factory -> symlink to ../../.claude/skills/factory
  agents -> symlink to ../.claude/agents
factory/
  config.json
  checks.sh
  dashboard.html
  bin/
    job
    gate
    route
```

Create the `.agents/` discovery symlinks for `agy` and `codex`:
```bash
mkdir -p .agents/skills
ln -s ../../.claude/skills/factory .agents/skills/factory
ln -s ../.claude/agents .agents/agents
```

Ensure the shell scripts and Python binaries are executable:
```bash
chmod +x factory/checks.sh factory/bin/job factory/bin/gate factory/bin/route
```

---

## 2. Configure for Your Project

### A. Adapt `factory/checks.sh`
Replace the placeholder test commands in `factory/checks.sh` with your real validation pipeline:
```bash
# Example for a Node / TypeScript project:
npm ci --prefer-offline
npm run lint
npm run typecheck
npm test -- --run
npm run build
```
The script must be non-interactive, exit non-zero on any failure, and make no automated file modifications (no `--fix`).

### B. Adapt `factory/config.json`
- `base_branch`: The repository's primary branch (`main`).
- `merge_method`: `squash`, `merge`, or `rebase` based on repository policies.
- `concurrency`: Number of simultaneous jobs (start with `1` or `2` initially).

### C. Create GitHub Labels
Set up the factory labels on your GitHub repository:
```bash
gh label create factory --color 5319E7 --description "Build this with the software factory"
gh label create factory:needs-info --color FBCA04 --description "The factory asked the author a question"
gh label create factory:needs-human --color D93F0B --description "The factory needs a human decision on the PR"
```

### D. Update `.gitignore`
Append the following lines to your project's `.gitignore`:
```gitignore
/factory/jobs/
/.worktrees/
```

---

## 3. Verify the Installation

Run the deterministic verification script from your repository root:
```bash
bash factory/checks.sh
```
It must exit with code `0`. If it fails, adjust your test commands before running the factory.
