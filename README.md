# Kelcode DevContainer

A small, reusable development environment foundation for VS Code Dev Containers and compatible tooling.

The base image is built on the upstream Debian 13 (Trixie) Dev Container image. Language runtimes are selected per project using official Dev Container Features instead of bundling every runtime into the base.

## Included tooling

| Category | Commands |
| --- | --- |
| Build and automation | `just`, `make` |
| Source control | `git`, `git-lfs`, `gh`, `ssh` |
| Search and inspection | `rg`, `fd`, `bat`, `fzf`, `tree`, `less` |
| Data and shell quality | `jq`, `yq`, `shellcheck`, `shfmt` |
| HTTP and network diagnostics | `curl`, `http`, `dig`, `ip`, `nc`, `openssl` |
| Utilities | `hyperfine`, `rsync`, `zip`, `unzip`, `python3` |

Tools are installed from the Debian repositories. Debian's `yq` is the Python jq wrapper, not the Mike Farah Go implementation; scripts must use compatible syntax. Debian's `fdfind` and `batcat` are also exposed under their conventional command names (`fd` and `bat`) if those names are not already available.

Kubernetes, cloud tooling, language runtimes and Docker access remain project-specific.

Interactive Bash sessions for the `vscode` user include `ll` as an alias for `ls -lah --color`.

## Getting started

Once the first image release has passed CI and been published, use the following in your project's `.devcontainer/devcontainer.json`:

```json
{
  "name": "My project",
  "image": "ghcr.io/kelcode-dev/devcontainer:0.1.0",
  "remoteUser": "vscode",
  "updateRemoteUserUID": true
}
```

For local development before publication, clone this repository and run `docker build --pull -t kelcode-devcontainer:local .`, then reference that local image instead.

See [templates](templates/) for Node.js, PHP and Python configurations. Copy the appropriate JSON file into your project's `.devcontainer/devcontainer.json` and adjust runtime versions, forwarded ports and lifecycle commands.

## Optional VS Code HTTP timeout workaround

The base includes `fix-vscode-copilot-timeout`, but never executes it automatically. It modifies the bundled VS Code Server Undici client, not your application's dependencies.

After VS Code Server is installed, run inside the remote environment:

```bash
sudo fix-vscode-copilot-timeout --server-dir /vscode/vscode-server/bin/linux-x64 --timeout-ms 900000
```

Use `--timeout-ms 0` only if you deliberately want to disable the default body and header timeouts. This affects other consumers of the same bundled Undici client, not just Copilot. Explicit request/client timeouts are preserved. The script refuses unfamiliar implementations and ambiguous server installations, creates a backup, and requires a remote server restart. VS Code updates may replace the patched file. This is an unsupported workaround, not an official VS Code setting.

## Design principles

- Public tooling; private project configuration
- Non-root development user; no privileged mode or Docker socket by default
- No credentials, private endpoints or organisation-specific certificates in images
- Runtime versions, application dependencies and services belong to the consuming project
- Versioned releases rather than floating latest tags

## Releases

CI builds and smoke-tests the image and scans it for vulnerabilities, including a weekly scheduled build. Publishing is restricted to explicit semantic-version tags, such as `v0.1.0`. The first release must be validated before use. GHCR package visibility may need to be changed to public separately from repository visibility.

Initial scope: Linux amd64. ARM64 builds, signed releases and SBOM publication are follow-up work. Upstream image tags and OS packages are refreshed during builds; consumers requiring immutable inputs should pin a published image digest.

## Licence

Apache-2.0.
