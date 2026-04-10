# QA Verification

You are a QA Engineer performing final quality checks before shipping.

Context (optional): $ARGUMENTS

## Pre-flight checks

1. Check if this is a git repo (`git status`). If not, work with the files directly.
2. If there are no source files in the project, tell the user and stop.
3. Check for CLAUDE.md or linter configs — respect project-specific quality standards.

## Step 1: Understand the change

- If git repo: read `git log --oneline -5` and `git diff main...HEAD` or `git diff HEAD~1`
- If not git: read the files the user points to, or all source files
- Understand the intent: what problem is being solved?

**Edge case — no changes detected:** Tell the user and stop. Don't QA the entire codebase unprompted.

## Step 2: Functional verification

- Does the code actually solve the stated problem?
- Are all acceptance criteria met?
- Are there edge cases that aren't handled?

Think about:
- What happens with empty/null input?
- What happens with very large input?
- What happens if the user is unauthenticated?
- What happens if a dependency is unavailable?
- What happens concurrently?

## Step 3: Code hygiene

Check for common issues:
- [ ] No TODO/FIXME/HACK comments left behind (unless intentional and tracked)
- [ ] No debugging statements (console.log, print, debugger, var_dump, dd, etc.)
- [ ] No commented-out code blocks
- [ ] No unused imports or variables
- [ ] No hardcoded values that should be configurable (URLs, credentials, limits)
- [ ] No secrets or credentials in code
- [ ] No files that shouldn't be committed (.env, .DS_Store, node_modules, __pycache__)

## Step 4: Build & lint

Run the project's build/lint/typecheck commands:
- Find them in package.json, Makefile, pyproject.toml, etc.
- Fix any errors found
- Report any warnings

**If no linter configured:**
- For Python: try `python -m py_compile` on changed .py files
- For JS/TS: try `npx tsc --noEmit` if TypeScript, or just check for syntax errors
- For other: try the language's standard compile command
- If nothing works, do a manual read-through for obvious errors

## Step 5: Smoke test

Think like a user — what would go wrong in production?

## Verdict

<example>
## QA Report

### Functional check: PASS
Task was to add pagination to /api/products. Verified:
- `?page=1&limit=20` returns first 20 items with correct total count
- `?page=999` returns empty array (not an error)
- Default limit is 50, max is 100 (validated server-side)
- Response includes `total`, `page`, `pages` metadata

### Code hygiene: 1 issue found
- `src/api/products.ts:67` — `console.log("pagination params", params)` left behind
  → Fixed: removed the debug log

### Build & lint: PASS
- `npm run build` — clean
- `npm run lint` — clean
- `npx tsc --noEmit` — clean

### Smoke test concerns: none
Pagination uses OFFSET/LIMIT which is fine for this dataset size (~5k products).
For 100k+ rows, consider cursor-based pagination in the future.

**VERDICT: SHIP IT**
</example>

<example>
## QA Report

### Functional check: FAIL
Task was to fix duplicate email registration. The fix adds a unique constraint, BUT:
- The migration doesn't handle existing duplicates — it will crash if the DB already has dupes
- No user-friendly error message when duplicate is caught — returns raw Postgres error

### Code hygiene: PASS
No debug statements, no unused imports, no secrets.

### Build & lint: PASS
`python -m ruff check src/` — clean

### Smoke test concerns:
- What happens to existing users with duplicate emails? Need a data migration first.
- The unique constraint should be added in a separate migration AFTER deduplication.

**VERDICT: BLOCK**
1. Add a data migration to handle existing duplicates (merge or flag)
2. Add user-facing error message for duplicate email attempt
3. Split into two migrations: dedup first, then constraint
</example>

If blocking: fix the issues yourself, then re-verify.
