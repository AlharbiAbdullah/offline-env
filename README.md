# Dev Environment Setup (Ubuntu)

Reproducible setup for a fresh **Ubuntu 24.04** box with a local AI coding
stack. The primary path is a **clean online install** — run one script and go.
Offline caching (for an air-gapped box later) is kept as an **optional**
secondary path at the bottom.

All install scripts use `apt` + official vendor repositories (Docker, Microsoft,
NodeSource, Astral, Ollama).

## Quick start

```bash
git clone <this-repo> && cd offline-env
./setup.sh                 # install everything (no model download)
# or
./setup.sh --with-models   # also pull the Ollama models (~34 GB)
```

Then open a **new shell** (so `~/.local/bin` is on `PATH` and your `docker`
group membership applies), and verify:

```bash
./scripts/09_verify_setup.sh
```

## Architecture

```
┌─────────────────────────────────────────────────┐
│                  Ubuntu Box                      │
│                                                  │
│  ┌──────────────┐   ┌────────────────────────┐  │
│  │   Ollama     │   │      VS Code           │  │
│  │ (LLM Server) │◄──│  + Continue.dev        │  │
│  │ localhost:   │   │  (autocomplete + chat) │  │
│  │   11434      │   └────────────────────────┘  │
│  └──────┬───────┘                                │
│         │            ┌────────────────────────┐  │
│         ├───────────►│  OpenCode (CLI agent)  │  │
│         │            └────────────────────────┘  │
│         │            ┌────────────────────────┐  │
│         └───────────►│  Aider (CLI agent)     │  │
│                      └────────────────────────┘  │
│                                                  │
│  ┌──────────────┐                                │
│  │   Docker     │   Python · Node · uv · git     │
│  │   Engine     │   ripgrep · fd · jq            │
│  └──────────────┘                                │
└─────────────────────────────────────────────────┘
```

## Reference hardware

The model choices below assume roughly this machine — adjust the model list in
`scripts/08_pull_models.sh` for your actual RAM/VRAM.

| Component | Spec |
|-----------|------|
| Machine   | ASUS ROG Strix G16 (G614JIR) |
| CPU       | Intel Core i9-14900HX (24 cores) |
| RAM       | 32 GB |
| GPU       | NVIDIA RTX 4070 (8 GB VRAM) |
| Storage   | 1 TB |
| OS        | Ubuntu 24.04 LTS |

## Models (Qwen family)

| Model | Size | Role | Speed |
|-------|------|------|-------|
| qwen3.5:4b | 3.4 GB | Fast reasoning, quick questions | Fast (fits GPU) |
| qwen3.5:9b | 6.6 GB | Fast coding, autocomplete | Fast (fits GPU) |
| qwen3.5:35b | 24 GB | Best coding + reasoning | Slow (mostly CPU) |
| nomic-embed-text | 274 MB | Embeddings for search/RAG | Instant |

Total disk: ~34 GB. No accounts required — all inference runs locally via Ollama.
Verify tags at <https://ollama.com/library> before pulling; adjust the list in
`scripts/08_pull_models.sh` for your hardware.

## What gets installed

| # | Component | Script | How |
|---|-----------|--------|-----|
| 7 | Dev tools — Python 3.12, Node LTS, uv, git, ripgrep, fd, jq | `scripts/07_install_devtools.sh` | apt + NodeSource + Astral |
| 1 | Ollama (LLM runtime) | `scripts/01_install_ollama.sh` | official `install.sh` |
| 5 | Docker Engine + Compose | `scripts/05_install_docker.sh` | official Docker apt repo |
| 2 | VS Code + Continue.dev | `scripts/02_install_vscode.sh` | Microsoft apt repo |
| 3 | OpenCode (CLI agent) | `scripts/03_install_opencode.sh` | official installer |
| 4 | Aider (CLI agent) | `scripts/04_install_aider.sh` | pipx |

Configs live in `configs/` and are copied into place by the scripts:
`continue/config.json`, `opencode/opencode.json`, `aider/.aider.conf.yml` — all
point at Ollama on `localhost:11434`.

## Manual / step-by-step (instead of `setup.sh`)

```bash
./scripts/07_install_devtools.sh    # Python, Node, git, uv first
./scripts/01_install_ollama.sh
./scripts/05_install_docker.sh
./scripts/02_install_vscode.sh
./scripts/03_install_opencode.sh
./scripts/04_install_aider.sh
./scripts/08_pull_models.sh         # download the LLMs (~34 GB)
./scripts/09_verify_setup.sh        # check everything
```

## GPU (optional but recommended)

For GPU acceleration with the NVIDIA card, install the driver before Ollama:

```bash
sudo ubuntu-drivers install         # auto-pick the right driver, then reboot
# or: sudo apt-get install -y nvidia-driver-550
```

Ollama's installer pulls the CUDA runtime but not the kernel driver. Without a
driver, everything still works on CPU (the 35B model just runs slowly).

## Notes

- VS Code comes from Microsoft's apt repo, so Marketplace extensions work.
- `aider` and `opencode` install into `~/.local/bin` — open a new shell (or
  `source ~/.bashrc`) after setup so they are on `PATH`.
- Docker adds you to the `docker` group; log out/in or run `newgrp docker`.

## Troubleshooting

**`apt-get update` fails with `Hash Sum mismatch`** (often on a
`*-updates/universe` index). This is a transient Ubuntu mirror mid-sync — the
`Release` file points at an index hash the mirror is still serving stale. It is
not a problem with these scripts. Fixes, in order:

```bash
# 1. Just retry — it usually clears within minutes:
sudo apt-get update

# 2. If it persists, clear the cache and retry:
sudo rm -rf /var/lib/apt/lists/* && sudo apt-get clean && sudo apt-get update

# 3. Still stuck? Bypass by-hash fetching (pulls the canonical index path):
sudo apt-get update -o Acquire::By-Hash=no
```

To make every apt call in the run skip by-hash (e.g. before `./setup.sh`):

```bash
echo 'Acquire::By-Hash "no";' | sudo tee /etc/apt/apt.conf.d/99no-by-hash
```

Remove that file once the mirror recovers — by-hash is the safer default.

**A VS Code extension was skipped** (`SKIPPED` in the install output) — a
transient Marketplace stall tripped the per-extension timeout. Re-run
`./scripts/02_install_vscode.sh`; it is idempotent and will pick up the rest.

---

## Optional: offline / air-gap prep

Only needed if this box will **lose internet later** (air-gapped). Skip
entirely for a normal connected dev box. Pre-cache dependencies while online,
then install them with no network.

### Cache while online

```bash
./scripts/10_cache_docker_images.sh    # docker save → docker_cache/*.tar
# edit requirements_offline.txt first:
./scripts/12_cache_python_packages.sh  # pip download → python_cache/*.whl
```

### Install from cache (no internet)

```bash
./scripts/11_load_docker_images.sh     # docker load
./scripts/13_install_from_cache.sh     # pip install --no-index
```

### Strategy

| Tool | Online (cache) | Offline (install) |
|------|---------------|-------------------|
| Python | `pip download` into `python_cache/` | `pip install --no-index --find-links=python_cache/` |
| Docker | `docker save` into `docker_cache/` | `docker load` from `.tar` files |
| Ollama | `ollama pull` (stored in `~/.ollama`) | Already local, just works |

### USB supply chain (feeding an air-gapped box)

Add things from **any** online machine via USB. The air-gapped box never goes online.

```bash
# On any online machine — prepare the USB:
./scripts/usb_prepare.sh /media/usb python requests httpx sqlalchemy
./scripts/usb_prepare.sh /media/usb ollama qwen3.5:9b
./scripts/usb_prepare.sh /media/usb docker postgres:16-alpine
./scripts/usb_prepare.sh /media/usb vscode ms-python.python

# On the air-gapped box — install from the USB:
./scripts/usb_install.sh /media/usb all
```

Notes:
- The online machine does not need to be yours — any computer with internet works.
- Ollama / Docker must be installed on the online machine to pull models / images.
- Python wheels are platform-specific (Linux x86_64).

### Pre-flight checklist (before disconnecting)

- [ ] `./scripts/09_verify_setup.sh` passes
- [ ] Ollama models downloaded
- [ ] VS Code extensions installed
- [ ] Python packages cached in `python_cache/`
- [ ] Docker images cached in `docker_cache/`
- [ ] Git repos cloned
- [ ] Project dependencies tested offline
