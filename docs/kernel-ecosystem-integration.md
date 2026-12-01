# LKF and LKM integration plan

## Current role
LiqXanMod is the product-specific hybrid kernel composition layer. It owns hybrid source selection, ordered hybrid patches, conflict resolution, Kconfig glue, workload profiles, hardware-aware configuration, and compatibility rules.

## Proposed relationship
- LKF: optional generic build backend for controlled experiments and parity validation.
- LiqXanMod: authoritative owner of hybrid source selection, patch ordering, conflict resolution, hybrid Kconfig glue, profile semantics, and acceptance criteria.
- LKM: optional host-side manager for published LiqXanMod packages; it must not participate in CI installation or mutate the runner.
- Assurance: validates patch applicability, resulting configuration, bootability, security, and workload-specific regressions independently of the build backend.

## Migration gate
Do not replace the native build path with LKF until all of the following are demonstrated:
1. LKF can build from the exact already-fetched hybrid source tree without replacing it with generic upstream source.
2. The hybrid patch series is applied exactly once, in declared order, and produces the same resulting source tree as the native path.
3. Hybrid config fragments and runtime workload profiles produce equivalent effective kernel configuration.
4. Build outputs, package metadata, module ABI, and local versioning are equivalent or intentional differences are documented.
5. CI covers supported desktop, gaming, server, real-time, and hardware-specific profiles.
6. LKM can inspect and install a test artifact in a disposable VM while preserving a known-good kernel.
7. Benchmark and regression evidence shows no unacceptable correctness, security, memory-safety, or performance regression.

## Initial sequence
1. Keep native LiqXanMod builds authoritative.
2. Add an LKF adapter experiment consuming the existing source tree and patch series; keep it opt-in.
3. Generate a common build manifest and compare native and LKF outputs.
4. Add LKM package-consumption tests using disposable artifacts.
5. Promote LKF only after parity evidence and maintainer review.

All CI builds are non-installing. No workflow may update the runner bootloader, replace its running kernel, reboot the runner, or delete the last known-good kernel.
