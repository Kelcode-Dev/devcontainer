#!/usr/bin/env bash
set -euo pipefail
docker run --rm "$1" bash -ec '
  test "$(id -un)" = vscode
  test "$(id -u)" -ne 0
  . /etc/os-release
  test "$VERSION_CODENAME" = trixie
  for cmd in git git-lfs curl jq rg unzip zip python3 ssh less fix-vscode-copilot-timeout \
      just make shellcheck shfmt tree fd bat fzf gh hyperfine http yq dig ip nc openssl rsync; do
    command -v "$cmd" >/dev/null
  done
  just --version
  fd --version
  bat --version
  printf "example: 42\\n" | yq -e ".example == 42" >/dev/null
  fix-vscode-copilot-timeout --help >/dev/null
'
docker run --rm "$1" bash -ic '[[ ${BASH_ALIASES[ll]} == "ls -lah --color" ]]'
