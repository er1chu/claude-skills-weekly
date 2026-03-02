#!/bin/zsh
# Scheduled: Monday 6:30am
# Runs /monday skill headlessly: creates week folder, pulls carry-forward, generates briefing

set -eo pipefail

# Source shell environment for PATH, dev tools, etc.
# nounset (-u) disabled during sourcing because system scripts reference unset vars
if [[ -f /etc/zshenv ]]; then source /etc/zshenv 2>/dev/null || true; fi
if [[ -f ~/.zshrc ]]; then source ~/.zshrc 2>/dev/null || true; fi

# TODO: customize - Set to your vault/notes directory
VAULT="${VAULT:-$HOME/Documents/my-vault}"
LOGDIR="$HOME/claude-logs"
LOG="$LOGDIR/monday.log"
mkdir -p "$LOGDIR"

echo "" >> "$LOG"
echo "=== $(date '+%Y-%m-%d %H:%M:%S') ===" >> "$LOG"

cd "$VAULT"

claude -p "Run the /monday skill. Create the new week folder if it doesn't exist, pull carry-forward from last week, and generate the Monday briefing." \
  --allowedTools "Read,Write,Edit,Glob,Grep,Bash(source *),Bash(qmd *),Bash(mkdir *),mcp__gworkspace-mcp__calendar_events,mcp__playground-slack-mcp__get_messages" \
  --max-turns 20 \
  >> "$LOG" 2>&1

echo "[$(date '+%H:%M:%S')] Done" >> "$LOG"
