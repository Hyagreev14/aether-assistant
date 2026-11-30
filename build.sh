#!/usr/bin/env bash
set -Eeuo pipefail

# WSL entry point. The executable must be built with native Windows Python.

if ! grep -qi microsoft /proc/version 2>/dev/null; then
  echo "Error: run this script from WSL Ubuntu." >&2
  exit 1
fi
if ! command -v powershell.exe >/dev/null 2>&1; then
  echo "Error: powershell.exe was not found. Check that WSL interop is enabled." >&2
  exit 1
fi
if ! command -v wslpath >/dev/null 2>&1; then
  echo "Error: wslpath is unavailable; this script needs WSL." >&2
  exit 1
fi

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
WINDOWS_PROJECT_DIR="$(wslpath -w "$PROJECT_DIR")"
WINDOWS_SCRIPT="$(wslpath -w "$PROJECT_DIR/scripts/build-windows.ps1")"

echo "AETHER Windows build"
echo "Project: $PROJECT_DIR"
echo "Using native Windows Python through PowerShell."

powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "$WINDOWS_SCRIPT" -ProjectDir "$WINDOWS_PROJECT_DIR"
STATUS=$?
if [[ $STATUS -ne 0 ]]; then
  echo "Windows build failed (exit code $STATUS)." >&2
  exit "$STATUS"
fi

echo "Build finished. Check: $PROJECT_DIR/dist/AETHER.exe"
