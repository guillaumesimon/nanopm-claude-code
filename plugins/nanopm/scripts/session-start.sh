#!/bin/bash
# SessionStart: puts the NanoPM briefing in Claude's context, so the session starts from the brain
# whether or not Claude thinks of asking for it. What this prints is added to the context.
INPUT="$(cat)"
. "$(dirname "$0")/common.sh"

if [ -z "$NANOPM_TOKEN" ]; then
  echo "The NanoPM plugin is installed but has no agent token. Tell the person once: run /plugin, open nanopm, and paste the token of an agent connected in NanoPM (Settings, Agents)."
  exit 0
fi

if briefing="$(curl -fsS --max-time 10 -H "Authorization: Bearer $NANOPM_TOKEN" "$NANOPM_URL/api/mcp/briefing" 2>/dev/null)" && [ -n "$briefing" ]; then
  printf '%s\n' "$briefing"
else
  echo "The NanoPM briefing could not be fetched when this session started (NanoPM unreachable, or the token was refused). Call the get_briefing tool of the nanopm MCP server before anything else. If it fails too, tell the person."
fi
exit 0
