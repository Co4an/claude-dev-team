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

### Quick install (recommended)

```bash
git clone https://github.com/Co4an/claude-dev-team.git
cd claude-dev-team
./install.sh
```

The installer will:
- Check for existing files and skip them (no silent overwrites)
- Track which files it installed so updates don't touch your customizations

### Install options

```bash
./install.sh              # install, skip existing files
./install.sh --force      # overwrite existing files (backs up originals as .bak)
./install.sh --update     # update only files originally installed by this project
./install.sh --dry-run    # show what would happen without doing anything
./install.sh --uninstall  # remove installed commands
```

### Manual install

```bash
# Global (all projects)
mkdir -p ~/.claude/commands
cp commands/*.md ~/.claude/commands/

# Per-project
mkdir -p your-project/.claude/commands
cp commands/*.md your-project/.claude/commands/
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

## Edge cases handled

The commands are designed to work in imperfect environments:

- **No git repo** — commands that need git (review, pre-commit-check) will tell you; others work with files directly
- **Empty project** — architect designs from scratch, tester sets up test infrastructure
- **No test framework** — tester auto-detects the language and sets up minimal testing
- **Monorepo** — agents scope their work to the relevant package/service
- **No linter configured** — QA falls back to language-specific syntax checks
- **Huge diffs** — reviewer prioritizes critical files over config/tests

## Customization

Each command is a markdown file with a prompt template. Edit them to fit your workflow:

- Adjust the triage matrix in `team.md`
- Add project-specific review rules to `review.md`
- Change test framework preferences in `test-agent.md`
- Add custom QA checks to `qa.md`

After editing, the installer's `--update` flag won't overwrite your customizations.

## Requirements

- [Claude Code](https://claude.ai/code) CLI or IDE extension
- A Claude subscription with agent support

## License

MIT
