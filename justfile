# SPDX-FileCopyrightText: 2026 Sway Things contributors
# SPDX-License-Identifier: GPL-3.0-or-later

# List the recipes
[private]
default:
    @just --list --unsorted

# Run every offline check, like CI
check:
    scripts/run-checks.sh lint

# Run every check, also the ones that need the network
check-all:
    scripts/run-checks.sh all

# List every check with its level
checks:
    scripts/run-checks.sh --list

# Format Markdown, TOML, YAML and JSON files
fmt:
    scripts/check-fmt.sh --fix
