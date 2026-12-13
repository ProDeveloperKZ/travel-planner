#!/usr/bin/env bash
set -euo pipefail

HTTP_LEAKS=$(grep -rl "package:http" lib/ | grep -v -e "core/api" -e "_repository.dart" || true)
MATERIAL_LEAKS=$(grep -rl "package:flutter/material" lib/ | grep -e "_model.dart" -e "_repository.dart" -e "core/api" || true)
PRINT_LEAKS=$(grep -rn "print(" lib/ || true)
SWALLOW_LEAKS=$(grep -rnE "catch\s*\([^)]*\)\s*\{\s*\}" lib/ || true)

for leak in "$HTTP_LEAKS" "$MATERIAL_LEAKS" "$PRINT_LEAKS" "$SWALLOW_LEAKS"; do
  if [ -n "$leak" ]; then
    echo "$leak"
  fi
done

if [ -n "$HTTP_LEAKS" ] || [ -n "$MATERIAL_LEAKS" ] || [ -n "$PRINT_LEAKS" ] || [ -n "$SWALLOW_LEAKS" ]; then
  exit 1
fi
