#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Sway Things contributors
# SPDX-License-Identifier: GPL-3.0-or-later
#
# Checks the formatting of Markdown, TOML, YAML and JSON files with dprint, configured in dprint.json. With --fix,
# formats the files instead.
#
# Check level: lint (see scripts/run-checks.sh)
#
# Usage: scripts/check-fmt.sh [--fix]
#
# Needs dprint (https://dprint.dev/install/).

set -euo pipefail

# shellcheck source=scripts/lib.sh
source "$(dirname "$0")/lib.sh"
help_option "$@"

fix=false
case "${1-}" in
  "") ;;
  --fix) fix=true ;;
  *)
    echo "usage: $0 [--fix]" >&2
    exit 2
    ;;
esac

cd "$(dirname "$0")/.."

require dprint

if "$fix"; then
  dprint fmt
else
  dprint check
fi
