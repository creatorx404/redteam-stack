#!/usr/bin/env python3
"""OpenAI Agents SDK + MCP: give GPT-4o / o-series the whole redteam-stack.

    pip install openai-agents
    export OPENAI_API_KEY=sk-...
    python openai_agent.py "recon example.com with nuclei and gowitness"
"""
import sys

from agents import Agent, Runner, MCPServerStdio

MCP_SCRIPT = "/home/YOU/mcp-redteam.sh"   # path to mcp-redteam.sh

INSTRUCTIONS = (
    "You are a red-team operator with a shell ('sh' tool) inside a container "
    "holding 185 tools (nuclei, subfinder, httpx, gowitness, impacket, "
    "metasploit, reconftw, ligolo, evil-winrm, seclists...). Decide which "
    "tools to run, run them, and summarise findings. Only attack targets "
    "the user is authorised to test."
)


def main(task: str) -> None:
    server = MCPServerStdio(
        name="redteam",
        params={"command": "bash", "args": [MCP_SCRIPT]},
        cache_tools_list=True,
    )
    agent = Agent(
        name="Red Team Operator",
        model="gpt-4o",  # or "o3-mini", "gpt-4.1", ...
        instructions=INSTRUCTIONS,
        mcp_servers=[server],
    )
    with server:
        result = Runner.run_sync(agent, task)
        print(result.final_output)


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "nuclei -version inside the container")
