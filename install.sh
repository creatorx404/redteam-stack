#!/bin/bash
# One-click installer for the RedTeam-Tools stack (github.com/A-poc/RedTeam-Tools)
# Usage:  curl -fsSL https://raw.githubusercontent.com/creatorx404/redteam-stack/main/install.sh | bash
set -eu
REPO_RAW="https://raw.githubusercontent.com/creatorx404/redteam-stack/main"

echo "==> Installing the RedTeam-Tools stack (150+ tools)"
if ! command -v docker >/dev/null 2>&1; then
  echo "docker not found - falling back to native install."
  curl -fsSL "$REPO_RAW/setup-redteam.sh" -o setup-redteam.sh
  sudo bash setup-redteam.sh
  exit 0
fi

echo "==> Pulling prebuilt image from GHCR (fallback: build locally)"
if ! docker pull ghcr.io/creatorx404/redteam-stack:latest; then
  echo "==> Prebuilt image not available - building locally (~1 h)"
  docker build -t redteam-tools:latest "$(dirname "$0")" 2>/dev/null || {
    curl -fsSL "$REPO_RAW/Dockerfile" -o Dockerfile
    curl -fsSL "$REPO_RAW/setup-redteam.sh" -o setup-redteam.sh
    docker build -t redteam-tools:latest .
  }
fi
docker tag ghcr.io/creatorx404/redteam-stack:latest redteam-tools:latest 2>/dev/null || true
echo "==> Done. Try it:  docker run -it --rm redteam-tools:latest"
