# Panther Lake / Xe3 evidence contract

This repository coordinates the Liquorix and XanMod kernel lineages. It owns
the shared evidence format, not a merged kernel patch/config identity.

## Evidence schema

Use [panther-lake-xe3-evidence.schema.json](panther-lake-xe3-evidence.schema.json)
for machine-readable reports. Capture exact hardware SKU/device IDs and BIOS;
kernel lineage, source URL, commit, release and effective config hash; Linux
firmware revision; distribution, Mesa, Vulkan, media/compute runtime and
desktop session; explicit test outcomes; and benchmark version, result/unit,
resolution, power profile and thermals.

Do not mark hardware-dependent tests as passing when the relevant device or
test utility is unavailable. SKIP and NOT ASSESSED are not successes.

## Lineage boundaries

- Liquorix keeps its own upstream source, patches, configuration and package behavior.
- XanMod keeps its own upstream source, patches, configuration and package behavior.
- LiqXanMod records hybrid-mode provenance separately and discloses which source/patch families are enabled for each build.
- The schema does not authorize copying patches or configs between projects.

## Comparison rules

For a valid performance comparison, hold hardware, BIOS, firmware, Mesa,
userspace, compositor, resolution, power profile and benchmark version constant.
Record the exact kernel commit and effective config hash. Change one software
variable at a time where possible. Report regressions, thermals and power as
well as headline performance.

Do not promote a tuning change or change stable/LTS defaults from an
uncontrolled benchmark. First establish functional support for boot, device
enumeration, OpenGL, Vulkan, media, display, suspend/resume and GPU recovery.

## Project work items

- [BDFS #130](https://github.com/Interested-Deving-1896/btrfs-dwarfs-framework/issues/130)
- [KDE Neon Editions #21](https://github.com/Interested-Deving-1896/kde-neon-editions/issues/21)
- [LiqXanMod #40](https://github.com/Interested-Deving-1896/liqxanmod/issues/40)
- [Liquorix Unified Kernel #26](https://github.com/Interested-Deving-1896/liquorix-unified-kernel/issues/26)
- [XanMod Unified Kernel #23](https://github.com/Interested-Deving-1896/xanmod-unified-kernel/issues/23)
