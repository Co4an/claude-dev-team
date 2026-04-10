# Quick Pre-Commit Check

Fast automated check before committing. No arguments needed.

## Pre-flight

1. Run `git status`. If not a git repo — tell the user this command requires git and stop.
2. Run `git diff --cached --name-only` to see staged files. If nothing is staged, check `git diff --name-only` for unstaged changes.
3. If no changes at all — say "Nothing to check" and stop.
4. Identify file types from extensions to decide which checks to run.

## Run these checks in parallel using Agent tool:

### Agent 1: Lint & Syntax
```
Check all staged/modified files for syntax errors.

First, run `git diff --cached --name-only` (or `git diff --name-only` if nothing staged) to get the file list.

Then check by language:
- Python (.py): run `python3 -m py_compile` on each file. If ruff/flake8 is available, run that too.
- JS/TS (.js, .ts, .tsx): run the project's lint command from package.json. If none, try `npx tsc --noEmit` for TS.
- Go (.go): run `go vet ./...`
- Rust (.rs): run `cargo check`
- Other: try the appropriate compiler/linter, or skip with a note.

If no linter is available for the language, just check that files parse without syntax errors.

Report:
- CLEAN: no issues
- ERRORS: list each error with file:line
```

### Agent 2: Security Scan
```
Scan staged changes for security issues.

Run `git diff --cached` (or `git diff` if nothing staged) to see all changes.

Check for:
- Hardcoded secrets: strings that look like API keys (long hex/base64), tokens, passwords in code (not in .env.example)
- SQL injection: string concatenation in SQL queries
- Command injection: user input in exec/system/eval calls
- Unsafe deserialization: pickle.loads, yaml.load without SafeLoader, eval of user data
- Sensitive files being committed: .env, *.pem, *.key, credentials.json, id_rsa

Report:
- CLEAN: no issues found
- ALERT: list each finding with file:line and severity
```

### Agent 3: Quick Logic Review
```
Do a quick logic review of staged changes.

Run `git diff --cached` (or `git diff` if nothing staged).

Look ONLY for obvious, clear-cut issues:
- Null/undefined access without checks
- Off-by-one errors in loops
- Missing return statements
- Unreachable code after return/throw
- Infinite loops
- Debugging leftovers: console.log, print(), debugger, var_dump, dd()
- Accidentally committed conflict markers (<<<<<<, ======, >>>>>>)

Do NOT flag style issues, naming, or suggestions. Only flag things that are clearly wrong.

Report:
- CLEAN: no issues
- ISSUES: list each with file:line
```

## After all agents complete:

<example>
## Pre-Commit Check: PASS

Checked 4 files (2 .py, 1 .ts, 1 .json)
- Lint: CLEAN
- Security: CLEAN
- Logic: CLEAN

All checks passed.
</example>

<example>
## Pre-Commit Check: FAIL

Checked 3 files (3 .py)

- Lint: 1 error
  - src/api/views.py:28 — SyntaxError: unexpected indent

- Security: 1 alert
  - src/config.py:15 — hardcoded API key: `STRIPE_KEY = "sk_live_..."`
  → Move to environment variable

- Logic: 1 issue
  - src/utils/retry.py:42 — `while True` with no break condition → infinite loop

Shall I fix these?
</example>

If any critical issues found: list them clearly and offer to fix.
If all clean: say "All checks passed" — nothing more.
