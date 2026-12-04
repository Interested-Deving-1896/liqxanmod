LiqXanmod coordinates the optional NVIDIA companion-module build. It uses the same artifact contract as the Liquorix and XanMod providers.

## Safety and support boundary

- Disabled unless `make nvdriver-build` is explicitly invoked (or a provider's documented opt-in is set).
- Source defaults to pinned nvdriver commit `5879d3b33b13a10df22b403927027ca7c19111af`; overrides require a full reviewed 40-character SHA.
- Builds only against the supplied completed kernel source/output pair, `.config`, and `Module.symvers`.
- Produces a separate deterministic tar.gz bundle containing `.ko` files, `nvdriver-manifest.json`, and `SHA256SUMS` under `artifacts/nvdriver/<kernel-release>/<arch>/`.
- The manifest records the source commit, kernel release/architecture, config and symbol-version hashes, module hashes, and explicit compile/load/functional/hardware qualification states.
- The shared manifest schema is `schemas/nvdriver-artifact-manifest.schema.json`.
- Does not install, sign, load, unload, register DKMS, modify initramfs, change boot configuration, or replace another driver.

## Manual build

```bash
KERNEL_SOURCES=/path/to/linux-source \
KERNEL_OUTPUT=/path/to/linux-build \
KERNEL_ARCH=x86 \
make nvdriver-build
```

Use `KERNEL_ARCH=arm64` for ARM64. The two kernel paths may differ for an out-of-tree build. Set `NVDRIVER_ARTIFACT_DIR` to change the output root and `NVDRIVER_REF` to a reviewed full commit SHA.

## Provider status

- XanMod can opt into a post-kernel-build companion build with `NVDRIVER_BUILD=1`; its output is kept separate from the kernel `.deb` packages.
- Liquorix's current distro builds run inside upstream Docker build containers and do not expose a verified matching kernel build tree to the host adapter. Its helper therefore remains explicit/manual until that container interface exports the exact source, output, release, and `Module.symvers` safely.
- A successful compile is not evidence of successful loading, GPU functionality, or physical-hardware qualification. Those remain separate evidence states.

Liqxanmod remains the primary kernel coordinator; Liquorix remains secondary and XanMod tertiary. The optional driver does not change kernel source selection or fallback order.
