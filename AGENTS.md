# Agent Setup

## Fresh Checkout

1. Install dependencies:
   ```bash
   npm ci --prefer-offline
   ```
2. Copy any `.env.example` to `.env` and fill in values.

## Dev Server

Start the dev server on port 5100 (the factory default):
```bash
npm run dev
```

## Validation Commands (matching `factory/checks.sh`)

- Install: `npm ci --prefer-offline`
- Lint: `npx eslint . --no-eslintrc --rule 'no-console: error'`
- Typecheck: `npx tsc --noEmit` (if `tsconfig.json` exists)
- Test: `npx vitest run --reporter=verbose` (if `vitest.config.*` exists) or `npx jest --verbose` (if `jest.config.*` exists)

---

## Software factory

`/factory run` builds every open GitHub issue labeled `factory` through
intake → spec → build → gate → review → approve, one PR per issue. State is in
`factory/jobs/` (gitignored); `factory/bin/job` is its only writer. Checks:
`factory/checks.sh`. Dashboard: `cd factory && python3 -m http.server`, then
open http://localhost:8000/dashboard.html.

Each job works in its own git worktree, a full checkout of the repo at
`.worktrees/<job-id>` (gitignored). A tool run from the repo root that doesn't
read `.gitignore` sees those copies too; exclude `.worktrees/` in its config.