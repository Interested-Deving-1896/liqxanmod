#!/usr/bin/env bash
# Build optional nvdriver companion modules and emit a traceable artifact bundle.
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
ARTIFACT_ROOT="${NVDRIVER_ARTIFACT_DIR:-${ROOT}/artifacts/nvdriver}"
fail() { printf 'ERROR: %s\n' "$*" >&2; exit 2; }
[[ "$NVDRIVER_REF" =~ ^[0-9a-f]{40}$ ]] || fail "NVDRIVER_REF must be a full 40-character commit SHA"
[[ -n "$KERNEL_SOURCES" && -d "$KERNEL_SOURCES" ]] || fail "Set KERNEL_SOURCES to the kernel source/header tree"
[[ -n "$KERNEL_OUTPUT" && -d "$KERNEL_OUTPUT" ]] || fail "Set KERNEL_OUTPUT to the configured kernel build output tree"
[[ "$KERNEL_ARCH" == "x86" || "$KERNEL_ARCH" == "arm64" ]] || fail "Set KERNEL_ARCH explicitly (x86 or arm64)"
[[ -f "$KERNEL_OUTPUT/.config" ]] || fail "Kernel output has no .config; build/configure the kernel first"
[[ -f "$KERNEL_OUTPUT/Module.symvers" ]] || fail "Kernel output has no Module.symvers; a complete kernel build is required"
for tool in git make python3 sha256sum tar; do command -v "$tool" >/dev/null 2>&1 || fail "Required tool not found: $tool"; done
KERNEL_SOURCES="$(realpath "$KERNEL_SOURCES")"
KERNEL_OUTPUT="$(realpath "$KERNEL_OUTPUT")"
KERNEL_RELEASE="$(make -s -C "$KERNEL_SOURCES" O="$KERNEL_OUTPUT" ARCH="$KERNEL_ARCH" kernelrelease)"
[[ -n "$KERNEL_RELEASE" ]] || fail "Could not determine kernel release from the supplied source/output"
[[ "$KERNEL_RELEASE" =~ ^[A-Za-z0-9._+-]+$ ]] || fail "Kernel release contains unsafe path characters"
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
git -C "$NVDRIVER_DIR" cat-file -e "${NVDRIVER_REF}:Makefile" 2>/dev/null || fail "Pinned commit lacks the nvdriver Makefile"
git -C "$NVDRIVER_DIR" cat-file -e "${NVDRIVER_REF}:utils.mk" 2>/dev/null || fail "Pinned commit lacks the nvdriver utils.mk build interface"
mkdir -p "${ROOT}/.cache"
BUILD_PARENT="$(mktemp -d "${ROOT}/.cache/nvdriver-build.XXXXXX")"
BUILD_DIR="${BUILD_PARENT}/checkout"
STAGE=""
ARCHIVE_TMP=""
cleanup() {
  if [[ -d "$BUILD_DIR" ]]; then
    git -C "$NVDRIVER_DIR" worktree remove --force "$BUILD_DIR" >/dev/null 2>&1 || true
  fi
  rm -rf "$BUILD_PARENT"
  [[ -z "$STAGE" || ! -d "$STAGE" ]] || rm -rf "$STAGE"
  [[ -z "$ARCHIVE_TMP" || ! -e "$ARCHIVE_TMP" ]] || rm -f "$ARCHIVE_TMP"
}
trap cleanup EXIT
git -C "$NVDRIVER_DIR" worktree add --detach "$BUILD_DIR" "$NVDRIVER_REF" >/dev/null
printf 'Building nvdriver %s against kernel %s (%s)\n' "$NVDRIVER_REF" "$KERNEL_RELEASE" "$KERNEL_ARCH"
make -C "$BUILD_DIR" -j"$JOBS" KERNEL_SOURCES="$KERNEL_SOURCES" KERNEL_OUTPUT="$KERNEL_OUTPUT" ARCH="$KERNEL_ARCH" modules
mapfile -t modules < <(find "$BUILD_DIR" -type f -name '*.ko' -not -path '*/target/*' | sort)
(("${#modules[@]}" > 0)) || fail "Build returned successfully but produced no .ko modules"
DEST="${ARTIFACT_ROOT}/${KERNEL_RELEASE}/${KERNEL_ARCH}"
mkdir -p "$DEST"
STAGE="$(mktemp -d "$DEST/.nvdriver-stage.XXXXXX")"
mkdir -p "$STAGE/modules"
for module in "${modules[@]}"; do
  relative="${module#"$BUILD_DIR"/}"
  mkdir -p "$STAGE/modules/$(dirname "$relative")"
  cp "$module" "$STAGE/modules/$relative"
done
export NVDRIVER_REF KERNEL_RELEASE KERNEL_ARCH KERNEL_SOURCES KERNEL_OUTPUT
python3 - "$STAGE" <<'PY'
import hashlib, json, os, pathlib, sys
stage = pathlib.Path(sys.argv[1])
module_root = stage / "modules"
modules = []
for path in sorted(module_root.rglob("*.ko")):
    digest = hashlib.sha256(path.read_bytes()).hexdigest()
    modules.append({"path": str(path.relative_to(stage)), "sha256": digest})
def digest(path):
    h = hashlib.sha256()
    with open(path, "rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()
manifest = {
    "schema_version": "1.0.0",
    "provider": "nvdriver",
    "source": {
        "url": "https://github.com/Interested-Deving-1896/nvdriver",
        "commit": os.environ["NVDRIVER_REF"],
    },
    "kernel": {
        "release": os.environ["KERNEL_RELEASE"],
        "arch": os.environ["KERNEL_ARCH"],
        "config_sha256": digest(pathlib.Path(os.environ["KERNEL_OUTPUT"]) / ".config"),
        "module_symvers_sha256": digest(pathlib.Path(os.environ["KERNEL_OUTPUT"]) / "Module.symvers"),
    },
    "build": {"kernel_sources": "provided-source-tree", "kernel_output": "provided-output-tree"},
    "modules": modules,
    "qualification": {
        "compile": "built",
        "load": "not-tested",
        "functional": "not-tested",
        "hardware": "not-tested"
    },
    "installation": "not-performed"
}
(stage / "nvdriver-manifest.json").write_text(json.dumps(manifest, indent=2, sort_keys=True) + "\n")
PY
(
  cd "$STAGE"
  find modules nvdriver-manifest.json -type f -print0 | sort -z | xargs -0 sha256sum > SHA256SUMS
)
archive="$DEST/nvdriver-${KERNEL_RELEASE}-${KERNEL_ARCH}-${NVDRIVER_REF:0:12}.tar.gz"
ARCHIVE_TMP="$(mktemp "${archive}.tmp.XXXXXX")"
tar --sort=name --mtime='UTC 1970-01-01' --owner=0 --group=0 --numeric-owner -czf "$ARCHIVE_TMP" -C "$STAGE" modules nvdriver-manifest.json SHA256SUMS
mv -f "$ARCHIVE_TMP" "$archive"
ARCHIVE_TMP=""
printf 'Built module artifacts (not installed):\n'
printf '  %s\n' "${modules[@]}"
printf 'Artifact bundle: %s\n' "$archive"
printf 'nvdriver build complete. No install/load/sign/boot actions were performed.\n'
