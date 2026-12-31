#!/usr/bin/env bash
set -euo pipefail

# Resolve repository root regardless of current working directory.
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUTPUT="${1:-/tmp/agent-regia-repomix.xml}"

npx --yes repomix \
  --ignore "workers.local.yaml,.idea/**,.git/**,*.log" \
  --output "${OUTPUT}" \
  "${REPO_ROOT}"

echo "Repomix written to: ${OUTPUT}"
