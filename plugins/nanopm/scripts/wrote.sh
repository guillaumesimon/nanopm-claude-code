#!/bin/bash
# PostToolUse, on the tools of the nanopm MCP server: a write to the brain starts the count of turns again,
# so Claude is not asked what to record right after it recorded something.
INPUT="$(cat)"
. "$(dirname "$0")/common.sh"

case "$(field tool_name)" in
  *nanopm*__write_entry | *nanopm*__replace_entry | *nanopm*__confirm_entries)
    file="$(turns_file)"
    [ -n "$file" ] && echo 0 > "$file"
    ;;
esac
exit 0
