#!/bin/bash
set -euo pipefail

# Claude Dev Team — installer
# Copies slash commands to ~/.claude/commands/ with conflict checking

COMMANDS_DIR="$HOME/.claude/commands"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SOURCE_DIR="$SCRIPT_DIR/commands"

# Colors (disabled if not a terminal)
if [ -t 1 ]; then
    GREEN='\033[0;32m'
    YELLOW='\033[1;33m'
    RED='\033[0;31m'
    BOLD='\033[1m'
    NC='\033[0m'
else
    GREEN='' YELLOW='' RED='' BOLD='' NC=''
fi

usage() {
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Install Claude Dev Team commands to ~/.claude/commands/"
    echo ""
    echo "Options:"
    echo "  --force       Overwrite existing files without asking"
    echo "  --update      Only overwrite files that came from this project"
    echo "  --dry-run     Show what would be done without doing it"
    echo "  --uninstall   Remove installed commands"
    echo "  -h, --help    Show this help"
}

MODE="install"
FORCE=false
DRY_RUN=false

while [[ $# -gt 0 ]]; do
    case $1 in
        --force)     FORCE=true; shift ;;
        --update)    MODE="update"; shift ;;
        --dry-run)   DRY_RUN=true; shift ;;
        --uninstall) MODE="uninstall"; shift ;;
        -h|--help)   usage; exit 0 ;;
        *)           echo -e "${RED}Unknown option: $1${NC}"; usage; exit 1 ;;
    esac
done

# Our command files
COMMANDS=(team.md architect.md review.md test-agent.md qa.md pre-commit-check.md)

# Marker comment we add to track which files are ours
MARKER="<!-- claude-dev-team -->"

install_command() {
    local file="$1"
    local source="$SOURCE_DIR/$file"
    local target="$COMMANDS_DIR/$file"

    if [ ! -f "$source" ]; then
        echo -e "${RED}Source not found: $source${NC}"
        return 1
    fi

    if [ -f "$target" ]; then
        # Check if it's our file (has marker)
        if grep -q "$MARKER" "$target" 2>/dev/null; then
            if [ "$DRY_RUN" = true ]; then
                echo -e "  ${GREEN}update${NC}  $file (ours, will overwrite)"
            else
                { echo "$MARKER"; cat "$source"; } > "$target"
                echo -e "  ${GREEN}updated${NC}  $file"
            fi
        elif [ "$FORCE" = true ]; then
            if [ "$DRY_RUN" = true ]; then
                echo -e "  ${YELLOW}overwrite${NC}  $file (--force)"
            else
                # Backup the existing file
                cp "$target" "$target.bak"
                { echo "$MARKER"; cat "$source"; } > "$target"
                echo -e "  ${YELLOW}overwritten${NC}  $file (backup: $file.bak)"
            fi
        else
            echo -e "  ${YELLOW}skip${NC}  $file (already exists — use --force to overwrite)"
            return 0
        fi
    else
        if [ "$DRY_RUN" = true ]; then
            echo -e "  ${GREEN}install${NC}  $file"
        else
            { echo "$MARKER"; cat "$source"; } > "$target"
            echo -e "  ${GREEN}installed${NC}  $file"
        fi
    fi
}

uninstall_command() {
    local file="$1"
    local target="$COMMANDS_DIR/$file"

    if [ -f "$target" ]; then
        if grep -q "$MARKER" "$target" 2>/dev/null; then
            if [ "$DRY_RUN" = true ]; then
                echo -e "  ${RED}remove${NC}  $file"
            else
                rm "$target"
                echo -e "  ${RED}removed${NC}  $file"
            fi
        else
            echo -e "  ${YELLOW}skip${NC}  $file (not installed by us)"
        fi
    fi
}

# Main
echo -e "${BOLD}Claude Dev Team${NC}"
echo ""

if [ "$DRY_RUN" = true ]; then
    echo -e "${YELLOW}Dry run — no changes will be made${NC}"
    echo ""
fi

case $MODE in
    install|update)
        # Create directory
        if [ "$DRY_RUN" = false ]; then
            mkdir -p "$COMMANDS_DIR"
        fi

        if [ "$MODE" = "update" ]; then
            echo "Updating commands (only files previously installed by this project):"
            FORCE=false
            # In update mode, only touch files that have our marker
            for cmd in "${COMMANDS[@]}"; do
                target="$COMMANDS_DIR/$cmd"
                if [ -f "$target" ] && grep -q "$MARKER" "$target" 2>/dev/null; then
                    install_command "$cmd"
                elif [ ! -f "$target" ]; then
                    install_command "$cmd"
                else
                    echo -e "  ${YELLOW}skip${NC}  $cmd (modified by user)"
                fi
            done
        else
            echo "Installing commands to $COMMANDS_DIR:"
            for cmd in "${COMMANDS[@]}"; do
                install_command "$cmd"
            done
        fi
        ;;

    uninstall)
        echo "Removing commands from $COMMANDS_DIR:"
        for cmd in "${COMMANDS[@]}"; do
            uninstall_command "$cmd"
        done
        ;;
esac

echo ""
if [ "$DRY_RUN" = true ]; then
    echo "Run without --dry-run to apply changes."
else
    case $MODE in
        install|update)
            echo -e "${GREEN}Done!${NC} Commands available:"
            echo "  /team, /architect, /review, /test-agent, /qa, /pre-commit-check"
            ;;
        uninstall)
            echo -e "${GREEN}Done!${NC} Commands removed."
            ;;
    esac
fi
