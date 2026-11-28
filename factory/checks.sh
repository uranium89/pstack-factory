#!/usr/bin/env bash
# Deterministic checks for pstack-factory.
# Exit 0 only when the branch is fit to review and merge.
set -euo pipefail

echo "=== Running factory checks ==="

# 1. Validate JSON configuration
echo "[1/4] Validating factory/config.json..."
python3 -m json.tool factory/config.json > /dev/null

# 2. Syntax check Python binaries
echo "[2/4] Checking Python script syntax..."
python3 -m py_compile factory/bin/job factory/bin/gate factory/bin/route

# 3. Agent definitions and frontmatter check
echo "[3/4] Checking agent definitions..."
python3 -c '
import glob, sys, re

agent_files = glob.glob(".claude/agents/*.md")
if not agent_files:
    print("Warning: No agent files found yet")
    sys.exit(0)

allowed_keys = {"name", "description", "tools", "model", "hooks"}
for f in agent_files:
    content = open(f).read()
    if not content.startswith("---"):
        print(f"Error: {f} missing frontmatter delimiter", file=sys.stderr)
        sys.exit(1)
    parts = content.split("---", 2)
    if len(parts) < 3:
        print(f"Error: {f} malformed frontmatter", file=sys.stderr)
        sys.exit(1)
    fm = parts[1]
    for line in fm.strip().splitlines():
        if ":" in line and not line.startswith(" ") and not line.startswith("-"):
            key = line.split(":", 1)[0].strip()
            if key not in allowed_keys:
                print(f"Error: {f} contains unknown frontmatter key: {key}", file=sys.stderr)
                sys.exit(1)
print(f"Verified {len(agent_files)} agent definitions.")
'

# 4. Run test suite
echo "[4/4] Running test suite..."
if [ -d "tests" ] && [ -n "$(ls -A tests 2>/dev/null)" ]; then
    python3 -m unittest discover -s tests -p "test_*.py" -v
else
    echo "No tests directory yet, skipping unit test run."
fi

echo "=== All factory checks passed successfully ==="
exit 0
