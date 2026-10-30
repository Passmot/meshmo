#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
if [[ "${1:-debug}" != debug ]]; then
  echo 'Only debug builds are supported. Release signing is not configured.' >&2
  exit 2
fi
shift "$(( $# > 0 ? 1 : 0 ))"
exec python3 "$ROOT/scripts/build.py" android "$@"
