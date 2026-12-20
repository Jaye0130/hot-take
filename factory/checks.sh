#!/usr/bin/env bash
# The repo's checks. Exit 0 only when the branch is fit to review.
#
# The gate runs this script from the main checkout with the job's worktree as
# the working directory. Keep it fast, deterministic and non-interactive: no
# watch modes, no prompts, nothing that rewrites files.
#
# This project uses bash-based validation since no framework-specific
# build tools are configured. Adjust as needed for your stack.
set -euo pipefail

# Step 1: Install dependencies if package.json exists
if [ -f package.json ]; then
  if ! command -v npm &>/dev/null; then
    echo "ERROR: npm not found. Install Node.js and npm first." >&2
    exit 1
  fi
  npm ci --prefer-offline 2>&1 | tail -1
fi

# Step 2: Lint (if eslint configured)
if [ -f eslint.config.mjs ] || [ -f .eslintrc.cjs ]; then
  npx eslint . --no-eslintrc --rule 'no-console: error' 2>&1 | tail -1
fi

# Step 3: Typecheck (if tsc configured)
if [ -f tsconfig.json ] && command -v npx &>/dev/null; then
  npx tsc --noEmit 2>&1 | tail -1
fi

# Step 4: Basic test run (if vitest or jest configured)
if [ -f vitest.config.mjs ] || [ -f vitest.config.js ] || [ -f jest.config.js ]; then
  npx vitest run --reporter=verbose 2>&1 | tail -3
elif [ -f package.json ] && grep -q '"test"' package.json; then
  npx jest --verbose 2>&1 | tail -3
fi

echo "Checks passed."
exit 0
