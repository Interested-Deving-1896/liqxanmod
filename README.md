[update-readmes]   Mode: rewrite — migrating to template structure...
# liqxanmod

[![AI agent ready](https://img.shields.io/badge/AI_agent-ready-2ea44f?style=flat-square)](https://github.com/Interested-Deving-1896/fork-sync-all/blob/main/DOCS/ai-agent-badges.md)
[![Open in Codex](https://img.shields.io/badge/Open_in-Codex-000000?style=flat-square&logo=openai&logoColor=white)](https://chatgpt.com/codex)
[![Open in Claude Code](https://img.shields.io/badge/Open_in-Claude_Code-d97757?style=flat-square&logo=anthropic&logoColor=white)](https://claude.ai/code)
[![Open in GitHub Copilot](https://img.shields.io/badge/Open_in-GitHub_Copilot-181717?style=flat-square&logo=githubcopilot&logoColor=white)](https://github.com/copilot)
[![Open in Cursor](https://img.shields.io/badge/Open_in-Cursor-111111?style=flat-square)](https://cursor.com/agents)
[![Use with Gemini CLI](https://img.shields.io/badge/Use_with-Gemini_CLI-4285f4?style=flat-square&logo=googlegemini&logoColor=white)](https://github.com/google-gemini/gemini-cli)
[![KDE Eco](https://img.shields.io/badge/KDE%20Eco-certified-brightgreen?logo=kde&logoColor=white&style=flat-square)](https://eco.kde.org/) [![Blue Angel](https://img.shields.io/badge/Blue%20Angel-DE--UZ%20215-0055a4?style=flat-square)](https://www.blauer-engel.de/en/certification/criteria)




<!-- AI:start:what-it-does -->
This project provides a hybrid Linux kernel that combines features from XanMod, Liquorix, and Zen kernels. It includes runtime workload autodetection and supports customizable build profiles for desktop, gaming, server, real-time, and other use cases. It is intended for advanced users and developers who need a tailored kernel for specific performance or workload requirements.
<!-- AI:end:what-it-does -->

## Architecture

<!-- AI:start:architecture -->
The project integrates XanMod and Liquorix/Zen kernel patches into a hybrid Linux kernel with runtime workload autodetection. The architecture consists of a modular build system driven by a `Makefile` and supporting shell scripts. Key components include:

- **Makefile**: Provides build targets and configuration options for kernel compilation, such as `MODE`, `BRANCH`, `PROFILE`, and `VENDOR`. It wraps around `build.sh` for convenience.
- **build.sh**: Main script for compiling and installing the kernel. Accepts arguments for customization, including workload-specific profiles (e.g., desktop, gaming, server).
- **kernel/fetch.sh**: Script for fetching and updating kernel source code based on the specified branch.
- **Profiles**: Predefined configurations for optimizing the kernel for specific workloads (e.g., real-time, gaming).

The directory structure is organized as follows:

```plaintext
.
├── Makefile                # Top-level build system
├── build.sh                # Main build script
├── kernel/
│   ├── fetch.sh            # Kernel source fetch script
│   └── src/                # Kernel source tree (generated)
├── .cache/                 # Cached files (e.g., Liquorix archives)
├── workflows/              # CI/CD workflow definitions
└── docs/                   # Documentation files
```

Components interact through the `Makefile`, which orchestrates the build process, invoking scripts and managing dependencies.
<!-- AI:end:architecture -->

## Install

<!-- Add installation instructions here. This section is yours — the AI will not modify it. -->

```bash
git clone https://github.com/Interested-Deving-1896/liqxanmod.git
cd liqxanmod
```

## Usage

<!-- Add usage examples here. This section is yours — the AI will not modify it. -->

## Configuration

<!-- Document configuration options here. This section is yours — the AI will not modify it. -->

## CI

<!-- AI:start:ci -->
The repository uses GitHub Actions for continuous integration. Below are the workflows and their purposes:

1. **`build.yml`**:
   - Triggers on push and pull request events.
   - Runs the `make build` target to build the kernel with default settings.
   - Requires no additional secrets.

2. **`gen-arch-config.yml`**:
   - Manually triggered workflow.
   - Generates Arch Linux-specific kernel configuration files.
   - Requires no additional secrets.

3. **`trigger-artifact-mirror.yml`**:
   - Triggers on successful completion of the `build.yml` workflow.
   - Uploads build artifacts to an external mirror.
   - Requires the `MIRROR_API_TOKEN` secret for authentication.
<!-- AI:end:ci -->

## TUXEDO hardware support

Optional TUXEDO driver and vendor-kernel integration is documented in [TUXEDO hardware support](docs/tuxedo-hardware-support.md). The GitHub source repositories are read-only mirrors; see that document for upstream contribution destinations and compatibility safeguards.

## Mirror chain

<!-- AI:start:mirror-chain -->
This repo is maintained in [`Interested-Deving-1896/liqxanmod`](https://github.com/Interested-Deving-1896/liqxanmod) and mirrored through:

```
Interested-Deving-1896/liqxanmod  ──►  OpenOS-Project-OSP/liqxanmod  ──►  OpenOS-Project-Ecosystem-OOC/liqxanmod
```

Changes flow downstream automatically via the hourly mirror chain in
[`fork-sync-all`](https://github.com/Interested-Deving-1896/fork-sync-all).
Direct commits to OSP or OOC are detected and opened as PRs back to `Interested-Deving-1896`.
<!-- AI:end:mirror-chain -->

## Contributors

<!-- AI:start:contributors -->
| Contributor | Commits |
|---|---|
| [@Interested-Deving-1896](https://github.com/Interested-Deving-1896) | 197 |
<!-- AI:end:contributors -->

## Origins

<!-- AI:start:origins -->
_Original project — no upstream influences recorded._
<!-- AI:end:origins -->

## Resources

<!-- AI:start:resources -->
_No additional resource files found._
<!-- AI:end:resources -->

## Accessibility

<!-- AI:start:accessibility -->
This repo uses automated accessibility auditing via `check-accessibility.yml`.

Checks include: CODEOWNERS ownership coverage, README screen-reader compatibility,
WCAG 2.1 AA HTML compliance, audio overview (espeak-ng), and Braille output (liblouis).




Run the [Check Accessibility](https://github.com/Interested-Deving-1896/liqxanmod/actions/workflows/check-accessibility.yml)
workflow to generate the first report and accessibility artifacts.
See the [W3C Web Content Accessibility Guidelines (WCAG)](https://www.w3.org/WAI/standards-guidelines/wcag/)
for the underlying accessibility reference.
<!-- AI:end:accessibility -->

## License

<!-- AI:start:license -->
[MIT](https://github.com/Interested-Deving-1896/liqxanmod/blob/main/LICENSE) © 2026 [Interested-Deving-1896](https://github.com/Interested-Deving-1896)
<!-- AI:end:license -->


## Framework hardware support

Framework Computer hardware source provenance, model-specific compatibility requirements and safe integration boundaries are documented in [Framework hardware support](docs/framework-hardware-support.md). This is an integration contract, not a claim of tested hardware support.
