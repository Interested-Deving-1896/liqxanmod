# Optional nvdriver companion-module backend

LiqXanMod can build the independently maintained [nvdriver](https://github.com/Interested-Deving-1896/nvdriver) project against an already-built kernel. This is an optional companion-module build, not a kernel-source merge and not a driver installation.

## Safety and support boundary

- Disabled unless the explicit `make nvdriver-build` target is invoked.
- The source revision is pinned by default to `5879d3b33b13a10df22b403927027ca7c19111af`; override only with a reviewed full 40-character commit SHA.
- The helper requires a completed kernel build output containing `.config` and `Module.symvers`.
- It invokes only nvdriver's `modules` target. It does not invoke `modules_install`, DKMS, initramfs tools, signing tools, modprobe, depmod, or bootloader tools.
- It refuses dirty or mismatched cached nvdriver checkouts and does not reset or delete local files.
- A successful compile is not evidence of successful module loading, GPU functionality, or hardware qualification.

## Build

Provide the source tree, output tree, and kernel architecture explicitly:

```bash
KERNEL_SOURCES=/path/to/linux-source \
KERNEL_OUTPUT=/path/to/linux-build \
KERNEL_ARCH=x86 \
make nvdriver-build
```

Use `KERNEL_ARCH=arm64` for an ARM64 kernel. For an out-of-tree kernel build, `KERNEL_SOURCES` and `KERNEL_OUTPUT` may be different paths. Set `NVDRIVER_REF` to a reviewed full commit SHA to test another revision.

The checkout is cached under `.cache/nvdriver` by default; `NVDRIVER_DIR` and `NVDRIVER_REPO` can override the location and source URL. Build artifacts remain inside that checkout.

## Kernel provider integration

The helper accepts the exact kernel source and output directories from any supported provider. Provider-specific build orchestration should call it only after the kernel's final configuration and complete build have produced the matching `Module.symvers`. Do not pass headers or build outputs from a different kernel release/configuration.

LiqXanMod remains the primary kernel coordinator. Liquorix and XanMod provider builds remain independently usable; this helper does not alter source selection, provider priority, fallback order, or packaging identity.
