#!/usr/bin/env bash
# Hermetic integration test for the nvdriver adapter; builds a fake module only.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT

mkdir -p "$TMP/kernel-src" "$TMP/kernel-out"
printf 'CONFIG_MODULES=y\n' > "$TMP/kernel-out/.config"
printf 'fixture symbols\n' > "$TMP/kernel-out/Module.symvers"
cat > "$TMP/kernel-src/Makefile" <<'MAKE'
.PHONY: kernelrelease
kernelrelease:
	@printf '%s\n' 'fixture-1.2.3'
MAKE

git init --bare "$TMP/nvdriver.git" >/dev/null
git clone "$TMP/nvdriver.git" "$TMP/nvdriver-work" >/dev/null 2>&1
git -C "$TMP/nvdriver-work" config user.name 'nvdriver fixture'
git -C "$TMP/nvdriver-work" config user.email 'fixture@example.invalid'
cat > "$TMP/nvdriver-work/Makefile" <<'MAKE'
.PHONY: modules
modules:
	@mkdir -p kernel-open
	@printf 'fixture module for %s\n' "$(KERNEL_OUTPUT)" > kernel-open/nvidia_rs.ko
MAKE
: > "$TMP/nvdriver-work/utils.mk"
git -C "$TMP/nvdriver-work" add Makefile utils.mk
git -C "$TMP/nvdriver-work" commit -m 'fixture nvdriver source' >/dev/null
git -C "$TMP/nvdriver-work" branch -M main
git -C "$TMP/nvdriver-work" push origin main >/dev/null 2>&1
PIN="$(git -C "$TMP/nvdriver-work" rev-parse HEAD)"

NVDRIVER_REPO="$TMP/nvdriver.git" \
NVDRIVER_REF="$PIN" \
NVDRIVER_DIR="$TMP/nvdriver-cache" \
NVDRIVER_ARTIFACT_DIR="$TMP/artifacts" \
KERNEL_SOURCES="$TMP/kernel-src" \
KERNEL_OUTPUT="$TMP/kernel-out" \
KERNEL_ARCH=x86 JOBS=1 \
bash "$ROOT/scripts/build-nvdriver.sh"

ARCHIVE="$TMP/artifacts/fixture-1.2.3/x86/nvdriver-fixture-1.2.3-x86-${PIN:0:12}.tar.gz"
test -s "$ARCHIVE"
mkdir "$TMP/extracted"
tar -xzf "$ARCHIVE" -C "$TMP/extracted"
(
  cd "$TMP/extracted"
  sha256sum -c SHA256SUMS
)
python3 - "$TMP/extracted/nvdriver-manifest.json" "$PIN" "$TMP/kernel-out" <<'PY'
import hashlib, json, pathlib, sys
manifest_path, pin, kernel_out = sys.argv[1:]
m = json.loads(pathlib.Path(manifest_path).read_text())
assert m["provider"] == "nvdriver"
assert m["source"]["commit"] == pin
assert m["kernel"]["release"] == "fixture-1.2.3"
assert m["kernel"]["arch"] == "x86"
assert m["kernel"]["config_sha256"] == hashlib.sha256((pathlib.Path(kernel_out)/".config").read_bytes()).hexdigest()
assert m["kernel"]["module_symvers_sha256"] == hashlib.sha256((pathlib.Path(kernel_out)/"Module.symvers").read_bytes()).hexdigest()
assert m["qualification"] == {"compile":"built","load":"not-tested","functional":"not-tested","hardware":"not-tested"}
assert m["installation"] == "not-performed"
assert len(m["modules"]) == 1 and m["modules"][0]["path"] == "modules/kernel-open/nvidia_rs.ko"
PY
echo "Hermetic nvdriver artifact fixture passed (fake module; no kernel or hardware build)."
