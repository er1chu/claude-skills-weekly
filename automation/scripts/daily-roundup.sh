#!/bin/zsh
# Scheduled: Daily 8:30am
# Runs /daily-roundup skill headlessly: email + meetings + Slack combined briefing

set -eo pipefail

# Source shell environment for PATH, dev tools, etc.
# nounset (-u) disabled during sourcing because system scripts reference unset vars
if [[ -f /etc/zshenv ]]; then source /etc/zshenv 2>/dev/null || true; fi
if [[ -f ~/.zshrc ]]; then source ~/.zshrc 2>/dev/null || true; fi

# TODO: customize - Set to your vault/notes directory
VAULT="${VAULT:-$HOME/Documents/my-vault}"
LOGDIR="$HOME/claude-logs"
LOG="$LOGDIR/daily-roundup.log"
TODAY=$(date '+%A %b %-d')
TODAY_ISO=$(date '+%Y-%m-%d')
YESTERDAY_ISO=$(date -v-1d '+%Y-%m-%d')
DAY_OF_WEEK=$(date '+%u')  # 1=Monday
mkdir -p "$LOGDIR"

echo "" >> "$LOG"
echo "=== $(date '+%Y-%m-%d %H:%M:%S') ===" >> "$LOG"

cd "$VAULT"

claude -p "Run the /daily-roundup skill.

Context for this run:
- Today: ${TODAY} (${TODAY_ISO})
- Yesterday: ${YESTERDAY_ISO}
- Day of week number: ${DAY_OF_WEEK} (1=Monday)

Find the current week's weekly report in the most recent w##-mm-dd folder under $(date '+%Y')/.
Append the Daily Roundup section at the end of the file.
If a Daily Roundup section for today already exists, replace it.

Process all three sources (email, meetings, Slack) as described in the skill.
If today is Monday (day 1), skip the meetings section.
If any MCP source is unavailable, skip that section gracefully and note the skip." \
  --allowedTools "Read,Edit,Write,Glob,Grep,mcp__playground-slack-mcp__get_messages,mcp__gworkspace-mcp__read_mail,mcp__gworkspace-mcp__calendar_events,mcp__gworkspace-mcp__search_drive,mcp__gworkspace-mcp__read_file" \
  --max-turns 25 \
  >> "$LOG" 2>&1

echo "[$(date '+%H:%M:%S')] Done (exit $?)" >> "$LOG"
