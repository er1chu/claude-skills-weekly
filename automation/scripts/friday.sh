#!/bin/zsh
# Scheduled: Friday 4:30pm
# Runs /friday skill headlessly: scans for incomplete tasks, pre-populates wrap-up sections

set -eo pipefail

# Source shell environment for PATH, dev tools, etc.
# nounset (-u) disabled during sourcing because system scripts reference unset vars
if [[ -f /etc/zshenv ]]; then source /etc/zshenv 2>/dev/null || true; fi
if [[ -f ~/.zshrc ]]; then source ~/.zshrc 2>/dev/null || true; fi

# TODO: customize - Set to your vault/notes directory
VAULT="${VAULT:-$HOME/Documents/my-vault}"
LOGDIR="$HOME/claude-logs"
LOG="$LOGDIR/friday.log"
mkdir -p "$LOGDIR"

echo "" >> "$LOG"
echo "=== $(date '+%Y-%m-%d %H:%M:%S') ===" >> "$LOG"

cd "$VAULT"

claude -p "Run the /friday skill to wrap up the week. Scan for incomplete tasks across this week's meeting notes and the weekly report. Pre-populate Carry Forward with unfinished items. Scan Slack for decision language this week. Update the weekly report with your findings. Do not prompt for user input; make your best judgment on what to include." \
  --allowedTools "Read,Edit,Glob,Grep,Bash(source *),Bash(qmd *),mcp__playground-slack-mcp__get_messages" \
  --max-turns 20 \
  >> "$LOG" 2>&1

echo "[$(date '+%H:%M:%S')] Done" >> "$LOG"
