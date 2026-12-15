#!/usr/bin/env python3
"""Any OpenAI-compatible LLM + the redteam-stack container, no MCP needed.

Works with any /v1/chat/completions endpoint: OpenAI, Z.ai (GLM),
Together, Groq, Ollama, LM Studio, vLLM...

    pip install openai

    # OpenAI:
    export LLM_BASE_URL=https://api.openai.com/v1  LLM_MODEL=gpt-4o  OPENAI_API_KEY=sk-...
    # Z.ai / ZAI (GLM):
    export LLM_BASE_URL=https://api.z.ai/api/paas/v4  LLM_MODEL=glm-4.6  ZAI_API_KEY=...
    # Local (Ollama):
    export LLM_BASE_URL=http://localhost:11434/v1  LLM_MODEL=qwen3:32b  OPENAI_API_KEY=ollama

    python openai_compatible.py "recon example.com"
"""
import json
import os
import subprocess
import sys

from openai import OpenAI

IMAGE = os.environ.get("REDTEAM_IMAGE", "redteam-tools:latest")
MODEL = os.environ.get("LLM_MODEL", "gpt-4o")
BASE = os.environ.get("LLM_BASE_URL", "https://api.openai.com/v1")

client = OpenAI(base_url=BASE)

TOOLS = [{
    "type": "function",
    "function": {
        "name": "sh",
        "description": "Run a shell command inside the redteam-tools container "
                       "(185 tools: nuclei, subfinder, httpx, gowitness, impacket, "
                       "metasploit, reconftw, ligolo, evil-winrm, seclists...).",
        "parameters": {
            "type": "object",
            "properties": {"cmd": {"type": "string"}},
            "required": ["cmd"],
        },
    },
}]

SYSTEM = ("You are a red-team operator. Use the sh tool to run tools inside "
          "the container. Only attack targets the user is authorised to test.")


def sh(cmd: str) -> str:
    out = subprocess.run(
        ["docker", "run", "--rm", "--network", "host", IMAGE, "bash", "-lc", cmd],
        capture_output=True, text=True, timeout=1800,
    )
    return (out.stdout + out.stderr)[:20000]


def main(task: str) -> None:
    msgs = [{"role": "system", "content": SYSTEM}, {"role": "user", "content": task}]
    for _ in range(15):  # tool-call loop
        r = client.chat.completions.create(
            model=MODEL, messages=msgs, tools=TOOLS,
        )
        m = r.choices[0].message
        msgs.append(m.model_dump())
        if not m.tool_calls:
            print(m.content)
            return
        for tc in m.tool_calls:
            cmd = json.loads(tc.function.arguments)["cmd"]
            print(f"$ {cmd}", file=sys.stderr)
            out = sh(cmd)
            msgs.append({"role": "tool", "tool_call_id": tc.id, "content": out})
    print("(stopped after 15 tool rounds)")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "nuclei -version")
