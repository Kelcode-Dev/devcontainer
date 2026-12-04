#!/usr/bin/env bash
set -euo pipefail
docker run --rm "$1" bash -ec '
  test "$(id -un)" = vscode
  test "$(id -u)" -ne 0
  for cmd in git git-lfs curl jq rg unzip zip python3 ssh fix-vscode-copilot-timeout; do
    command -v "$cmd" >/dev/null
  done
  fix-vscode-copilot-timeout --help >/dev/null
'
