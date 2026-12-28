<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="./docs/media/hero-banner-dark.svg"/>
    <source media="(prefers-color-scheme: light)" srcset="./docs/media/hero-banner-light.svg"/>
    <img src="./docs/media/hero-banner-light.svg" alt="Aether — Native Blood Execution Harness Built for Agent Swarms" width="100%"/>
  </picture>
</p>

<p align="center">
  <a href="https://github.com/207studio-oss/aether/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/207studio-oss/aether/ci.yml?branch=main&style=flat-square&label=CI&labelColor=191918&color=4A7C59" alt="CI"/></a>
  <img src="https://img.shields.io/badge/Blood-0.0.22-D97757?style=flat-square&labelColor=191918" alt="Blood 0.0.22"/>
  <img src="https://img.shields.io/badge/Tests-736%20macOS%20%7C%20736%20Linux-4A7C59?style=flat-square&labelColor=191918" alt="736 macOS and 736 Linux Tests Pass"/>
  <img src="https://img.shields.io/badge/Turn--0-202%20tok-D97757?style=flat-square&labelColor=191918" alt="202 Turn-0 Tokens"/>
  <img src="https://img.shields.io/badge/Cold%20Start-0.79%20ms%20Linux-7A756B?style=flat-square&labelColor=191918" alt="0.79 ms Linux Cold Start"/>
  <img src="https://img.shields.io/badge/Idle%20RSS-3.3%E2%80%933.8%20MB-7A756B?style=flat-square&labelColor=191918" alt="3.3-3.8 MB Idle RSS"/>
  <a href="./LICENSE"><img src="https://img.shields.io/badge/License-MIT-7A756B?style=flat-square&labelColor=191918" alt="MIT License"/></a>
  <a href="https://207studio-oss.github.io/aether/"><img src="https://img.shields.io/badge/Live%20Explorer-GitHub%20Pages-D97757?style=flat-square&labelColor=191918" alt="Interactive Dashboard"/></a>
</p>

<p align="center">
  <a href="#launch-film-directed--visually-audited-by-claude-mythos-52-on-aether">Launch Film</a> ·
  <a href="#why-a-swarm-harness-not-a-human-cli">Why Swarm Harness</a> ·
  <a href="#1-openai-models-codex-cli-01774--01790-vs-aether-72-controlled-runs--12-task-subset">Codex Benchmarks</a> ·
  <a href="#2-anthropic-claude-sonnet-5-5-stock-vs-wrapper-vs-native-36-controlled-runs">Claude Benchmarks</a> ·
  <a href="#quickstart-30-seconds">Quickstart</a> ·
  <a href="#architecture-multimodal--security">Architecture</a> ·
  <a href="#documentation">Docs</a>
</p>

> **When tokens are abundant, the bottleneck isn't the model — it's your local machine's RAM, CPU, and process table.**  
> **Aether (`aether`) is a native [Blood](https://github.com/anomalyco/blood) execution harness built from the ground up for autonomous multi-agent swarms.**  
> While human-facing coding CLIs spin up ~158–524 MB per worker and burn ~18,000–20,400 input tokens on Turn-0, Aether `v0.2.0` compiles to a **4.38 MiB** macOS arm64 (**5.05 MiB** Linux x86_64, **6.12 MiB** Windows x64) native binary, boots in **0.79 ms** on Linux (**3.3–3.8 MB** idle RSS), holds **10 concurrent live `aether serve` sessions in ~7.6–9.4 MB peak RSS** (**32 idle `aether serve` daemons in ~113.6 MiB total**), and uses a **197-token** estimated Turn-0 footprint. In controlled **108-run Aider Polyglot benchmarks** (historical `311bfa9` suite), Aether matched **36/36** Codex parity with **11.41x fewer input tokens** (**12.35x** on `gpt-6.3-astra`), **6.08x lower RAM**, and **1.57x faster** wall time.

**[Interactive Benchmark Explorer + Launch Film ->](https://207studio-oss.github.io/aether/)** · **[CLI & Operator Guide ->](./docs/CLI.md)** · **[Raw Benchmark Records ->](./bench/results/README.md)** · **[Full Methodology ->](./docs/BENCHMARKS.md)** · **[Architecture ->](./ARCHITECTURE.md)** · **[Security Model ->](./SECURITY.md)**

---

## Launch Film (Directed & Visually Audited by Claude Mythos 5.2 on Aether)

<p align="center">
  <a href="https://207studio-oss.github.io/aether/"><img src="./docs/assets/hero-poster.png" alt="Aether Launch Film Poster — Built for agent swarms, not humans." width="100%"/></a>
</p>

> Editorial motion graphic (`67.5s`, 1920×1080 30fps H.264 BT.709 + 48 kHz AAC) directed, rendered, and visually self-audited by **Claude Mythos 5.2** running inside `aether wrap-claude` (`311bfa9`, Kernel OS Seatbelt + `--done-check`), with studio narration & sound design via ElevenLabs ([`docs/assets/aether-launch.mp4`](./docs/assets/aether-launch.mp4)).

---

## Why a Swarm Harness, Not a Human CLI

| Dimension | Human-Facing Coding CLI | **Aether Swarm Harness (`311bfa9`)** |
| :--- | :--- | :--- |
| **Turn-0 `"OK"` Overhead** | `17,952`–`20,427` tok stripped (`21k`–`33k` default) | **`202` tok** OpenAI (`88.9×`↓) · **`1,407` tok** `wrap-claude` (`14.5×`↓) |
| **Process Footprint (16 Workers)** | `158`–`437 MB` RSS each (`~2.5`–`7.0 GB` idle/task) | **`2.33 ms`** boot · **`3.94 MB`** idle (`~63 MB` for 16) · **`21.5 MB`** Python |
| **Tool Surface & Domain Logic** | 15+ interactive chat/UI tools & repo heuristics | **Single `exec` tool** · **0 lines** of git/cargo domain special-cases |
| **Isolation & Concurrency** | Shared chat histories & host filesystem exposure | **Per-run isolated ledger (`note`)**, detached **`bg` jobs**, **OS Seatbelt** |
| **Completion Verification** | Agent self-declares "done" | **Deterministic `--done-check`** supervisor gate + persistent `--resume` |
| **Outage & Pool Resilience** | Single 503 / expired account aborts long runs | **Mid-stream 503 retry (`retry-after`)** + **401/403 3600s pool quarantine** |

---

## Turn-0 Overhead Probe (`"Reply with exactly OK."`, `/tmp`)

Measured directly with the exact same prompt across stripped (benchmark-parity) vs default user configs ([raw JSON](./bench/results/turn0-reply-ok-probe.json)):

| Harness | Model | Stripped (`MCPs/settings off`) | Default User Config |
| :--- | :--- | ---: | ---: |
| **Codex CLI (`0.177.4`)** | `gpt-6.1-terra` | **19,509 tok** | 21,743 tok |
| **Codex CLI (`0.179.0`)** | `gpt-6.3-astra` | **17,952 tok** | — |
| **Claude Code (`2.1.346`)** | `sonnet` | **18,986 tok** | 33,406 tok |
| **Claude Code (`2.1.353`)** | `sonnet` | **20,427 tok** | — |
| **Aether (`0.1.0` `311bfa9`, `wrap-claude` 1-tool)** | `sonnet` | **1,407 tok** (`2` + `1,405` cache write) | **1,407 tok** |
| **Aether (`0.1.0` `311bfa9`, OpenAI OAuth)** | `gpt-6.3-astra` | **202 tok** (`1-tool exec`) | **202 tok** |
| **Aether (`0.1.0` `311bfa9`, Anthropic BYOK)** | `claude-sonnet-5-5` | **649 tok** (`4` + `645` cache write) | **649 tok** |
| **Aether (`v0.1.0` 3-tool, OpenAI OAuth)** | `gpt-6.1-terra` | **476 tok** (`538` est.) | **476 tok** |
| **Aether (`v0.1.0` 3-tool, Anthropic BYOK)** | `claude-sonnet-5-5` | **1,271 tok** (`86` + `1,185` cache write) | **1,271 tok** |

---

## 1. OpenAI Models: Codex CLI (`0.177.4` / `0.179.0`) vs Aether (`72 Controlled Runs · 12-Task Subset`)

Evaluated across **12 exercises** (**4 Rust, 4 Go, 4 Python**) from [`Aider-AI/polyglot-benchmark`](https://github.com/Aider-AI/polyglot-benchmark) (`rev 7e0611e77b54`) on 3 models (`gpt-6.1-terra`, `gpt-6.2-sol`, `gpt-6.3-astra`) with locked `reasoning_effort = "medium"` (`--effort-mode fixed` on `gpt-6.3-astra`), matched `priority/fast` inference tier, `.meta/` deleted pre-run, official tests restored pre-grade, and personal MCPs/memories disabled on Codex CLI (`gpt-6.3-astra` refreshed on `codex-cli 0.179.0` vs `aether 0.1.0 (311bfa9)` in interleaved AB/BA order).

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="./docs/media/bench-polyglot-dark.svg"/>
    <source media="(prefers-color-scheme: light)" srcset="./docs/media/bench-polyglot-light.svg"/>
    <img src="./docs/media/bench-polyglot-light.svg" alt="Aider Polyglot 3-Model Benchmark Comparison" width="100%"/>
  </picture>
</p>

| Model (12 Tasks) | Engine | Pass Rate | Wall Time | Avg Peak RSS | Total Input Tokens | Uncached Input | Output Tokens |
| :--- | :--- | :---: | ---: | ---: | ---: | ---: | ---: |
| **`gpt-6.1-terra`** | Codex CLI | 12/12 (100%) | 205.26s | 516.10 MB | 1,389,203 | 182,919 | 15,675 |
| **`gpt-6.1-terra`** | **Aether** | **12/12 (100%)** | **126.38s (1.62x↑)** | **82.67 MB (6.24x↓)** | **126,565 (10.98x↓)** | **112,485 (1.63x↓)** | **11,783** |
| **`gpt-6.2-sol`** | Codex CLI | 12/12 (100%) | 544.84s | 524.47 MB | 2,300,386 | 212,500 | 23,755 |
| **`gpt-6.2-sol`** | **Aether** | **12/12*** | **308.96s (1.76x↑)** | **58.35 MB (8.99x↓)** | **204,835 (11.23x↓)** | **171,043 (1.24x↓)** | **14,991** |
| **`gpt-6.3-astra`** | Codex CLI (`0.179.0`) | 12/12 (100%) | 347.75s | 437.42 MB | 1,216,586 | 163,135 | 11,988 |
| **`gpt-6.3-astra`** | **Aether (`311bfa9`)** | **12/12 (100%)** | **263.03s (1.32x↑)** | **101.98 MB (4.29x↓)** | **98,508 (12.35x↓)** | **52,322 (3.12x↓)** | **11,801** |
| **COMBINED (36 Runs)** | Codex CLI | **36/36** | 1,097.85s | 492.66 MB | 4,906,175 | 558,554 | 51,418 |
| **COMBINED (36 Runs)** | **Aether** | **36/36*** | **698.37s (1.57x↑)** | **81.00 MB (6.08x↓)** | **429,908 (11.41x↓)** | **335,850 (1.66x↓)** | **38,575** |

> **\*Sol `gpt-6.2-sol` re-grade note (34/36 initial + 2 untouched re-grades):** An automated run initially marked `rust_parallel_letter_frequency` and `rust_react` as `34/36` because the model ran `rm -rf .bench-target` after passing tests and the host's `MAC_BUILD_GATE` wrapper queued re-compilation past the 60s grading cap. Re-grading the exact untouched files directly via `rustup cargo` (`MAC_BUILD_GATE=off BOLT=off`) passed `10/10` (`0.83s`) and `20/20 + 2 doc-tests` (`0.43s`) immediately. Full `regrade_audit` records are published in [`bench/results/polyglot-gpt-6.2-sol-aether.json`](./bench/results/polyglot-gpt-6.2-sol-aether.json).

---

## 2. Anthropic `claude-sonnet-5-5`: Stock vs Wrapper vs Native (`36 Controlled Runs`)

Evaluated across the same **12 Polyglot tasks** on **`claude-sonnet-5-5`** comparing Stock Claude Code (`2.1.353`), **Aether Official Wrapper** (`aether wrap-claude` `311bfa9` — launches official `claude` with `--tools ""` + 1-tool `mcp__aether__exec` server, zero credential scraping, interleaved AB/BA on identical accounts), and **Aether Native** (`aether run --provider anthropic`, `311bfa9`):

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="./docs/media/bench-claude-dark.svg"/>
    <source media="(prefers-color-scheme: light)" srcset="./docs/media/bench-claude-light.svg"/>
    <img src="./docs/media/bench-claude-light.svg" alt="Claude Sonnet-5-5 3-Way Polyglot Benchmark" width="100%"/>
  </picture>
</p>

| Engine (12-Task Subset) | Pass | Wall Time | Avg Peak RSS | Total Input | Uncached Input (`raw+cc`) | Output | Est. API-Equiv Cost (`$3/$3.75/$0.30/$15`) |
| :--- | :---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Stock Claude Code (`2.1.353`) | **12/12** | 172.98s | 158.50 MB | 907,583 | 129,344 | 18,139 | `$0.9905` (CLI est. `$0.7764`) |
| **Aether Wrapper (`aether wrap-claude`)** | **12/12** | **148.17s (1.17x↑)** | 163.93 MB | **127,911 (7.10x↓)** | **44,916 (2.88x↓)** | **16,427** | **`$0.4397` (2.25x↓, -55.6%; CLI est. `$0.3521`)** |
| **Aether Native (`aether run`)** | **12/12** | 173.41s | **81.67 MB (1.94x↓)** | **147,589 (6.15x↓)** | **52,254 (2.48x↓)** | 20,366 | **`$0.5300` (1.87x↓, -46.5%)** |

- Using `aether wrap-claude` (`311bfa9`) preserves full Claude Max / Pro CLI authentication cleanly while cutting Turn-0 `"OK"` input overhead from `20,427` stripped tokens (`33,406` with user settings) down to **`1,407` tokens** (`14.5x` reduction), winning **10/12** tasks on wall time (`148.17s` vs `172.98s`), and reducing normalized input-token API estimate by **73.1%** (`$0.7185 -> $0.1933`) and total normalized estimate by **55.6%** *(subscription runs had $0 per-token invoice; CLI-reported internal estimates were `$0.7764 -> $0.3521`, -54.7%)*.
- Using native `aether run --provider anthropic` (`311bfa9`) matches Stock Claude Code wall time (`173.41s` vs `172.98s`) while cutting input tokens **6.15x** (`147,589` vs `907,583`) and dropping Python exercise peak RAM to **`21.3–21.5 MB`** (`7.24x` lower than Stock Claude Code).

> **Google Gemini CLI (`0.73.0`) note:** Official browser Google OAuth completed cleanly, after which Google's server rejected individual client requests (`This client is no longer supported for Gemini Code Assist for individuals`). Recorded transparently in [`bench/results/polyglot-gemini-cli-status.json`](./bench/results/polyglot-gemini-cli-status.json) with `0` unverified runs. Native `GoogleGenAi` BYOK/GCP streaming + `video/mp4` `inlineData` support remain built and unit-tested.

---

## 3. Official SWE-bench Verified (`swebench==5.0.2` Docker Grader · `gpt-6.3-astra`)

Evaluated on a deterministic, stratified 6-repository sample from [`SWE-bench/SWE-bench_Verified`](https://huggingface.co/datasets/SWE-bench/SWE-bench_Verified) (fixed seed `20261228`, 1 issue each from `psf/requests`, `pallets/flask`, `pytest-dev/pytest`, `pylint-dev/pylint`, `django/django`, `sympy/sympy`; raw record in [`bench/results/swebench-verified-gpt-6.3-astra.json`](./bench/results/swebench-verified-gpt-6.3-astra.json)).

- **Strict apples-to-apples controls:** Identical `gpt-6.3-astra` with locked `reasoning_effort = "high"` (`--effort-mode fixed` on Aether); Codex CLI `0.179.0` invoked via its **native ARM64 binary directly** (bypassing the 95 ms Node wrapper) with `--ignore-user-config --ignore-rules --no-subagents --ephemeral`; interleaved `AB/BA` order; kernel Peak RSS measured via `/usr/bin/time -l`; both harnesses normalized to exact OpenAI API totals (`Total Input = Uncached + Cached`); graded by official `python -m swebench.harness.run_evaluation` (`0` errors).

| Instance (Difficulty) | Engine | Official Docker Grade | Wall Time | Peak RSS | Tools | Total Input | Uncached Input | Output |
| :--- | :--- | :---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `psf__requests-5414` (`<15m`) | Codex CLI | RESOLVED | 53.3s | 466.3 MB | 15 | 187,943 | 18,460 | 1,213 |
| | **Aether (`3f6f7d1`)** | **RESOLVED** | **43.0s** | **72.7 MB** | **11** | **29,092** | **7,748** | **1,093** |
| `pallets__flask-5014` (`<15m`) | Codex CLI | RESOLVED | 69.2s | 474.4 MB | 16 | 218,978 | 16,538 | 1,220 |
| | **Aether (`3f6f7d1`)** | **RESOLVED** | **51.1s** | **58.6 MB** | **9** | **43,240** | **10,180** | **1,027** |
| `pytest-dev__pytest-7571` (`15m–1h`) | Codex CLI | RESOLVED | **72.5s** | 449.5 MB | 18 | 222,085 | 20,932 | 1,652 |
| | **Aether (`3f6f7d1`)** | **RESOLVED** | 76.6s | **51.8 MB** | **14** | **69,714** | **12,024** | **1,538** |
| `pylint-dev__pylint-8898` (`1–4h`) | Codex CLI | UNRESOLVED | **227.0s** | 366.2 MB | **34** | 800,032 | 41,234 | **5,276** |
| | **Aether (`3f6f7d1`)** | UNRESOLVED | 342.4s | **59.0 MB** | 37 | **576,730** | **35,658** | 7,116 |
| `django__django-11299` (`<15m`) | Codex CLI | RESOLVED | **104.7s** | 435.5 MB | 21 | 326,469 | 22,566 | 2,077 |
| | **Aether (`3f6f7d1`)** | **RESOLVED** | 123.4s | **65.7 MB** | **13** | **61,659** | **12,893** | **1,645** |
| `sympy__sympy-22714` (`<15m`) | Codex CLI | RESOLVED | 333.6s | 435.0 MB | 22 | 597,280 | 37,141 | 2,272 |
| | **Aether (`3f6f7d1`)** | **RESOLVED** | **84.5s** | **86.6 MB** | **13** | **83,879** | **13,754** | **1,558** |
| **TOTAL (6 Repos · 12 Runs)** | Codex CLI (`0.179.0`) | **5/6 (83.3%)** | 860.3s | 437.8 MB avg | 126 | 2,352,787 | 156,871 | **13,710** |
| **TOTAL (6 Repos · 12 Runs)** | **Aether (`3f6f7d1`)** | **5/6 (83.3%)** | **721.0s (1.19x↑)** | **65.7 MB avg (6.66x↓)** | **97** | **864,314 (2.72x↓)** | **92,257 (1.70x↓)** | 13,977 |

---

## Quickstart (30 Seconds)

### 1. Install
Prebuilt SHA-256 verified binaries are published for **macOS (Apple Silicon)**, **Linux (`x86_64`)**, and **Windows (`x64`)**. Pass `--stable` (or `-Stable` on Windows) for the latest `v*` stable release, or omit it for rolling `nightly` builds from `main`. Once installed, `aether update` defaults to the latest stable `v*` release (`--nightly` tracks `main`).

macOS & Linux (`x86_64`) — SHA-256 verified:
```sh
curl -fsSL https://raw.githubusercontent.com/207studio-oss/aether/main/install.sh | sh -s -- --stable
```
Windows (PowerShell — SHA-256 verified + automatic `PATH` setup):
```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/207studio-oss/aether/main/install.ps1))) -Stable
```
Update any installed host atomically in place:
```sh
aether update           # pull the latest verified stable release
aether update --check   # dry-run manifest check
aether update --stable  # same as aether update
aether update --nightly # pull the rolling CI prerelease
```
Choose one of `--stable` (default), `--nightly`, or `--tag TAG`. Switching from a newer nightly to stable may require `--force`. All channels compare SemVer first. For equal versions, a newer local commit blocks installation. If the remote commit timestamp is missing or zero, Aether uses `published_at` when available. Equal or unknown timestamps allow a different build to install. A build from source carries no commit identity, so replacing it with a release of the same version requires `--force`.

`--check --json` exits zero for `local_ahead`, `up_to_date`, `update_available`, or `no_stable_release` and never downloads the binary, even with `--force`. A downgrade attempt exits nonzero before downloading unless you pass `--force` to install.
Or build from source with [Blood](https://github.com/anomalyco/blood) 0.0.22:
```sh
git clone https://github.com/207studio-oss/aether && cd aether
blood pkg fetch
blood build aether_cli.main --release --opt z -o aether
```
On Windows, install [Git for Windows](https://git-scm.com/download/win) so the shell tool gets a POSIX `sh.exe` (found on `PATH` outside `System32`, in the default `Program Files\Git\bin` / `usr\bin` install, or via an absolute `AETHER_SHELL` path; `aether doctor` reports which one it resolved). Without `sh.exe` the shell tool falls back to `cmd.exe` and `ReadOnly` commands are refused.

### 2. Guided Setup, Wrap & Run
```sh
aether setup     # Official PKCE OAuth (Sign in with ChatGPT / OpenRouter) or --key-stdin
aether doctor    # Verify vault protection, sandbox / process isolation for this OS, and toolchains

# Direct OpenAI OAuth / Anthropic BYOK
aether run "Fix failing tests and verify" --provider openai --reasoning-effort medium --json

# Multimodal inspection (images + Skydive mpdecimate 3x3 delta-grid video compactor)
aether run "Review UI animation spacing and timing" --provider openai --model gpt-6.3-astra --attach promo/aether-launch.mp4

# Official Claude Code slim wrapper (zero credential scraping, 7.10x fewer input tokens)
aether wrap-claude "Implement feature and pass all tests" --model sonnet --effort medium

# Embeddable NDJSON-RPC 2.0 daemon or stdio MCP server
aether serve --workspace /path/to/repo
aether mcp-tools --workspace /path/to/repo
```

### Lens

Run Lens inside `exec` to return PNGs with the command output. Both `aether run` and `aether wrap-claude` put `lens` on PATH and accept `--attach reference.png` to pin an image from the start.

```sh
lens view reference.png --slot target --pin
python render.py && lens compare reference.png out.png --slot hero
lens view out.png --roi 24,48,320,180 --ruler
lens sheet before.png after.png --cols 2
lens sheet recording.mp4
```

Overviews fit a 1568-pixel long edge. Crops preserve source pixels. Compare reports changed pixels, maximum channel delta and up to three native regions. Sheets accept up to nine images or a single video via the FFmpeg Skydive grid. Each exec can return four images. The decoder accepts up to 64 million pixels per image.

Use `lens view vis:HASH` with the short ID from a receipt to recall a stored image. An unchanged slot returns a receipt within the current epoch. Add `--force` to resend the image. Compaction and baton handoff retain pinned images and the newest two renders per slot. Use `aether lens` outside the harness for local receipts and PNGs under `.aether/lens`.

`aether run` accepts two prompt cache and context options:

- `--cache-ttl <TTL>` sets the Anthropic prompt cache lifetime to `5m` or `1h`. It is unset by default and has no effect on other providers.
- `--compact-threshold <TOKENS>` sets the proactive compaction threshold. The default is `160000` tokens because compaction resets the prompt cache. Use `0` to disable proactive compaction without disabling recovery from context overflow.

---

## Architecture, Multimodal & Security

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="./docs/media/bench-architecture-dark.svg"/>
    <source media="(prefers-color-scheme: light)" srcset="./docs/media/bench-architecture-light.svg"/>
    <img src="./docs/media/bench-architecture-dark.svg" alt="Aether 10-Crate Swarm Harness Architecture" width="100%"/>
  </picture>
</p>

| Host Microbenchmark (`aether bench`, Blood 0.0.19 `v0.2.0`) | Measured Result |
| --- | --- |
| Release binary (`--release --opt z`) | **4.38 MiB** macOS arm64 (`4,591,192 B`) · **5.05 MiB** Linux x86_64 (`5,293,000 B`) · **6.12 MiB** Windows x64 (`6,420,480 B`) |
| Cold startup p50 / live process peak RSS | **0.79 ms** / **3.76 MB** (Linux x86_64) · **4.3–6.3 ms** / **3.31 MB** (macOS arm64, under host load) · **11.92 ms** / **5.98 MB** (Windows x64) |
| 10-session concurrent `aether serve` (50 real-tool turns) | **5.13 MB** live / **9.35 MB** peak (Linux) · **7.58 MB** live / **7.91 MB** peak (macOS) · **11.56 MB** live / **12.31 MB** peak (Windows) |
| Multi-worker daemon scaling (`bench/multiworker_load.sh`) | Clean VM real-load CPU/RAM/disk table pending final `v0.2.0` benchmark run |
| Turn-0 fixed overhead (prompt + tools) | **197 tokens** est. (`202` API tok on `gpt-6.3-astra`, `649` API tok on `claude-sonnet-5-5`, `1,407` via `wrap-claude`; 0 added by multimodal support) |
| Skydive-style video `--attach` (`mpdecimate` delta grid) | **Whole MP4 -> 1 adaptive delta-grid JPEG** (`~585` tokens on 2-state test, raw `video/mp4` on Google) |
| `Read(66%) + Cargo + Diff` compaction | **48,367 B -> 7,609 B (-84.3%)**, `error_preserved = true` |
| 20-turn branch + spill session (lossless fold) | **~473,160 tok raw vs 11,543 tok (41.0x lower)** |
| Sticky KV cache read rate (10K replay on `gpt-6.1-terra`) | **98.8%** (`10,368 / 10,494`) + rolling Anthropic `ephemeral` breakpoints |
| Parallel tool batch (8x 50 ms tasks) | **868.8 ms -> 93.3 ms (9.31x speedup)** |

### Platform Capability Matrix (honest)

| Capability | macOS | Linux | Windows |
| --- | --- | --- | --- |
| Prebuilt release | `aarch64-apple-darwin` raw + `.tar.gz` | `x86_64-unknown-linux-gnu` raw + `.tar.gz` | `x86_64-pc-windows-msvc` `.exe` + `.zip` |
| CI matrix | `macos-latest`: check, test (736), build, bench, doctor | `ubuntu-latest`: check, test (736), build, bench, doctor | `windows-latest`: link, version, inspect-prompt, bench, doctor |
| OS sandbox | **Seatbelt** (SBPL, `--sandbox strict` fails closed) | **None** (PolicyGate static filter only) | **None** (PolicyGate static filter only) |
| Process isolation | Supervisor kills the child's process group | Supervisor kills the child's process group | Job Object lifetime isolation (kill-on-close; **not** a sandbox) |
| Vault (AES-256-GCM) | file mode `0600` | file mode `0600` | user-profile ACL (`%LOCALAPPDATA%\aether\vault`), no POSIX mode bits |
| Shell tool | `/bin/sh` | `/bin/sh` | POSIX `sh.exe` (Git for Windows, or `AETHER_SHELL`); falls back to `cmd.exe` with a one-time note, where `ReadOnly` is refused; `aether doctor` reports the resolved shell |
| Browser OAuth launch | `open` | `xdg-open` | `rundll32 url.dll,FileProtocolHandler` |
| Verified test suite | **736/736 passing** (macOS arm64, Blood 0.0.19) | **736/736 passing** (Linux x86_64, Blood 0.0.19) | CI native link + `doctor` + `bench` |

Linux builds use `posix_spawn_file_actions_addchdir_np` to set the child's working directory. On GNU/Linux this symbol requires glibc 2.29 or later.

PolicyGate is a best-effort command filter, not an isolation boundary: on Linux and Windows there is no OS-level sandbox, so use `--sandbox-policy read-only` as a guard rail rather than a security guarantee.

### Native `aether run` vs `aether wrap-claude` (honest)

| | `aether run` (native) | `aether wrap-claude` |
| --- | --- | --- |
| Loop & auth | Aether's native Blood loop; OAuth / BYOK from the Aether vault | Official `claude` CLI with its own login; Aether only serves the `exec` MCP tool (no credential scraping) |
| Context | `--compact-threshold` defaults to **160k** tokens | Runs **outside** Aether's compaction loop; the stderr meter shows `ctx=` (latest-turn context) next to cumulative `in=`. Automatic **baton-touch** hands off to a fresh `claude` session when `ctx` reaches `--baton-threshold` (default `180000`), up to `--baton-max` times (default `2`; `0` disables either). Once batons are off or used up, a one-time zero-LLM advisory prints at 180k (stderr only, never in the prompt) |
| Tool execution | Aether `exec` (PolicyGate + Seatbelt) | Same `exec` via `mcp-tools` with a lean **16 KiB / 240-line** output budget (`AETHER_FOLD_MAX_CHARS` / `AETHER_FOLD_MAX_LINES` override it); calls past 30 s report `exec running\|draining\|reaping Ns (last output Ms ago)` from supervisor state |
| Exit | Deterministic exit + stdout/stderr EOF in text and `--json` modes | Exits when `claude` exits |

**`wrap-claude` output diet and baton-touch (deterministic, zero extra LLM calls, no extra processes).**
- **Output diet**: `mcp-tools` folds runs of build/test progress lines into one counted line, for example `[... 402 progress lines folded: Running ×1, running ×1, test ok ×400 ...]`. Folded lines include `Compiling`, `Checking`, `Running`, passing `test … ok`, `=== RUN` / `--- PASS`, `PASS` / `✓`, and `make` / `cmake` / `pip` progress. Every other line is kept verbatim. Over the budget, the preview keeps diagnostic lines first, then the tail, then the head, instead of cutting the end. The cargo compactor keeps whole rustc diagnostics. If diagnostic lines alone exceed the budget, the excess is counted rather than shown. The full raw output always goes to the overflow log named in the fold header. File reads (`cat`, `sed`, `grep`, `git diff`, …) are never dieted.
- **Repeat collapse**: a read-only `exec` that exits 0 with the same command and byte-identical output as the call just before it (≥ 512 B) returns a one-line `[unchanged: … -> full output at <log>]` notice. Non-zero exits are never collapsed.
- **Baton-touch**: a handoff fires only at a clean tool boundary, after the assistant message stopped with `stop_reason=tool_use` and every tool call has its result, so no `exec` is in flight. It also fires when `claude` stops with `error_max_turns` above the threshold, and never after a normal final result. The fresh session receives a capsule with:
  - the original prompt;
  - `git status --short`, `git diff --stat`, and `git log -n 3 --oneline`;
  - files touched by patches;
  - recent commands with exit codes;
  - error lines from recent failures;
  - the last assistant note.

  Each handoff logs one stderr line: `[aether wrap-claude] baton 1/2 ctx=185k -> fresh session`. Regression tests: [`crates/aether-mcp/src/live_tests.blood`](./crates/aether-mcp/src/live_tests.blood) and [`crates/aether-cli/src/run_tests.blood`](./crates/aether-cli/src/run_tests.blood).

**Sandbox enforcement.** One capability line is printed to stderr at startup and never sent to the model:

| Capability line | Meaning |
| --- | --- |
| `read-only · Seatbelt enforced` | Seatbelt denies all writes except `/dev/null` and the private per-session scratch |
| `workspace-write · Seatbelt enforced` | Shells can write to the workspace, `/tmp`, [toolchain caches](./docs/CLI.md#kernel-os-seatbelt-boundaries-macos), and the Git common directory, including its config. Seatbelt still protects `.aether`, Git hooks, the vault, and Cargo credentials. |
| `full-access · Seatbelt vault guard only` | Only the Aether vault is denied |
| `read-only · command filtering only · no OS isolation` | `--sandbox none`, Linux, or Windows: best-effort PolicyGate filter, not a boundary |
| `<policy> · Seatbelt unavailable · strict mode refuses exec` | `--sandbox strict` fails closed and never falls back to unsandboxed execution |

- `--read-root <PATH>` (repeatable; `run`, `mcp-tools`, `wrap-claude`) grants opt-in read access to an external directory, for example as an `exec` `cwd`. The path is canonicalized and refused if it overlaps the workspace, the Aether vault, or credential paths under `$HOME` (`.ssh`, `.aws`, `.codex/auth.json`, …). Seatbelt denies writes there under every policy. Without Seatbelt it is not OS-enforced.
- `--write-scratch <PATH>` adds an opt-in writable directory outside the workspace, exported as `AETHER_WRITE_SCRATCH` (e.g. `CARGO_TARGET_DIR=$AETHER_WRITE_SCRATCH/target`), so read-only audits can validate builds. Nothing outside it becomes writable.
- Denials name the boundary they hit: `workspace escape denied`, `read-only mutation denied`, `sandbox unavailable`, `external read root not authorized`.

**Exit/EOF guarantee.** `aether run` exits and reaches stdout/stderr EOF within a bounded deadline in both text and `--json` modes. This covers success, provider errors, and tool use. It also covers a provider that keeps the SSE socket open after its terminal event: completed streams are closed at once, while truncated streams still fail closed. Regression tests: [`crates/aether-cli/src/run_tests.blood`](./crates/aether-cli/src/run_tests.blood) and [`crates/aether-wire/src/lib_tests.blood`](./crates/aether-wire/src/lib_tests.blood).

Prior to release, two independent read-only security & edge-case audits covered all 5 crates: [`audits/astra-audit.md`](./audits/astra-audit.md) and [`audits/claude-audit.md`](./audits/claude-audit.md). See [`SECURITY.md`](./SECURITY.md) and [`ARCHITECTURE.md`](./ARCHITECTURE.md) for details.

## Documentation

| Document | Contents |
| :--- | :--- |
| [**CLI & Swarm Operator Guide (`docs/CLI.md`)**](./docs/CLI.md) | Complete flag reference for `run`, `wrap-claude`, `note`, `bg`, `serve`, `mcp-tools`, Seatbelt boundaries, `--done-check`, and pool failover |
| [**Benchmark Methodology (`docs/BENCHMARKS.md`)**](./docs/BENCHMARKS.md) | Reproducible Polyglot evaluation protocol, fairness controls, and cost normalization assumptions |
| [**Raw Benchmark JSONs (`bench/results/`)**](./bench/results/README.md) | Every individual task record from all 108 controlled runs + transparent re-grade audits |
| [**Architecture (`ARCHITECTURE.md`)**](./ARCHITECTURE.md) | Crate layout, JSONL DAG session tree, rolling KV cache, and host microbenchmark records |
| [**Security Model (`SECURITY.md`)**](./SECURITY.md) | Threat model, AES-256-GCM vault, Seatbelt enforcement, AuthBoundary rules, and pre-release audit summary |
| [**Contributing (`CONTRIBUTING.md`)**](./CONTRIBUTING.md) | Local verification commands, zero-comment policy, and PR workflow |
| [**Changelog (`CHANGELOG.md`)**](./CHANGELOG.md) | Release history and unreleased swarm reliability enhancements |
| [**Live Benchmark Explorer**](https://207studio-oss.github.io/aether/) | Interactive filterable dashboard + official Mythos-directed launch film |

## License

MIT — see [`LICENSE`](./LICENSE).
