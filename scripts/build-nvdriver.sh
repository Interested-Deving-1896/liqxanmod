#!/usr/bin/env bash
# Build optional nvdriver companion modules against an already-built kernel.
# This helper never installs, signs, loads, or removes modules.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
NVDRIVER_REPO="${NVDRIVER_REPO:-https://github.com/Interested-Deving-1896/nvdriver.git}"
NVDRIVER_REF="${NVDRIVER_REF:-5879d3b33b13a10df22b403927027ca7c19111af}"
NVDRIVER_DIR="${NVDRIVER_DIR:-${ROOT}/.cache/nvdriver}"
KERNEL_SOURCES="${KERNEL_SOURCES:-}"
KERNEL_OUTPUT="${KERNEL_OUTPUT:-${KERNEL_SOURCES}}"
KERNEL_ARCH="${KERNEL_ARCH:-}"
JOBS="${JOBS:-$(nproc)}"
fail() { printf 'ERROR: %s\n' "$*" >&2; exit 2; }
[[ "$NVDRIVER_REF" =~ ^[0-9a-f]{40}$ ]] || fail "NVDRIVER_REF must be a full 40-character commit SHA"
[[ -n "$KERNEL_SOURCES" && -d "$KERNEL_SOURCES" ]] || fail "Set KERNEL_SOURCES to the kernel source/header tree"
[[ -n "$KERNEL_OUTPUT" && -d "$KERNEL_OUTPUT" ]] || fail "Set KERNEL_OUTPUT to the configured kernel build output tree"
[[ -n "$KERNEL_ARCH" ]] || fail "Set KERNEL_ARCH explicitly (x86 or arm64)"
[[ -f "$KERNEL_OUTPUT/.config" ]] || fail "Kernel output has no .config; build/configure the kernel first"
[[ -f "$KERNEL_OUTPUT/Module.symvers" ]] || fail "Kernel output has no Module.symvers; a complete kernel build is required"
for tool in git make python3; do command -v "$tool" >/dev/null 2>&1 || fail "Required tool not found: $tool"; done
mkdir -p "$(dirname "$NVDRIVER_DIR")"
if [[ ! -d "$NVDRIVER_DIR/.git" ]]; then
  [[ ! -e "$NVDRIVER_DIR" ]] || fail "$NVDRIVER_DIR exists but is not a Git checkout; move it aside manually"
  git clone --no-checkout "$NVDRIVER_REPO" "$NVDRIVER_DIR"
fi
origin="$(git -C "$NVDRIVER_DIR" remote get-url origin)"
[[ "$origin" == "$NVDRIVER_REPO" ]] || fail "Existing checkout origin mismatch: $origin"
if ! git -C "$NVDRIVER_DIR" cat-file -e "${NVDRIVER_REF}^{commit}" 2>/dev/null; then
  git -C "$NVDRIVER_DIR" fetch --no-tags origin "$NVDRIVER_REF"
fi
actual="$(git -C "$NVDRIVER_DIR" rev-parse "${NVDRIVER_REF}^{commit}")"
[[ "$actual" == "$NVDRIVER_REF" ]] || fail "Resolved nvdriver commit does not match requested pin"
[[ -z "$(git -C "$NVDRIVER_DIR" status --porcelain --untracked-files=no)" ]] || fail "nvdriver checkout is dirty; refusing to overwrite local changes"
git -C "$NVDRIVER_DIR" checkout --detach "$NVDRIVER_REF" >/dev/null
[[ -f "$NVDRIVER_DIR/Makefile" && -f "$NVDRIVER_DIR/utils.mk" ]] || fail "Pinned checkout lacks the expected nvdriver build interface"
printf 'Building nvdriver %s against kernel output %s (%s)\n' "$NVDRIVER_REF" "$KERNEL_OUTPUT" "$KERNEL_ARCH"
make -C "$NVDRIVER_DIR" -j"$JOBS" KERNEL_SOURCES="$(realpath "$KERNEL_SOURCES")" KERNEL_OUTPUT="$(realpath "$KERNEL_OUTPUT")" ARCH="$KERNEL_ARCH" modules
mapfile -t modules < <(find "$NVDRIVER_DIR" -type f -name '*.ko' -not -path '*/target/*' | sort)
(("${#modules[@]}" > 0)) || fail "Build returned successfully but produced no .ko modules"
printf 'Built module artifacts (not installed):\n'
printf '  %s\n' "${modules[@]}"
printf 'nvdriver build complete. No install/load/sign/boot actions were performed.\n'
