# Linux 7.5 Driver Core Integration

Liqxanmod consumes LKFM's canonical Linux Driver Core capability contract and coordinates flavour-specific evidence across Liquorix and XanMod. This workstream is distinct from Platform Profile discovery.

## Upstream anchors

- Driver Core merge: [f2ff61f518c31c511059a2891418024190ad34ae](https://github.com/torvalds/linux/commit/f2ff61f518c31c511059a2891418024190ad34ae) (`driver-core-7.5-rc1`).
- Related DRM/Rust merge: [361e242db296dd387eda145115d146b65919e665](https://github.com/torvalds/linux/commit/361e242db296dd387eda145115d146b65919e665), including Rust PCI SR-IOV and PF/VF data-sharing work.
- Secondary overview: https://www.phoronix.com/news/Linux-7.5-Driver-Core.

## Shared contract

Liqxanmod coordinates four separately evidenced domains:

1. **Driver override policy:** per-driver opt-in is the default. The global `allow_driver_override` boot parameter is an expert compatibility escape hatch and causes taint for otherwise disallowed matches. Preserve the distinction between untainted driver opt-in and tainted global override.
2. **Rust driver lifecycle:** record the exact kernel Rust API and lifecycle guarantees; do not assume every Rust-capable build includes every driver abstraction.
3. **PCI / SR-IOV / VFIO:** track PCI helper availability, PF callbacks, VF registration and teardown, DMA ownership predicates, and VFIO abstractions independently. Infrastructure availability is not device-driver support.
4. **Driver Core correctness:** compiler annotations, deferred-probe behavior, device-link/firmware-node/kobject lifetime fixes and related helpers are source-level qualification evidence.

## Evidence hand-off

Every flavour report must bind to immutable kernel source commit, flavour patch queue digest, config digest, architecture, compiler/toolchain, build ID and artifact SHA-256. Report source presence, config enablement, compile success, driver opt-in, runtime discovery and functional/hardware qualification as separate states. Unknown or stale evidence is indeterminate.

Do not advertise Linux 7.5 capability merely because a flavour branch has a recent kernel version string or because upstream merged the work. Verify the actual source and downstream patch series.

## Safety boundary

- No writes to `driver_override`, `bind`, `unbind` or `sriov_numvfs`.
- No global boot-parameter changes, forced driver binding, device detachment, VF provisioning, VFIO assignment, module loading, host installation or reboot.
- BDFS may display captured evidence but may not execute device operations.
- Keep default-deny override policy intact; never normalize a tainted global override as an ordinary supported path.

## Acceptance

Liqxanmod validates that Liquorix and XanMod evidence conforms to LKFM's schema, keeps each flavour's source/config/artifact provenance separate, and reports missing support as indeterminate. Independent review is required before merge or promotion.
