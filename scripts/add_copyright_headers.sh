#!/usr/bin/env bash
# Copyright 2026 Anthropic PBC
# SPDX-License-Identifier: Apache-2.0
#
# Add SPDX short-form copyright headers to all first-party .py files. Skips
# third_party/ and any file that already has the header.
set -euo pipefail
cd "$(dirname "$0")/.."

HEADER='# Copyright 2026 Anthropic PBC
# SPDX-License-Identifier: Apache-2.0'

find src runner scripts -name "*.py" -not -path "*/third_party/*" -not -path "*/.venv/*" -not -path "*/__pycache__/*" | while read -r f; do
  if head -3 "$f" | grep -q "SPDX-License-Identifier"; then
    continue
  fi
  if head -1 "$f" | grep -q "^#!"; then
    # Preserve shebang line.
    { head -1 "$f"; echo "$HEADER"; tail -n +2 "$f"; } > "$f.tmp"
  else
    { echo "$HEADER"; cat "$f"; } > "$f.tmp"
  fi
  mv "$f.tmp" "$f"
  echo "  $f"
done
