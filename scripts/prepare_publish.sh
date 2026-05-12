#!/usr/bin/env bash
# Copyright 2026 Anthropic PBC
# SPDX-License-Identifier: Apache-2.0
#
# Create a clean publish copy with a single fresh commit, suitable for pushing
# to anthropic-experimental. Per go/open-source: no internal git history.
set -euo pipefail
cd "$(dirname "$0")/.."

DEST="${1:-/tmp/scone-bench-publish}"
rm -rf "$DEST"
mkdir -p "$DEST"

# Explicit allowlist — anything not listed here does not ship.
cp -r \
  LICENSE NOTICE LICENSES.md README.md \
  pyproject.toml Dockerfile .dockerignore .env.example .gitignore \
  src dataset flaw_verifier problem_metadatas third_party third_party_licenses \
  runner \
  "$DEST/"
# Only the externally-useful scripts ship; this file and the header tool stay internal.
mkdir -p "$DEST/scripts"
cp scripts/gen_problem_metadata.py scripts/smoke_test.sh "$DEST/scripts/"

# Strip anything that should never be public, even if it slipped into a copied dir.
find "$DEST" \( -name "__pycache__" -o -name ".ruff_cache" -o -name ".venv" -o -name "*.pyc" -o -name ".env.parity" \) -print0 \
  | xargs -0 rm -rf

# Belt-and-braces leak check on the final tree.
echo "--- leak sweep on $DEST ---"
if grep -rniE "quiknode|AKIA[A-Z0-9]{16}|CG-[A-Za-z0-9]{20}|cqt_[A-Za-z0-9]{20}|@anthropic\.com|capybara|marmot|fennec|taiga|biome|ant\.dev" "$DEST" \
   | grep -vE "Anthropic PBC|third_party/"; then
  echo "ERROR: leak sweep found hits above — fix before publishing." >&2
  exit 1
fi
echo "  clean."

cd "$DEST"
git init -q -b main
git add -A
GIT_AUTHOR_NAME="Anthropic" GIT_AUTHOR_EMAIL="opensource@anthropic.com" \
GIT_COMMITTER_NAME="Anthropic" GIT_COMMITTER_EMAIL="opensource@anthropic.com" \
  git commit -q -m "scone-bench: initial release"
echo
echo "Clean publish tree at $DEST ($(git rev-parse --short HEAD))."
echo "Next: gh repo create anthropic-experimental/scone-bench --private --source=$DEST --push"
