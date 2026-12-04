#!/usr/bin/env bash
# Fails when a lib file is neither in the mutation plan nor listed as excluded.
set -euo pipefail
cd "$(dirname "$0")/.."
missing=$(comm -23 \
  <(git ls-files 'lib/*.dart' | sort) \
  <({ grep -o '"file": "[^"]*"' mutation/plan.json | cut -d'"' -f4; grep -v '^#' mutation/excluded.txt | cut -d' ' -f1; } | sort))
if [ -n "$missing" ]; then
  echo "::error::Add these files to mutation/plan.json or mutation/excluded.txt:"
  echo "$missing"
  exit 1
fi
