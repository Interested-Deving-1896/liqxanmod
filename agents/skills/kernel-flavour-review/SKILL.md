---
name: kernel-flavour-review
description: Review Liqxanmod hybrid source, patch, configuration, architecture, and build inputs for LKFM qualification.
---

# Liqxanmod hybrid Flavour Review

Treat every upstream patch series as a separately pinned input. Build an explicit precedence and conflict report for overlapping scheduler, preemption, networking, and workload-profile changes. Runtime workload autodetection must never silently change kernel build inputs or select an unqualified artifact.

## Required evidence

1. Immutable upstream source identity and source archive SHA-256.
2. Ordered patch inventory with digests, provenance, and license review.
3. Exact architecture mapping, config fragment digests, and resolved config.
4. Toolchain/build environment identity and deterministic build inputs.
5. Test results and artifact digests bound to the exact source/config/toolchain tuple.
6. Differences from the prior qualified baseline and unresolved risks.

Return findings and a dry-run plan only. Do not publish, mirror, release, install, boot, or change host state. See [LKFM kernel content governance](../../../docs/kernel-content-governance.md) and the [LKFM canonical skill set](https://github.com/Interested-Deving-1896/Linux-Kernel-Framework-Manager/tree/feat/kernel-agent-skills-content-governance/agents/skills).
