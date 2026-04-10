# Claude Dev Team

A full AI development team for [Claude Code](https://claude.ai/code) — slash commands that orchestrate multiple agents to architect, implement, review, test, and QA your code.

## What's inside

| Command | Role | What it does |
|---------|------|-------------|
| `/team task` | Tech Lead | Smart orchestrator — analyzes the task and picks which agents to run |
| `/architect task` | Architect | Designs the solution, outputs implementation plan (no code) |
| `/review` | Reviewer | Reviews current changes for bugs, security, performance |
| `/test-agent` | Tester | Finds/writes/runs tests for changed code |
| `/qa` | QA Engineer | Final quality check before shipping |
| `/pre-commit-check` | Guard | Fast parallel check: lint + security + logic review |

## How `/team` works

Instead of always running the full pipeline, `/team` triages the task first:

```
/team Add OAuth2 authentication via Google
→ Task type: New feature
→ Team: Architect, Developer, Reviewer, Tester, QA
→ (full pipeline — impacts architecture)

/team Fix 404 error on profile page
→ Task type: Bug fix
→ Team: Developer, Reviewer, Tester, QA
→ (no architect needed)

/team Fix typo in homepage title
→ Task type: Small change
→ Team: Developer, Reviewer
→ (skip tests and QA — overkill for a typo)
```

### Decision matrix

| Task type | Architect | Developer | Reviewer | Tester | QA |
|-----------|:---------:|:---------:|:--------:|:------:|:--:|
| New feature | + | + | + | + | + |
| Bug fix | | + | + | + | + |
| Refactoring | ? | + | + | + | |
| Small change | | + | + | | |
| Documentation | | + | | | |
| Tests | | + | | + | |
| Security fix | | + | + | + | + |
| Performance | ? | + | + | + | |

`?` = included only if the change spans 3+ files or affects system structure.

## Installation

### Option A: Global (available in all projects)

Copy the command files to your global Claude Code commands directory:

```bash
mkdir -p ~/.claude/commands
cp commands/*.md ~/.claude/commands/
```

### Option B: Per-project

Copy to a specific project's `.claude/commands/` directory:

```bash
mkdir -p your-project/.claude/commands
cp commands/*.md your-project/.claude/commands/
```

### Option C: One-liner

```bash
git clone https://github.com/Co4an/claude-dev-team.git && cp claude-dev-team/commands/*.md ~/.claude/commands/
```

## Usage

Open Claude Code in any project and run:

```
/team Describe your task here
```

Or use individual agents:

```
/review                    # review current changes
/test-agent                # run and write tests
/qa                        # final quality check
/architect Design a caching layer for the API
/pre-commit-check          # quick check before committing
```

## Customization

Each command is a markdown file with a prompt template. Edit them to fit your workflow:

- Adjust the triage matrix in `team.md`
- Add project-specific review rules to `review.md`
- Change test framework preferences in `test-agent.md`
- Add custom QA checks to `qa.md`

## Requirements

- [Claude Code](https://claude.ai/code) CLI or IDE extension
- A Claude subscription with agent support

## License

MIT
