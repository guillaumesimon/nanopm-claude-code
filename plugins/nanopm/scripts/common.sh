# Shared by the hooks. Sourced, never run.
# The token and the address come, in this order, from the options of the Claude Code plugin, from the
# environment (a plugin loaded with --plugin-dir), or from ~/.nanopm/config, which the installer for
# clients without plugin options (Codex) writes.
if [ -z "${CLAUDE_PLUGIN_OPTION_NANOPM_TOKEN:-}${NANOPM_TOKEN:-}" ] && [ -r "$HOME/.nanopm/config" ]; then
  . "$HOME/.nanopm/config"
  NANOPM_STATE_DEFAULT="$HOME/.nanopm/state"
fi
NANOPM_TOKEN="${CLAUDE_PLUGIN_OPTION_NANOPM_TOKEN:-${NANOPM_TOKEN:-}}"
NANOPM_URL="${CLAUDE_PLUGIN_OPTION_NANOPM_URL:-${NANOPM_URL:-https://nano-brain-two.vercel.app}}"
NANOPM_URL="${NANOPM_URL%/}"
# How many turns in a row without a write before Claude is asked what to record.
NANOPM_REMIND_EVERY="${NANOPM_REMIND_EVERY:-5}"
NANOPM_STATE="${CLAUDE_PLUGIN_DATA:-${NANOPM_STATE_DEFAULT:-${TMPDIR:-/tmp}/nanopm-plugin}}"

# The value of a string field of the hook input, which is JSON on stdin. Empty when absent.
field() {
  printf '%s' "$INPUT" | sed -n "s/.*\"$1\"[[:space:]]*:[[:space:]]*\"\([^\"]*\)\".*/\1/p" | head -n 1
}

# Where the turns of this session without a write are counted. Empty when the session is unknown.
turns_file() {
  local session
  session="$(field session_id | tr -cd 'A-Za-z0-9_-')"
  [ -n "$session" ] || return 0
  mkdir -p "$NANOPM_STATE" 2>/dev/null || return 0
  printf '%s/%s.turns' "$NANOPM_STATE" "$session"
}
