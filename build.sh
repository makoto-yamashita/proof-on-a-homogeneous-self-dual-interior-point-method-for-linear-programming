#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

if ! command -v lake >/dev/null 2>&1; then
  echo "error: lake command was not found. Please run ./setup.sh after installing Lean." >&2
  exit 1
fi

if [ ! -e .lake/packages ]; then
  echo "warning: .lake/packages does not exist yet. Run ./setup.sh first if dependencies are missing." >&2
elif [ -d .lake/packages ] && [ ! -L .lake/packages ]; then
  cat >&2 <<'MSG'
warning: .lake/packages is a local directory, not a symlink.
This can duplicate mathlib and its dependencies for each project.
To use shared packages, run:
  rm -rf .lake/packages
  ./setup.sh
MSG
fi

lake build HSDInteriorPointLP
