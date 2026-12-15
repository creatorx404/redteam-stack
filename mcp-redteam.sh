#!/bin/bash
# Minimal stdio MCP server exposing the redteam-tools container to any LLM client.
# Speaks newline-delimited JSON-RPC (MCP). Tools: "sh" (run a command in the container).
# Register with any MCP client (Claude Desktop, ZCode, Cursor, ...) e.g.:
#   mcpServers: { "redteam": { "command": "bash", "args": ["/path/to/mcp-redteam.sh"] } }
IMAGE="${REDTEAM_IMAGE:-redteam-tools:latest}"
LOG="${REDTEAM_LOG:-/tmp/mcp-redteam.log}"

log() { printf '%s %s\n' "$(date -Is 2>/dev/null)" "$*" >>"$LOG" 2>/dev/null; }

send() { printf '%s\n' "$1"; }

tool_result() { # $1 = text
  send "{\"jsonrpc\":\"2.0\",\"id\":$RID,\"result\":{\"content\":[{\"type\":\"text\",\"text\":$(jq -Rs . <<<"$1")],\"isError\":${2:-false}}}"
}

handle_call() {
  local name args
  name=$(jq -r '.params.name // empty')
  args=$(jq -r '.params.arguments.cmd // .params.arguments.command // ""')
  case "$name" in
    sh|run)
      local out
      out=$(docker run --rm --network host -v "$HOME/.zcode/redteam-shared:/shared" "$IMAGE" bash -lc "$args" 2>&1 | head -c 20000)
      tool_result "$out"
      ;;
    *)
      send "{\"jsonrpc\":\"2.0\",\"id\":$RID,\"error\":{\"code\":-32601,\"message\":\"unknown tool: $name\"}}"
      ;;
  esac
}

while IFS= read -r line; do
  [ -z "$line" ] && continue
  RID=$(jq -r '.id // 0' <<<"$line") ; : "${RID:=0}"
  case "$(jq -r '.method // ""' <<<"$line")" in
    initialize)
      send "{\"jsonrpc\":\"2.0\",\"id\":$RID,\"result\":{\"protocolVersion\":\"2024-11-05\",\"capabilities\":{\"tools\":{}},\"serverInfo\":{\"name\":\"redteam\",\"version\":\"1.0.0\"}}}"
      ;;
    notifications/*) : ;;
    ping) send "{\"jsonrpc\":\"2.0\",\"id\":$RID,\"result\":{}}" ;;
    tools/list)
      send "{\"jsonrpc\":\"2.0\",\"id\":$RID,\"result\":{\"tools\":[{\"name\":\"sh\",\"description\":\"Run a shell command inside the redteam-tools container\",\"inputSchema\":{\"type\":\"object\",\"properties\":{\"cmd\":{\"type\":\"string\"}},\"required\":[\"cmd\"]}}}]}}"
      ;;
    tools/call) handle_call ;;
    *) : ;;
  esac
done
