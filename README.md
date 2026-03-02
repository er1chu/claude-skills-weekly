# claude-skills-weekly

A weekly productivity system using [Claude Code](https://docs.anthropic.com/en/docs/claude-code) skills and macOS automation. Three scheduled skills form a cycle: **Monday setup**, **daily briefings**, and **Friday wrap-up**. Three supporting skills handle meeting prep, mid-week briefings, and decision tracking.

The skills read from Gmail, Google Calendar, Slack, and your local markdown files, then synthesize everything into scannable sections in your weekly report. The entire system runs on a markdown-based vault (Obsidian recommended, but any folder of `.md` files works).

```
 Mon 6:30am          Daily 8:30am           Fri 4:30pm
 ┌─────────┐    ┌──────────────────┐    ┌────────────┐
 │ /monday  │───>│ /daily-roundup   │───>│  /friday   │
 │          │    │ (Tue-Fri)        │    │            │
 │ Create   │    │ Email + Meetings │    │ Wins       │
 │ folder   │    │ + Slack          │    │ Blockers   │
 │ Carry-   │    │ Quick Actions    │    │ Carry-fwd  │
 │ forward  │    │                  │    │ Slack      │
 │ Briefing │    │ Appends to       │    │ decisions  │
 └─────────┘    │ weekly report    │    └────────────┘
                └──────────────────┘
```

## Prerequisites

- **[Claude Code CLI](https://docs.anthropic.com/en/docs/claude-code)**: The `claude` command must be available in your PATH
- **Markdown-based notes**: A folder of `.md` files organized by week. Obsidian is recommended but not required.
- **macOS** (for launchd scheduling): The automation scripts use launchd. Linux users can adapt to cron/systemd.

### Optional MCP Servers

Skills degrade gracefully when MCP servers are unavailable. Each section that depends on an unavailable MCP is skipped with a note.

| MCP Server | What It Provides | Used By |
|------------|-----------------|---------|
| [gworkspace-mcp](https://github.com/nickarail/gworkspace-mcp) | Gmail, Google Calendar, Google Drive | daily-roundup, monday, week-prep |
| [playground-slack-mcp](https://github.com/nickarail/playground-slack-mcp) | Slack messages, search, status | daily-roundup, friday, 1-1-prep, decision-extractor |
| [qmd](https://github.com/nickarail/qmd) | Local semantic search over markdown | week-prep, 1-1-prep |

See `examples/mcp-config.json` for a sample `.mcp.json` configuration.

## Quick Start

### 1. Copy skills to your project

```bash
# From your vault/notes directory:
mkdir -p .claude/skills
cp -r path/to/claude-skills-weekly/skills/* .claude/skills/
```

### 2. Customize paths

Each skill uses relative paths (`YYYY/w##-mm-dd/`, `projects/`, `people/`). If your vault uses a different structure, search for `TODO: customize` comments in the skill files and adjust.

### 3. Set up MCP servers (optional)

Copy `examples/mcp-config.json` to `.mcp.json` in your project root and configure credentials for the MCP servers you want to use.

### 4. Test a skill

```bash
cd ~/Documents/my-vault
claude "/week-prep"
```

### 5. Set up automation (optional)

See the [Scheduling with launchd](#scheduling-with-launchd) section below.

## Skills

### Tier 1: The Scheduled Trio

These three skills form the weekly cycle. They can run manually or on a schedule.

#### `/monday` (Monday 6:30am)

Full Monday morning setup in one pass:
1. Creates the week folder (`YYYY/w##-mm-dd/`)
2. Creates the weekly report from template
3. Pulls carry-forward items from last week (incomplete Time Blocks + Carry Forward section)
4. Pulls calendar for the week, identifies deep work windows
5. Checks project health (overdue reviews, blocked projects)
6. Checks Slack for items needing response

**Key pattern: "Read once, extract everything."** The previous week's report is read a single time and all needed data (carry-forward, projects, incomplete items) is extracted in that one read.

**MCP servers:** Google Calendar, Slack (both optional)

#### `/daily-roundup` (Daily 8:30am)

Morning briefing combining three data sources into one scannable section:
1. **Email**: Filters out noise (noreply, calendar invites, newsletters), categorizes remainder into Needs Response / Worth Knowing / FYI
2. **Yesterday's Meetings**: Pulls calendar events, checks for Gemini transcripts in Drive, auto-creates lightweight meeting notes
3. **Slack**: Categorizes recent activity into Needs Response / Worth Knowing / FYI
4. **Quick Actions**: Top 5-7 action items consolidated from all sources

The section is appended to the weekly report. If run again the same day, it replaces the existing section (idempotent).

On Mondays, the meetings section is skipped (covered by `/monday`).

**MCP servers:** Gmail, Google Calendar, Google Drive, Slack (all optional; each section skips gracefully)

#### `/friday` (Friday 4:30pm)

End-of-week wrap-up:
1. Scans for incomplete tasks in Time Blocks and meeting notes
2. Prompts for wins and blockers (interactive) or auto-populates (headless)
3. Populates Carry Forward with unfinished items
4. Scans Slack for **decision language** using pattern matching:
   - "decided to", "agreed on", "we'll go with", "the call is", "moving forward with", "approved", "deprioritizing", etc.
5. Presents unlogged decisions for review

**Key pattern: Zone separation.** The weekly report has manual zones (Focus, Log, Decisions Made) and auto-generated zones. Friday only writes under `## Friday Wrap-Up`, never into manual sections.

**MCP servers:** Slack (optional)

### Tier 2: Supporting Skills

#### `/week-prep`

Read-only mid-week briefing. Same calendar + tasks + project health analysis as `/monday`, but doesn't create files. Good for a Wednesday reset.

When used with qmd (local semantic search), it surfaces contextual notes about people you're meeting this week.

**MCP servers:** Google Calendar, Slack, qmd (all optional)

#### `/1-1-prep`

Cross-file synthesis for meeting prep:
1. Reads the person file for role, team, working style
2. **Semantic search** via qmd to find mentions even without explicit links
3. Checks recent Slack DMs and @mentions
4. Reads last 3-5 meeting notes with this person
5. Identifies shared projects and open items
6. Suggests discussion topics

**MCP servers:** Google Calendar, Slack, qmd (all optional)

#### `/decision-extractor`

Scans notes and optionally Slack for decisions that should be logged:
1. Pattern-matches for decision language across recent weekly reports and meeting notes
2. Optionally scans Slack (`--include-slack` flag)
3. Matches decisions to projects, checks if already logged
4. Presents new decisions grouped by project
5. Offers to update project Decision Logs

**MCP servers:** Slack (optional, with `--include-slack` flag)

## qmd (Local Semantic Search)

[qmd](https://github.com/nickarail/qmd) is a local search engine for markdown files. It runs entirely on-device with local models: BM25 keyword search, vector similarity search, and hybrid re-ranking.

Skills like `/1-1-prep` and `/week-prep` use qmd to find contextually relevant notes even when they don't contain exact keyword matches.

### Install

```bash
bun install -g qmd
```

### Configure

Create `~/.config/qmd/index.yml` (see `examples/qmd-index.yml`):

```yaml
collections:
  vault:
    path: /path/to/your/vault
    pattern: "**/*.md"
    context:
      "/": "Personal knowledge base with weekly reports, meeting notes, and project pages."
      "/projects": "Project pages with status tracking and decision logs"
      "/people": "Notes on collaborators and their roles"
```

### Index your vault

```bash
qmd update && qmd embed
```

### MCP setup

Add to your `.mcp.json`:

```json
{
  "mcpServers": {
    "qmd": {
      "command": "qmd",
      "args": ["mcp"]
    }
  }
}
```

### How skills use qmd

| Skill | Query Pattern | Purpose |
|-------|--------------|---------|
| `/1-1-prep` | `qmd_deep_search("discussions with [name]")` | Find all context about a person |
| `/week-prep` | `qmd_search("[person name]")` | Quick context for meeting prep |
| `/decision-extractor` | Can use qmd to search for implicit decision language | Find decisions in meeting transcripts |

## Scheduling with launchd

macOS launchd runs the three scheduled skills automatically.

### Setup

1. **Copy scripts** to `~/.claude/scripts/`:

```bash
mkdir -p ~/.claude/scripts
cp automation/scripts/*.sh ~/.claude/scripts/
chmod +x ~/.claude/scripts/*.sh
```

2. **Edit the VAULT path** in each script:

```bash
# In each .sh file, update this line:
VAULT="${VAULT:-$HOME/Documents/my-vault}"
```

3. **Copy and customize plists**:

```bash
cp automation/launchd/*.plist ~/Library/LaunchAgents/

# Edit each plist: replace YOUR_USERNAME with your macOS username
# Update script paths to match where you placed the .sh files
```

4. **Load the agents**:

```bash
launchctl load ~/Library/LaunchAgents/com.claude.daily-roundup.plist
launchctl load ~/Library/LaunchAgents/com.claude.monday.plist
launchctl load ~/Library/LaunchAgents/com.claude.friday.plist
```

### Management

```bash
# Check loaded agents
launchctl list | grep claude

# Test-run a specific agent
launchctl start com.claude.daily-roundup

# View logs
tail -f ~/claude-logs/daily-roundup.log

# Unload an agent
launchctl unload ~/Library/LaunchAgents/com.claude.daily-roundup.plist
```

### Schedule Summary

| Skill | Schedule | What It Does |
|-------|----------|-------------|
| `/monday` | Mon 6:30am | Create week folder, carry-forward, briefing |
| `/daily-roundup` | Daily 8:30am | Email + meetings + Slack briefing |
| `/friday` | Fri 4:30pm | Wins, blockers, carry-forward, Slack decisions |

## Vault Structure

These skills expect a specific folder layout. Adapt as needed.

```
your-vault/
├── YYYY/
│   └── w##-mm-dd/                    # Weekly folders (e.g., 2025/w03-01-13/)
│       ├── weekly-report-w##-mm-dd.md
│       ├── meeting-YYYY-MM-DD-name.md
│       └── [other artifacts]
├── projects/
│   ├── index.md                      # Project health summary
│   └── project-name.md              # Individual project pages
├── people/
│   └── person-name.md               # Person files with role, team, slack handle
├── templates/
│   └── [your templates]
└── reference/
    └── [reference docs]
```

### Key conventions

- **Week folders**: `YYYY/w##-mm-dd/` where `##` is the ISO week number and `mm-dd` is the Monday date
- **Weekly reports**: `weekly-report-w##-mm-dd.md` with frontmatter `type: weekly`
- **Meeting notes**: `meeting-YYYY-MM-DD-slugified-title.md` with frontmatter `type: meeting`
- **Person files**: `people/first-last.md` with `type: person`, `slack:` handle in frontmatter
- **Project files**: `projects/name.md` with `type: project`, `status`, `phase`, `next_review` fields

## Customization Guide

Search for `TODO: customize` across the skill files to find all customization points. The main areas:

| What | Where | Default | Change To |
|------|-------|---------|-----------|
| Vault path | Shell scripts | `$HOME/Documents/my-vault` | Your vault location |
| Year folder | Skills (step 0/1) | Current year under vault root | Your folder structure |
| Project index | monday, week-prep | `projects/index.md` | Your project summary file |
| Person file location | 1-1-prep | `people/*.md` | Your people directory |
| Email noise filters | daily-roundup | noreply, calendar invites, etc. | Your org's automated senders |
| Decision language | friday, decision-extractor | English phrases | Your team's decision vocabulary |
| Tasks emoji format | friday | `📅 YYYY-MM-DD` | Your task format (if different) |

## Design Patterns Worth Stealing

Even if you don't use these skills directly, the patterns are useful for building your own:

### 1. "Read once, extract everything"
The `/monday` skill reads the previous week's report exactly once and extracts carry-forward items, incomplete Time Blocks, and project references in a single pass. This avoids redundant file reads.

### 2. Idempotent section replacement
The `/daily-roundup` skill checks if today's section already exists before appending. If it does, it replaces the section. This means you can safely re-run the skill if a data source was temporarily unavailable.

### 3. Zone separation (manual vs. auto-generated)
The weekly report has a clear boundary: everything above `## Friday Wrap-Up` is human-written, everything below is skill-generated. Skills never write into manual sections.

### 4. Graceful MCP degradation
Every skill handles MCP unavailability by skipping that section and noting the skip. The output is always produced, even if all data sources fail. Example:

```markdown
### Email
Email: skipped (Gmail MCP unavailable)
```

### 5. Decision language pattern matching
The `/friday` skill uses a list of phrases ("decided to", "agreed on", "we'll go with", "the call is", etc.) to surface decisions buried in Slack. This catches async decisions that would otherwise be lost in chat history.

### 6. Three-tier categorization
Both email and Slack content is categorized into:
- **Needs Response**: Direct asks requiring your input
- **Worth Knowing**: Context you should be aware of
- **FYI**: Low-priority items for optional scanning

### 7. Headless vs. interactive mode
Skills detect whether they're running interactively (user is present) or headlessly (via launchd). Interactive mode prompts for confirmation. Headless mode makes best-judgment calls.

### 8. Semantic search for cross-file synthesis
The `/1-1-prep` skill uses qmd's hybrid search to find mentions of a person across the vault, even when notes don't contain explicit WikiLinks. This catches implicit references that keyword search would miss.

## License

MIT
