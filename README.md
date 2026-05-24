# claude-config

Personal Claude Code configuration.

## Setup on a new machine

```bash
git clone https://github.com/Gooldan01/claude-config.git ~/claude-config

cp ~/claude-config/settings.json ~/.claude/settings.json
cp ~/claude-config/statusline-command.sh ~/.claude/statusline-command.sh
chmod +x ~/.claude/statusline-command.sh
cp ~/claude-config/CLAUDE.md ~/.claude/CLAUDE.md
```

## Contents

- `settings.json` — Claude Code settings (theme, status line)
- `statusline-command.sh` — status line script with context and 5h rate limit progress bars
- `CLAUDE.md` — global instructions for all projects
