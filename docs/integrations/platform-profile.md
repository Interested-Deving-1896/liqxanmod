# Linux Platform Profile Integration

## Role

Liqxanmod is the coordinating flavour for the shared platform-profile contract consumed by LKFM and implemented consistently by Liqxanmod, Liquorix, and XanMod. The kernel provider implementation remains upstream/kernel-driver-owned; this repository records exact flavour support and evidence.

## Kernel-facing requirements

- Track the Linux 7.5 firmware-independent platform-profile core and per-provider class devices.
- Preserve provider drivers and their firmware/embedded-controller boundaries; do not add a generic firmware-control driver.
- Record `CONFIG_PLATFORM_PROFILE` and `CONFIG_PLATFORM_PROFILE_LEGACY` from the effective build configuration.
- Keep the legacy ACPI aggregate compatibility option enabled by default unless a separately reviewed migration demonstrates all supported userspace has moved.
- Do not use the early proposed `/sys/kernel/platform_profile/*` interface; the merged userspace contract is `/sys/class/platform-profile/platform-profile-X/{name,choices,profile}`.

## Flavour evidence

For each release/build, bind the capability report to immutable kernel source revision, patch queue digest, merged config digest, architecture, toolchain, build ID, package/artifact digest, and kernel release. Distinguish:
1. core compiled;
2. provider driver compiled;
3. provider discovered in a mock or test environment;
4. live provider functional test;
5. physical device qualification.

A generic core build does not prove a laptop vendor provider exists or works. Do not infer available profiles from another flavour or hardware model.

## Userspace contract

Export a read-only inventory compatible with LKFM's versioned Platform Profile Inventory schema. Preserve each provider independently, including its own choices and current selection. Do not collapse multiple providers into one synthetic universal profile list.

Writes are outside this documentation contract. Any future write adapter must require explicit user selection of a provider and a currently advertised choice, re-read state immediately before writing, report provider-specific failures, and never broadcast by default.

## Compatibility and safety

- Prefer the class-device interface on ACPI and non-ACPI systems.
- Treat the ACPI aggregate interface as legacy compatibility only.
- Do not disable `CONFIG_PLATFORM_PROFILE_LEGACY` solely because the class interface is present.
- Do not install kernels, load/unload modules, modify firmware, alter boot configuration, or perform host profile writes in ordinary CI.
- Profile selection is not telemetry; use separate sources for measured power, temperature, fan speed, and performance.

## References

- https://www.kernel.org/doc/html/next/userspace-api/sysfs-platform_profile.html
- https://www.phoronix.com/news/Linux-7.5-Platform-Profile
- LKFM canonical contract: https://github.com/Interested-Deving-1896/Linux-Kernel-Framework-Manager
