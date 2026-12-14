#!/usr/bin/env bash
# agent-hook - lifecycle hook entry point shared by every AI agent.
#
# Each agent adapter calls this with a normalized event name and pipes the
# agent's native hook payload on stdin:
#
#   agent-hook --agent claude --event turn-end < payload.json
#
# Adapters live in the agent's own config (opencode plugin, Claude/Codex
# hooks.json, pi extension). This script normalizes their payloads, appends one
# JSON line per event to an audit log, and raises a desktop notification for the
# events worth interrupting the user for.
set -uo pipefail

agent=""
event=""
while [ "$#" -gt 0 ]; do
  case "$1" in
    --agent)
      agent="${2:-}"
      shift 2
      ;;
    --event)
      event="${2:-}"
      shift 2
      ;;
    *)
      shift
      ;;
  esac
done

if [ -z "$agent" ] || [ -z "$event" ]; then
  echo "usage: agent-hook --agent <name> --event <event>" >&2
  exit 2
fi

payload="$(cat 2>/dev/null || true)"
if [ -z "$payload" ] || ! printf '%s' "$payload" | jq -e . >/dev/null 2>&1; then
  payload='{}'
fi

get() {
  printf '%s' "$payload" | jq -r "$1 // empty" 2>/dev/null || true
}

cwd="$(get '.cwd')"
session="$(get '.session_id')"
tool="$(get '.tool_name')"
message="$(get '.message')"

project=""
if [ -n "$cwd" ]; then
  project="$(basename "$cwd")"
fi

timestamp="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/agent-hooks"
log_file="$state_dir/events.jsonl"

mkdir -p "$state_dir"

# 5 MiB で 1 世代だけローテートする
if [ -f "$log_file" ] && [ "$(wc -c <"$log_file")" -gt 5242880 ]; then
  mv -f "$log_file" "$log_file.1"
fi

jq -nc \
  --arg ts "$timestamp" \
  --arg agent "$agent" \
  --arg event "$event" \
  --arg session "$session" \
  --arg project "$project" \
  --arg tool "$tool" \
  --arg cwd "$cwd" \
  '{ts: $ts, agent: $agent, event: $event, session: $session, project: $project, tool: $tool, cwd: $cwd}' \
  >>"$log_file" 2>/dev/null || true

notify() {
  local title="$1"
  local body="$2"
  local urgency="$3"
  local safe_title safe_body
  safe_title="${title//\"/\'}"
  safe_body="${body//\"/\'}"

  if command -v notify-send >/dev/null 2>&1; then
    notify-send --app-name="agent-hook" --urgency="$urgency" \
      -h "string:x-canonical-private-synchronous:agent-hook-$agent" \
      -t 5000 "$title" "$body" >/dev/null 2>&1 || true
  elif command -v osascript >/dev/null 2>&1; then
    osascript -e "display notification \"$safe_body\" with title \"$safe_title\"" >/dev/null 2>&1 || true
  else
    printf '\a' >&2
  fi
}

case "$event" in
  turn-end)
    notify "$agent: 完了" "${message:-${project:-$PWD}}" normal
    ;;
  attention)
    notify "$agent: 確認待ち" "${message:-${project:-$PWD}}" critical
    ;;
esac

exit 0
