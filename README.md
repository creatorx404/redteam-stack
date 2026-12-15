# redteam-stack

> **One command. 150+ red-team tools. Any LLM.**
>
> Docker-first packaging of the entire [A-poc/RedTeam-Tools](https://github.com/A-poc/RedTeam-Tools)
> arsenal (~185 installs), with a built-in **MCP server** so any LLM client —
> Claude Desktop, ZCode, Cursor, VS Code, **OpenAI (GPT / Agents SDK)**,
> **Z.ai / ZAI (GLM)** — can run the whole toolkit through a single `sh` tool.

---

## Table of contents

1. [Quick start (one click)](#1-quick-start-one-click)
2. [What's inside (~185 tools)](#2-whats-inside-185-tools)
3. [How it works (architecture)](#3-how-it-works-architecture)
4. [Integrate with any LLM](#4-integrate-with-any-llm)
   - [Claude Desktop / Claude Code](#41-claude-desktop--claude-code)
   - [ZCode](#42-zcode)
   - [Cursor](#43-cursor)
   - [VS Code (Copilot)](#44-vs-code-copilot)
   - [OpenAI — GPT-4o / o-series / Agents SDK](#45-openai--gpt-4o--o-series--agents-sdk)
   - [Z.ai / ZAI — GLM-4.5 / GLM-4.6](#46-zai--zai--glm-45--glm-46)
   - [Any other OpenAI-compatible client](#47-any-other-openai-compatible-client)
5. [Example prompts for your LLM](#5-example-prompts-for-your-llm)
6. [Verify the install](#6-verify-the-install)
7. [Caveats](#7-caveats)
8. [Repo contents](#8-repo-contents)

---

## 1. Quick start (one click)

```bash
curl -fsSL https://raw.githubusercontent.com/creatorx404/redteam-stack/main/install.sh | bash
```

What it does, in order:

| Path | Behaviour |
|---|---|
| **Docker present** | `docker pull ghcr.io/creatorx404/redteam-stack:latest` (prebuilt, ~16 GB) |
| **Pull fails** | Builds locally from this repo (~1 h) |
| **No Docker** | Native install on Kali/Debian via `setup-redteam.sh` (root) |

Try it:

```bash
docker run -it --rm redteam-tools:latest
# inside the container:
nuclei -version && gowitness -help && ls /opt/redteam-tools | head -20
```

---

## 2. What's inside (~185 tools)

| Channel | Count | Highlights |
|---|---|---|
| **apt** | 20+ | metasploit, hydra, john, crackmapexec, gobuster, feroxbuster, dnsrecon, enum4linux, veil, slowloris, bloodhound, shellter + toolchain (mingw-w64, cmake, swig, osslsigncode, 7zip, graphviz) |
| **pip / uv** | 21 | impacket, dploot, coercer, donut-shellcode, trufflehog, evil-winrm, smtp-user-enum, commix ... |
| **Go (`/root/go/bin`)** | 67 | nuclei, subzy, gowitness, metabigor, kerbrute, goshs, Freeze deps + everything reconftw's installer pulls in |
| **Git repos (`/opt/redteam-tools`)** | 54 | reconftw, Empire, Havoc, Covenant, SpiderFoot, CredMaster, SquarePhish, SeeYouCM-Thief, hoaxshell, macro_pack, donut, nanodump, chimera, ScareCrow, Mangle, linWinPwn, kbd-audio, dnscat2, NimPlant, GD-Thief, PCredz, ADFSpoof ... |
| **Binaries (`/opt/redteam-tools/binaries`)** | 14 | linpeas, lse, winPEAS (exe+bat), mimikatz, LaZagne, PingCastle, PSTools, Snaffler, ligolo-ng (proxy+agent), dismap, skanuvaty |
| **Wordlists** | — | seclists, rockyou (unpacked), dirb/nmap lists |

All paths are on `PATH` inside the container:
`/opt/redteam-tools`, `/opt/redteam-tools/binaries`, `/root/go/bin`, `/root/.local/bin`.

---

## 3. How it works (architecture)

```
+------------------------- you / your LLM client -------------------------+
|  Claude / ZCode / Cursor / VS Code / OpenAI / Z.ai (GLM) / ...          |
+------------------------------------+------------------------------------+
                                     |  MCP (stdio JSON-RPC)
                                     v
                        mcp-redteam.sh  (this repo)
                  one tool:  sh  { "cmd": "nuclei -h" }
                                     |  docker run --rm --network host
                                     v
                  +----------  redteam-tools:latest  ----------+
                  |  185 tools: nuclei, impacket, metasploit, |
                  |  reconftw, ligolo, mimikatz, seclists ... |
                  +--------------------------------------------+
```

Every LLM gets **the same single tool** — a shell inside the container — so the
entire arsenal is available to *any* model that speaks MCP (directly or via an
SDK).

---

## 4. Integrate with any LLM

Prereqs (once):

```bash
# Docker + jq are all you need
docker --version && jq --version
```

Grab the MCP server:

```bash
curl -fsSL https://raw.githubusercontent.com/creatorx404/redteam-stack/main/mcp-redteam.sh -o ~/mcp-redteam.sh
chmod +x ~/mcp-redteam.sh
```

Optional env vars: `REDTEAM_IMAGE` (default `redteam-tools:latest`),
`REDTEAM_LOG` (default `/tmp/mcp-redteam.log`).

Ready-made config files for every client below live in [`examples/`](examples/).

### 4.1 Claude Desktop / Claude Code

`~/Library/Application Support/Claude/claude_desktop_config.json` (macOS) or
`%APPDATA%\Claude\claude_desktop_config.json` (Windows) — see
[`examples/claude-desktop.json`](examples/claude-desktop.json):

```json
{
  "mcpServers": {
    "redteam": {
      "command": "bash",
      "args": ["/home/YOU/mcp-redteam.sh"]
    }
  }
}
```

Claude Code / ZCode CLI:

```bash
claude mcp add redteam -- bash /home/YOU/mcp-redteam.sh
```

### 4.2 ZCode

Add to your ZCode MCP config (`.zcode/` / settings) — same shape:

```json
{
  "mcpServers": {
    "redteam": {
      "command": "bash",
      "args": ["/home/YOU/mcp-redteam.sh"]
    }
  }
}
```

### 4.3 Cursor

`.cursor/mcp.json` in your project (or Settings → MCP globally):

```json
{
  "mcpServers": {
    "redteam": {
      "command": "bash",
      "args": ["/home/YOU/mcp-redteam.sh"]
    }
  }
}
```

### 4.4 VS Code (Copilot)

`.vscode/mcp.json` — see [`examples/vscode-mcp.json`](examples/vscode-mcp.json):

```json
{
  "servers": {
    "redteam": {
      "type": "stdio",
      "command": "bash",
      "args": ["/home/YOU/mcp-redteam.sh"]
    }
  }
}
```

### 4.5 OpenAI — GPT-4o / o-series / Agents SDK

**Python (Agents SDK)** — the cleanest way to wire the container into any
OpenAI model. Full runnable script in
[`examples/openai_agent.py`](examples/openai_agent.py):

```bash
pip install openai-agents
export OPENAI_API_KEY=sk-...
python examples/openai_agent.py "recon example.com with nuclei and gowitness"
```

Core of it:

```python
from agents import Agent, Runner, MCPServerStdio

server = MCPServerStdio(
    name="redteam",
    params={"command": "bash", "args": ["/home/YOU/mcp-redteam.sh"]},
    cache_tools_list=True,
)

agent = Agent(
    name="Red Team Operator",
    model="gpt-4o",                      # or "o3-mini", "gpt-4.1", ...
    instructions="You are a red-team operator. Use the sh tool to run "
                 "recon/exploitation tools inside the container. Always "
                 "confirm targets are in scope before attacking.",
    mcp_servers=[server],
)

result = Runner.run_sync(agent, "run nuclei and gowitness against example.com")
print(result.final_output)
```

**Node (OpenAI Agents JS + MCP SDK)**:

```ts
import { Client } from "@modelcontextprotocol/sdk/client/index.js";
import { StdioClientTransport } from "@modelcontextprotocol/sdk/client/stdio.js";

const transport = new StdioClientTransport({
  command: "bash",
  args: ["/home/YOU/mcp-redteam.sh"],
});
const client = new Client({ name: "redteam", version: "1.0" }, {});
await client.connect(transport);
const tools = await client.listTools(); // -> [{ name: "sh", ... }]
```

**ChatGPT (web)** requires a *streamable-HTTP* endpoint, not stdio. Bridge it:

```bash
pipx install mcp-proxy
# expose the stdio server on a local HTTP port:
mcp-proxy --host 0.0.0.0 --port 8080 -- bash /home/YOU/mcp-redteam.sh
```

Then in ChatGPT → Settings → Connectors → *Add a custom connector* → point it
at `http://your-host:8080/mcp`.

### 4.6 Z.ai / ZAI — GLM-4.5 / GLM-4.6

**Python (ZAI Agents SDK)** — GLM models are natively MCP-aware. Full script in
[`examples/zai_agent.py`](examples/zai_agent.py):

```bash
pip install zai-sdk
export ZAI_API_KEY=...          # from https://z.ai / bigmodel.cn
python examples/zai_agent.py "enumerate subdomains of example.com"
```

Core of it:

```python
import asyncio
from zai_agents import Agent, Runner, MCPServerStdio

server = MCPServerStdio(
    name="redteam",
    params={"command": "bash", "args": ["/home/YOU/mcp-redteam.sh"]},
    cache_tools_list=True,
)

async def main(task: str):
    agent = Agent(
        name="Red Team Operator",
        model="glm-4.6",           # or "glm-4.5", "glm-4.5-air" ...
        instructions="You are a red-team operator. Use the sh tool to run "
                     "tools inside the container. Verify targets are in scope.",
        mcp_servers=[server],
    )
    result = await Runner.run(agent, task)
    print(result.final_output)

asyncio.run(main("run nuclei and gowitness against example.com"))
```

**GLM desktop / web (Z.ai chat)**: use the same `mcp-proxy` HTTP bridge as in
4.5, then add the streamable-HTTP endpoint (`http://your-host:8080/mcp`) as an
MCP server in the Z.ai / GLM app's tool settings.

### 4.7 Any other OpenAI-compatible client

If your client speaks plain OpenAI REST (not MCP), wrap the container with a
tiny function-calling loop — see
[`examples/openai_compatible.py`](examples/openai_compatible.py). It works with
**any** base URL, so the same file drives OpenAI, Z.ai (GLM), Together,
Groq, Ollama, LM Studio, vLLM:

```bash
pip install openai
# OpenAI:
export LLM_BASE_URL=https://api.openai.com/v1  LLM_MODEL=gpt-4o  OPENAI_API_KEY=sk-...
# Z.ai / ZAI (GLM):
export LLM_BASE_URL=https://api.z.ai/api/paas/v4  LLM_MODEL=glm-4.6  ZAI_API_KEY=...
# Local:
export LLM_BASE_URL=http://localhost:11434/v1  LLM_MODEL=qwen3:32b  OPENAI_API_KEY=ollama

python examples/openai_compatible.py "recon example.com"
```

The script registers one function (`sh`) backed by `docker run ... bash -lc`,
so **any OpenAI-compatible model instantly gets all 185 tools**.

---

## 5. Example prompts for your LLM

Once wired up, just talk to your model:

- *"Run a full recon pass on `target.com` — subfinder, httpx, nuclei, gowitness screenshots."*
- *"Enumerate SMB on 192.168.1.0/24 with enum4linux and crackmapexec (guest/null sessions)."*
- *"Build a ligolo-ng proxy setup and print the agent command for the target."*
- *"Spray these creds against the target's WinRM with evil-winrm, then run SharpUp via donut."*
- *"Analyse this AD bloodhound dump and suggest the shortest path to Domain Admin."*

---

## 6. Verify the install

```bash
docker run --rm redteam-tools:latest bash -lc '
  echo "git repos:  $(ls /opt/redteam-tools | wc -l)"
  echo "binaries:   $(ls /opt/redteam-tools/binaries | wc -l)"
  echo "go tools:   $(ls /root/go/bin | wc -l)"
  echo "pip/uv:     $(ls /root/.local/bin | wc -l)"
  which nuclei gowitness evil-winrm impacket-secretsdump'
```

Expected: ~54 / 14 / 67 / 21 and all four binaries resolving.

MCP smoke test (no LLM needed):

```bash
printf '%s\n%s\n' \
  '{"jsonrpc":"2.0","id":1,"method":"tools/list"}' \
  '{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"sh","arguments":{"cmd":"nuclei -version"}}}' \
  | bash ~/mcp-redteam.sh
```

---

## 7. Caveats

- `merlin` server download 404s upstream — skipped.
- `gitrob` is broken upstream (Go API change) — source only.
- `adidnsdump` is not on PyPI — use the repo version.
- Rubeus, SharpUp, Certify, Seatbelt etc. are **Windows** tools: source is
  cloned (mingw-w64 included) but must be compiled for Windows targets.
- Brute Ratel is paid and not included.
- **Only attack targets you are authorised to attack.** This stack is for
  authorised red-team / pentest engagements.

---

## 8. Repo contents

| File | Purpose |
|---|---|
| `install.sh` | One-click installer (GHCR pull → local build → native fallback) |
| `Dockerfile` | `kalilinux/kali-rolling` + full toolchain |
| `setup-redteam.sh` | Native installer (sections 0–7, logs to `/var/log/redteam-setup.log`) |
| `mcp-redteam.sh` | Stdio MCP server wrapping the container for LLM clients |
| `examples/claude-desktop.json` | Claude Desktop / ZCode / Cursor config |
| `examples/vscode-mcp.json` | VS Code Copilot config |
| `examples/openai_agent.py` | OpenAI Agents SDK + MCP (GPT-4o / o-series) |
| `examples/zai_agent.py` | Z.ai / ZAI (GLM-4.5 / 4.6) + MCP |
| `examples/openai_compatible.py` | Any OpenAI-compatible endpoint (OpenAI, Z.ai, Ollama, ...) |
| `.github/workflows/docker.yml` | Auto-build & push image to GHCR on every push to `main` |

GitHub Actions builds `ghcr.io/creatorx404/redteam-stack:latest` automatically — no
local build needed after the first push.
