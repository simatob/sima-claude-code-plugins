# HUD Plugin

Real-time statusline HUD for Claude Code.

## What it shows

- **Line 1**: Model name, project folder, session ID
- **Line 2**: Context usage (tokens used/max), cost ($), burn rate ($/hr)
- **Line 3**: Claude Code version, git repo & branch

Context usage is color-coded:
- Green: < 50%
- Yellow: 50-80%
- Red: > 80%
- Flashing warning when context exceeds 200K tokens

## Requirements

- `jq` — install with `brew install jq` (macOS) or `apt install jq` (Linux)
- `git` — for git info display (optional)

## Installation

```
/plugin marketplace add simatob/sima-plugins
/plugin install hud@sima-plugins
```

## Setup

After installation, run the setup command:

```
/hud:setup
```

This will configure your `~/.claude/settings.json` with the statusLine setting.

## Manual Setup

If you prefer manual configuration, add this to `~/.claude/settings.json`:

```json
{
  "statusLine": {
    "type": "command",
    "command": "bash \"$(ls -td ~/.claude/plugins/cache/sima-plugins/hud/*/ 2>/dev/null | head -1)scripts/statusline.sh\""
  }
}
```

Then restart Claude Code.

## License

MIT
