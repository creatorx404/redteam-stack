#!/usr/bin/env python3
"""Stdio MCP server exposing the redteam-tools Docker container to any LLM.

Pure stdlib (no jq / no third-party deps) so it runs on a bare Windows/Mac/Linux
Python. Register with any MCP client:

    "mcpServers": {
      "redteam": {
        "command": "python",
        "args": ["C:/path/to/mcp-redteam.py"]
      }
    }

Env: REDTEAM_IMAGE (default redteam-tools:latest), REDTEAM_LOG.
Speaks newline-delimited JSON-RPC (MCP). One tool: "sh".
"""
import json
import os
import subprocess
import sys

IMAGE = os.environ.get("REDTEAM_IMAGE", "redteam-tools:latest")
LOG = os.environ.get("REDTEAM_LOG", "")
TIMEOUT = int(os.environ.get("REDTEAM_TIMEOUT", "1800"))
MAX_OUT = 20000


def log(msg: str) -> None:
    if LOG:
        try:
            with open(LOG, "a", encoding="utf-8") as f:
                f.write(msg + "\n")
        except OSError:
            pass


def send(obj: dict) -> None:
    sys.stdout.write(json.dumps(obj) + "\n")
    sys.stdout.flush()


def result(rid, text, is_error=False):
    send({"jsonrpc": "2.0", "id": rid, "result": {
        "content": [{"type": "text", "text": text[:MAX_OUT]}],
        "isError": is_error}})


def docker_sh(cmd: str) -> str:
    p = subprocess.run(
        ["docker", "run", "--rm", "--network", "host", IMAGE, "bash", "-lc",
         "export PATH=/opt/redteam-tools/evil-winrm/bin:$PATH; " + cmd],
        capture_output=True, text=True, timeout=TIMEOUT,
    )
    return (p.stdout + p.stderr) or "(no output)"


TOOLS = [{
    "name": "sh",
    "description": "Run a shell command inside the redteam-tools container "
                   "(185 tools: nuclei, subfinder, httpx, gowitness, impacket, "
                   "metasploit, reconftw, ligolo, evil-winrm, seclists...).",
    "inputSchema": {"type": "object",
                    "properties": {"cmd": {"type": "string"}},
                    "required": ["cmd"]},
}]


def main() -> None:
    for line in sys.stdin:
        line = line.strip()
        if not line:
            continue
        try:
            req = json.loads(line)
        except json.JSONDecodeError:
            continue
        rid = req.get("id", 0)
        method = req.get("method", "")

        if method == "initialize":
            send({"jsonrpc": "2.0", "id": rid, "result": {
                "protocolVersion": "2024-11-05",
                "capabilities": {"tools": {}},
                "serverInfo": {"name": "redteam", "version": "1.0.0"}}})
        elif method == "ping":
            send({"jsonrpc": "2.0", "id": rid, "result": {}})
        elif method == "tools/list":
            send({"jsonrpc": "2.0", "id": rid, "result": {"tools": TOOLS}})
        elif method == "tools/call":
            try:
                cmd = (req.get("params", {}).get("arguments", {})
                       .get("cmd", ""))
                if not cmd:
                    raise ValueError("missing 'cmd'")
                log(f"sh: {cmd}")
                result(rid, docker_sh(cmd))
            except Exception as e:  # noqa: BLE001
                result(rid, f"error: {e}", is_error=True)
        # notifications (initialized, etc.) and unknown methods: ignore


if __name__ == "__main__":
    main()
