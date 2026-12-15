# redteam-stack

One-click, Docker-first packaging of the 150+ tools from
[A-poc/RedTeam-Tools](https://github.com/A-poc/RedTeam-Tools), plus a tiny MCP
server so **any LLM client** (Claude Desktop, ZCode, Cursor, ...) can drive the
whole toolkit with a shell tool.

## One-click install

```bash
curl -fsSL https://raw.githubusercontent.com/Asad/redteam-stack/main/install.sh | bash
```

- With **Docker** present: pulls the prebuilt image from GHCR (falls back to a
  local ~1 h build).
- Without Docker: native install on Kali / Debian-ish via `setup-redteam.sh`
  (needs root/sudo).

Then:

```bash
docker run -it --rm redteam-tools:latest
```

## What's inside (~185 installs)

- **apt**: gobuster, feroxbuster, dnsrecon, enum4linux, metasploit, hydra, john,
  crackmapexec, veil, slowloris, bloodhound, shellter + build toolchain
  (mingw-w64, cmake, swig, osslsigncode, 7zip...)
- **pip**: impacket, dploot, coercer, donut-shellcode, trufflehog, evil-winrm,
  smtp-user-enum...
- **Go (67 binaries)**: nuclei, subzy, gowitness, metabigor, kerbrute, goshs,
  Freeze deps, plus everything reconftw's installer pulls in
- **Git repos (54)**: reconftw, Empire, Havoc, Covenant, SpiderFoot, CredMaster,
  SquarePhish, hoaxshell, macro_pack, donut, nanodump, chimera, ScareCrow,
  Mangle, linWinPwn, kbd-audio, dnscat2, NimPlant, GD-Thief...
- **Binaries (14)**: linpeas, lse, winPEAS (exe+bat), mimikatz, LaZagne,
  PingCastle, PSTools, Snaffler, ligolo-ng (proxy+agent), dismap, skanuvaty
- **Wordlists**: seclists, rockyou (unpacked), dirb/nmap lists

Layout: `/opt/redteam-tools` (repos), `/opt/redteam-tools/binaries`,
`/root/go/bin`, `/root/.local/bin` â€” all on `PATH`.

## Integrate with any LLM (MCP)

`mcp-redteam.sh` is a dependency-free stdio MCP server (needs `docker` + `jq`)
that exposes one tool, `sh`, which runs commands inside the container.

Claude Desktop / ZCode / Cursor config:

```json
{
  "mcpServers": {
    "redteam": {
      "command": "bash",
      "args": ["/path/to/mcp-redteam.sh"]
    }
  }
}
```

Optionally set `REDTEAM_IMAGE` (default `redteam-tools:latest`) or
`REDTEAM_LOG`. Then ask your LLM things like *"run nuclei and gowitness against
example.com"* and it will execute them in the container.

## Caveats

- `merlin` server download 404s upstream â€” skipped.
- `gitrob` is broken upstream (Go API change) â€” source only.
- `adidnsdump` is not on PyPI â€” use the repo version.
- Rubeus, SharpUp, Certify, Seatbelt etc. are **Windows** tools: source is
  cloned (mingw-w64 included) but they must be compiled for Windows targets.
- Brute Ratel is paid and not included.

## Repo contents

| File | Purpose |
|---|---|
| `install.sh` | One-click installer (GHCR pull â†’ local build â†’ native fallback) |
| `Dockerfile` | `kalilinux/kali-rolling` + full toolchain |
| `setup-redteam.sh` | Native installer (sections 0â€“7, logs to `/var/log/redteam-setup.log`) |
| `mcp-redteam.sh` | Stdio MCP server wrapping the container for LLM clients |
| `.github/workflows/docker.yml` | Auto-build & push image to GHCR on every push to `main` |

GitHub Actions builds `ghcr.io/Asad/redteam-stack:latest` automatically â€”
no local build needed after the first push.
