#!/usr/bin/env bash
# Compile the installer with Inno Setup (ISCC) inside the dev container.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

mkdir -p "${ROOT_DIR}/output"

iscc "${ROOT_DIR}/src/iss/setup.iss"
