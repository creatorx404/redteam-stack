#!/usr/bin/env python3
"""Z.ai / ZAI (GLM) + MCP: give GLM-4.5 / GLM-4.6 the whole redteam-stack.

    pip install zai-sdk
    export ZAI_API_KEY=...          # from https://z.ai / bigmodel.cn
    python zai_agent.py "enumerate subdomains of example.com"

NOTE: the ZAI agents package name/API may differ slightly between versions
(zai-agents vs zai-sdk); this follows the Agents-SDK-style interface.
"""
import asyncio
import os
import sys

from zai_agents import Agent, Runner, MCPServerStdio  # type: ignore

MCP_SCRIPT = "/home/YOU/mcp-redteam.sh"   # path to mcp-redteam.sh

INSTRUCTIONS = (
    "You are a red-team operator with a shell ('sh' tool) inside a container "
    "holding 185 tools (nuclei, subfinder, httpx, gowitness, impacket, "
    "metasploit, reconftw, ligolo, evil-winrm, seclists...). Decide which "
    "tools to run, run them, and summarise findings. Only attack targets "
    "the user is authorised to test."
)


async def main(task: str) -> None:
    server = MCPServerStdio(
        name="redteam",
        params={"command": "bash", "args": [MCP_SCRIPT]},
        cache_tools_list=True,
    )
    agent = Agent(
        name="Red Team Operator",
        model=os.environ.get("ZAI_MODEL", "glm-4.6"),  # or "glm-4.5", "glm-4.5-air"
        instructions=INSTRUCTIONS,
        mcp_servers=[server],
    )
    result = await Runner.run(agent, task)
    print(result.final_output)


if __name__ == "__main__":
    asyncio.run(main(sys.argv[1] if len(sys.argv) > 1 else "nuclei -version inside the container"))
