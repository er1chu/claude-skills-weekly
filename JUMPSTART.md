# Jumpstart: Set Up Claude Skills Weekly

Copy the prompt below and paste it into your Claude Code session. It will set up the full weekly productivity system in your vault.

Before running, make sure you have:
- Claude Code CLI installed (`claude` command available)
- A markdown-based vault/notes directory
- (Optional) MCP servers configured for Gmail, Calendar, and Slack

---

## The Prompt

```
I want to set up the claude-skills-weekly system. Here's what I need:

1. **Copy skills to my project**: Copy the 6 skill folders from this repo's `skills/` directory into my project's `.claude/skills/` directory. The skills are: daily-roundup, monday, friday, week-prep, 1-1-prep, decision-extractor.

2. **Customize paths**: My vault is at [YOUR_VAULT_PATH]. Update any path references in the skills to point to my vault. Search for "TODO: customize" comments.

3. **Set up automation scripts**: Copy the 3 shell scripts from `automation/scripts/` to `~/.claude/scripts/`. Update the VAULT variable in each script to point to my vault. Make them executable.

4. **Set up launchd scheduling**: Copy the 3 plist files from `automation/launchd/` to `~/Library/LaunchAgents/`. Replace YOUR_USERNAME with my macOS username. Update script paths to `~/.claude/scripts/`. Load all three agents with launchctl.

5. **Install and configure qmd** (optional but recommended):
   - Install: `bun install -g qmd`
   - Create config at `~/.config/qmd/index.yml` based on `examples/qmd-index.yml`, pointing to my vault
   - Run initial indexing: `qmd update && qmd embed`
   - Add qmd to my `.mcp.json`

6. **Create vault structure** (if it doesn't exist):
   - Create `projects/` folder with an `index.md`
   - Create `people/` folder
   - Create this week's folder in `YYYY/w##-mm-dd/` format
   - Create a weekly report using `examples/weekly-report-template.md`

7. **Test it**: Run `/week-prep` to verify the setup works.

After setup, my weekly cycle will be:
- Monday 6:30am: /monday creates the week folder and briefing (automated)
- Daily 8:30am: /daily-roundup scans email + meetings + Slack (automated)
- Friday 4:30pm: /friday wraps up wins, blockers, carry-forward (automated)
- Anytime: /week-prep for a mid-week briefing refresh
- Before 1:1s: /1-1-prep [person] for meeting context
- Weekly: /decision-extractor to catch unlogged decisions
```

---

## After Setup

Test each skill manually before relying on automation:

```bash
# Test the Monday flow
claude "/monday"

# Test the daily briefing
claude "/daily-roundup"

# Test the Friday wrap-up
claude "/friday"

# Check launchd agents are loaded
launchctl list | grep claude
```

Check logs at `~/claude-logs/` to verify scheduled runs are working.

## Troubleshooting

**Skills can't find the weekly report:**
Check that your vault has the expected folder structure (`YYYY/w##-mm-dd/weekly-report-*.md`).

**MCP servers not working:**
Skills degrade gracefully. Check your `.mcp.json` configuration and that the MCP servers are installed.

**launchd not running:**
Make sure the plist files have correct paths and are loaded:
```bash
launchctl list | grep claude
# If missing, load them:
launchctl load ~/Library/LaunchAgents/com.claude.daily-roundup.plist
```

**qmd not finding results:**
Re-index your vault:
```bash
qmd update && qmd embed
qmd status  # Check collection health
```
