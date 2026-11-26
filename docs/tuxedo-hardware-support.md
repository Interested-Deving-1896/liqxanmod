# TUXEDO hardware support integration

## Source repositories

- [tuxedo-drivers](https://github.com/Interested-Deving-1896/tuxedo-drivers) is a read-only GitHub mirror of [TUXEDO's GitLab driver package](https://gitlab.com/tuxedocomputers/development/packages/tuxedo-drivers). Its Makefile builds external modules against an explicit kernel build tree and exposes Debian/RPM package targets.
- [tuxedo_linux](https://github.com/Interested-Deving-1896/tuxedo_linux) is a read-only mirror of TUXEDO's vendor Linux kernel source. The default branch is `tuxedo-6.5-22.04`; upstream contributions belong on [TUXEDO's GitLab Linux project](https://gitlab.com/tuxedocomputers/development/packages/linux).

## Liqxanmod role

Liqxanmod is the hybrid XanMod + Liquorix/Zen kernel project. TUXEDO support should be a compatibility layer, not an unconditional import of the vendor kernel tree or its patches.

- Maintain a versioned compatibility record for each TUXEDO driver/module against the exact Liqxanmod kernel source revision, config, architecture and ABI.
- Compare required kernel symbols, Kconfig options, exported interfaces and patch dependencies before considering a driver buildable.
- Keep vendor-kernel-only patches separate from the XanMod/Liquorix/Zen patch stack; resolve conflicts explicitly and preserve upstream attribution and license notices.
- Build external modules in isolated CI against the produced Liqxanmod headers/build tree.
- Exercise module load/unload and device behavior only in disposable hardware-equipped or virtualized test environments with explicit test authorization.

## Guardrails

No automatic replacement of the host kernel, module loading, Secure Boot changes, firmware changes, or release publication. The mirrored GitHub sources are not contribution destinations; send upstream fixes to the linked TUXEDO GitLab projects. The TUXEDO 6.5/22.04 branch is not evidence of compatibility with current Liqxanmod targets.

## Status

This document records source provenance and the proposed integration contract. It does not claim that patches have been ported, modules compile, or TUXEDO hardware has passed runtime tests.
