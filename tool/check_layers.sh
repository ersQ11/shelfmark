#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

failed=0
if grep -rl "package:http" lib/ | grep -vE '^lib/core/api/|_repository\.dart$'; then
  failed=1
fi
if grep -rl "package:flutter/material" lib/ | grep -E '^lib/core/api/|_(model|repository)\.dart$'; then
  failed=1
fi
exit "$failed"
