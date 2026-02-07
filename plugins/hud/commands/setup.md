---
name: setup
description: Configure HUD statusline for Claude Code
---

# HUD Setup

Set up the HUD statusline plugin for Claude Code.

## Steps

1. **Check jq dependency** — verify `jq` is installed (required for JSON parsing)
2. **Locate statusline.sh** — find the script in the plugin cache directory
3. **Update settings.json** — configure `~/.claude/settings.json` with the statusLine command

## Instructions

Run the following steps:

### Step 1: Check jq

```bash
command -v jq && echo "jq is installed" || echo "ERROR: jq is required. Install with: brew install jq"
```

### Step 2: Find the statusline script

```bash
SCRIPT_PATH=$(ls -td ~/.claude/plugins/cache/sima-plugins/hud/*/ 2>/dev/null | head -1)scripts/statusline.sh
if [ -f "$SCRIPT_PATH" ]; then
  echo "Found: $SCRIPT_PATH"
else
  echo "ERROR: statusline.sh not found. Make sure the plugin is installed."
fi
```

### Step 3: Update settings.json

Read the current `~/.claude/settings.json` and add or update the `statusLine` field:

```json
{
  "statusLine": {
    "type": "command",
    "command": "bash \"$(ls -td ~/.claude/plugins/cache/sima-plugins/hud/*/ 2>/dev/null | head -1)scripts/statusline.sh\""
  }
}
```

Use the statusline-setup agent to configure `~/.claude/settings.json` with the statusLine setting above. Merge it into the existing settings without overwriting other fields.

After updating, tell the user to restart Claude Code for the HUD to take effect.
