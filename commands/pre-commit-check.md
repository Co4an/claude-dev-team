# Quick Pre-Commit Check

Fast automated check before committing. No arguments needed.

## Run these checks in parallel using Agent tool:

### Agent 1: Lint & Syntax
```
Check all staged/modified files for syntax errors:
- Run `git diff --cached --name-only` to get staged files
- For Python: run `python3 -m py_compile` on each .py file, then ruff/flake8 if available
- For JS/TS: run the project's lint command from package.json
- For other languages: run the appropriate compiler/linter
- Report any errors found
```

### Agent 2: Security Scan
```
Scan staged changes for security issues:
- Run `git diff --cached` to see all staged changes
- Check for:
  - Hardcoded secrets (API keys, tokens, passwords)
  - SQL injection patterns
  - Unsafe eval/exec usage
  - Sensitive files being committed (.env, credentials, private keys)
- Report any findings
```

### Agent 3: Quick Logic Review
```
Do a 30-second logic review of staged changes:
- Run `git diff --cached` to see changes
- Look for obvious bugs: null access, off-by-one, missing return, unreachable code
- Look for debugging leftovers: console.log, print(), debugger statements
- Report only CRITICAL issues, skip style nits
```

## After all agents complete:

If any critical issues found: list them clearly and offer to fix.
If all clean: say "All checks passed" — nothing more.
