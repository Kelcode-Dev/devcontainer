FROM mcr.microsoft.com/devcontainers/base:trixie

LABEL org.opencontainers.image.source="https://github.com/Kelcode-Dev/devcontainer" \
      org.opencontainers.image.description="Kelcode shared development container" \
      org.opencontainers.image.licenses="Apache-2.0"

USER root
RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get upgrade -y --with-new-pkgs --no-install-recommends \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        ca-certificates curl git git-lfs jq ripgrep unzip zip python3 openssh-client less \
        just make shellcheck shfmt tree fd-find bat fzf gh hyperfine httpie yq \
        dnsutils iproute2 netcat-openbsd openssl rsync \
    && (command -v fd >/dev/null || ln -s /usr/bin/fdfind /usr/local/bin/fd) \
    && (command -v bat >/dev/null || ln -s /usr/bin/batcat /usr/local/bin/bat) \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

COPY --chmod=0755 scripts/fix-vscode-copilot-timeout /usr/local/bin/fix-vscode-copilot-timeout
USER vscode
RUN printf "\n# Kelcode shell aliases\nalias ll='ls -lah --color'\n" >> /home/vscode/.bashrc
