#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

if ! command -v lake >/dev/null 2>&1; then
  cat >&2 <<'MSG'
error: lake command was not found.
Please install Lean with elan first:
  https://lean-lang.org/install/
MSG
  exit 1
fi

if ! command -v git >/dev/null 2>&1; then
  echo "error: git command was not found. Please install git first." >&2
  exit 1
fi

LEAN_TOOLCHAIN="$(cat lean-toolchain 2>/dev/null || true)"
LEAN_TAG="${LEAN_TOOLCHAIN##*:}"
if [ -z "$LEAN_TAG" ] || [ "$LEAN_TAG" = "$LEAN_TOOLCHAIN" ]; then
  LEAN_TAG="unknown-toolchain"
fi

DEFAULT_PACKAGES_DIR="$HOME/.cache/lean/lake-packages-${LEAN_TAG}"
SHARED_PACKAGES_DIR="${1:-${LAKE_SHARED_PACKAGES_DIR:-$DEFAULT_PACKAGES_DIR}}"

mkdir -p "$SHARED_PACKAGES_DIR"
ABS_SHARED_PACKAGES="$(cd "$SHARED_PACKAGES_DIR" && pwd)"

mkdir -p .lake

if [ -L .lake/packages ]; then
  CURRENT_TARGET="$(readlink .lake/packages)"
  if [ "$CURRENT_TARGET" != "$ABS_SHARED_PACKAGES" ]; then
    echo "Replacing .lake/packages symlink."
    rm .lake/packages
    ln -s "$ABS_SHARED_PACKAGES" .lake/packages
  fi
elif [ -d .lake/packages ]; then
  if [ -z "$(find .lake/packages -mindepth 1 -maxdepth 1 -print -quit)" ]; then
    rmdir .lake/packages
    ln -s "$ABS_SHARED_PACKAGES" .lake/packages
  else
    cat >&2 <<MSG
error: .lake/packages already exists as a non-empty local directory.
This directory usually contains downloaded dependencies such as mathlib,
batteries, importGraph, Qq, and aesop.

To switch this project to shared packages, run:
  rm -rf .lake/packages
  ./setup.sh

This removes only downloaded Lake dependency packages in this project.
It does not remove your .lean files.
MSG
    exit 1
  fi
else
  ln -s "$ABS_SHARED_PACKAGES" .lake/packages
fi

echo "Using shared Lake packages directory:"
echo "  $ABS_SHARED_PACKAGES"

if [ -f lake-manifest.json ] && [ "${FORCE_LAKE_UPDATE:-0}" != "1" ]; then
  echo "lake-manifest.json already exists; skipping lake update."
else
  if [ "${SKIP_LAKE_UPDATE:-0}" = "1" ]; then
    echo "Skipping lake update because SKIP_LAKE_UPDATE=1."
  else
    echo "Running lake update."
    echo "Existing packages in the shared directory will be reused when possible."
    echo "On the first setup, this may download mathlib and its dependencies."
    lake update
  fi
fi

if [ "${SKIP_MATHLIB_CACHE_GET:-0}" = "1" ]; then
  echo "Skipping Mathlib cache download because SKIP_MATHLIB_CACHE_GET=1."
elif find "$ABS_SHARED_PACKAGES/mathlib/.lake/build/lib/lean" \
    \( -name 'Mathlib.olean' -o -name 'Basic.olean' \) \
    2>/dev/null | grep -q .; then
  echo "Mathlib .olean files already exist; skipping cache download."
else
  echo "Downloading Mathlib .olean cache."
  echo "This is normally needed only once for the shared packages directory."
  lake exe cache get
fi

cat <<MSG

Setup finished.
Build with:
  ./build.sh

Optional environment variables:
  LAKE_SHARED_PACKAGES_DIR=/path/to/shared/packages ./setup.sh
  SKIP_LAKE_UPDATE=1 ./setup.sh
  SKIP_MATHLIB_CACHE_GET=1 ./setup.sh
  FORCE_LAKE_UPDATE=1 ./setup.sh
MSG
