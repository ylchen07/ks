# `ks` — Unified Kubernetes Context Switcher

A fast, zero-dependency (~114 KB) Kubernetes context switcher written in pure [Ichor](https://ichorlang.org/) (`v0.31.0`).

`ks` replaces `kubeswitch` / `sk` / `skl` with a single binary that works for both **humans** (interactive `fzf` picker) and **LLMs / agents** (deterministic non-interactive matching, JSON output, and built-in `--skill` documentation).

## Features

- **Multi-cloud & local**: discovers clusters from **Azure AKS** (`az`), **AWS EKS** (`aws`), and **local kubeconfigs** (`kubectl`).
- **TOML configuration**: clean `~/.config/ks/config.toml` format (`ks config` prints a starter template).
- **Fast SQLite index cache**: caches discovered clusters in `~/.cache/ks/index.db` with per-store TTL (`refresh_after`), so switching is instant.
- **Interactive + non-interactive in one binary**:
  - `ks` (TTY) opens `fzf` with `[AKS]` / `[EKS]` / `[LOC]` tags.
  - `ks list` / `ks list --json` lists clusters without prompts.
  - `ks <exact-name>` or `ks <term1> <term2>` matches uniquely and switches directly.
- **Shell integration**: `eval "$(ks init zsh)"` (or `bash`) exports `KUBECONFIG` into your current shell automatically and cleans up previous temp kubeconfigs.
- **LLM-ready**: `ks --skill` outputs a `SKILL.md` guide explaining how agents should use `ks`.

## Install

Download a prebuilt binary from [GitHub Releases](https://github.com/ylchen07/ks/releases):

| Platform | Binary |
|---|---|
| macOS (Apple Silicon) | `ks-<version>-darwin-arm64` |
| Linux (x86-64) | `ks-<version>-linux-x64` |
| Linux (ARM64) | `ks-<version>-linux-arm64` |

```sh
# Example for macOS Apple Silicon:
curl -fsSL https://github.com/ylchen07/ks/releases/latest/download/ks-0.1.3-darwin-arm64 -o ~/.local/bin/ks
chmod +x ~/.local/bin/ks
```

### Shell Integration

Add to `~/.zshrc` (or `~/.bashrc` with `bash`):

```sh
eval "$(ks init zsh)"
```

## Configuration

Generate a starter config at `~/.config/ks/config.toml`:

```sh
mkdir -p ~/.config/ks && ks config > ~/.config/ks/config.toml
```

```toml
refresh_after = "2h"
# cache_dir = "~/.cache/ks"
# tmp_dir = "~/.kube/.ks_tmp"

[[stores]]
id = "azure-prod"
provider = "azure"             # or "aks"
subscription = "00000000-0000-0000-0000-000000000000"
# resource_group = "rg-prod"   # optional filter
# refresh_after = "1h"         # optional per-store override

[[stores]]
id = "aws-prod"
provider = "aws"               # or "eks"
region = "us-east-1"
# profile = "prod"             # optional AWS CLI profile

[[stores]]
id = "local"
provider = "local"             # or "filesystem"
path = "~/.kube/config"
```

Override the config path anytime with `--config <path>` or `KS_CONFIG`.

## Usage

```sh
ks                       # Interactive fzf picker (TTY) or list contexts (non-TTY)
ks list                  # List all discovered contexts
ks list --json           # Machine-readable JSON output
ks <name>                # Exact context match (case-sensitive)
ks <term1> <term2>       # Unique case-insensitive substring match
ks refresh               # Force cloud index refresh
ks current               # Show active KUBECONFIG and kubectl context
ks config [path]         # Print starter config.toml or resolved config path
ks init <zsh|bash>       # Print shell wrapper function
ks --skill               # Output Markdown skill guide for LLMs / agents
ks --help                # Show help
```

### Using from an LLM / Non-Interactive Shell

```sh
eval "$(ks prod eu)" && kubectl get pods -A
```

Exit codes: `0` success, `1` no contexts / no match / cloud CLI error, `2` ambiguous match (candidates printed to `stderr`).

## Runtime Requirements

- `az` CLI (only for `azure` stores, reuses your `az login` session)
- `aws` CLI (only for `aws`/`eks` stores)
- `fzf` (only for interactive selection)
- `kubectl` (for `ks current`, `local` stores, and cluster operations)

## Build from Source

No LLVM, Clang, C, or Rust toolchain needed — `make setup` pulls the self-hosted Ichor compiler locally into `./bin/ichor`:

```sh
make setup
make test
make build
```

Cross-compile all release binaries:

```sh
make dist VERSION=0.1.0
```

## License

[MIT](LICENSE)
