# Liqxanmod hybrid agent guidance

This repository is a flavour-specific build and packaging consumer in the LKFM ecosystem. It is not the policy authority for kernel artifact qualification.

## Local review focus

Treat every upstream patch series as a separately pinned input. Build an explicit precedence and conflict report for overlapping scheduler, preemption, networking, and workload-profile changes. Runtime workload autodetection must never silently change kernel build inputs or select an unqualified artifact.

## Shared LKFM skills

Use the LKFM skill contracts as the canonical guidance for kernel work:

- [find-fixes](https://github.com/Interested-Deving-1896/Linux-Kernel-Framework-Manager/blob/feat/kernel-agent-skills-content-governance/agents/skills/find-fixes/SKILL.md)
- [stable-tag](https://github.com/Interested-Deving-1896/Linux-Kernel-Framework-Manager/blob/feat/kernel-agent-skills-content-governance/agents/skills/stable-tag/SKILL.md)
- [find-siblings](https://github.com/Interested-Deving-1896/Linux-Kernel-Framework-Manager/blob/feat/kernel-agent-skills-content-governance/agents/skills/find-siblings/SKILL.md)
- [commit-message](https://github.com/Interested-Deving-1896/Linux-Kernel-Framework-Manager/blob/feat/kernel-agent-skills-content-governance/agents/skills/commit-message/SKILL.md)
- [writing-kunit-tests](https://github.com/Interested-Deving-1896/Linux-Kernel-Framework-Manager/blob/feat/kernel-agent-skills-content-governance/agents/skills/writing-kunit-tests/SKILL.md)
- [kernel-content-review](https://github.com/Interested-Deving-1896/Linux-Kernel-Framework-Manager/blob/feat/kernel-agent-skills-content-governance/agents/skills/kernel-content-review/SKILL.md)

Skills are instructions, not permissions. Default to inspect/report/plan/dry-run. Human review is required for source changes, builds that consume external inputs, and all publication actions.
