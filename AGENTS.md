# AGENTS

## Overview

Sway Things Wallpapers holds the photos that [Sway Things](https://github.com/mowi12/sway-things) offers as wallpapers,
with their index `wallpapers.toml`. The app downloads them from a tag of this repository through
`raw.githubusercontent.com` and keeps a photo only if its SHA-256 matches the index. There is no code to build: the
repository is photos, their index, the checks that keep both right, and docs.

This file is the entry point for agents. It states the hard rules and the traps, and links the canonical docs instead of
restating them.

## Canonical documentation

- `README.md`: what this is, how Sway Things uses it, photographers, license summary
- `CONTRIBUTING.md`: workflow (issues, branches, pull requests, commits), rules, adding a photo, checks, releases
- `LICENSE` (identical to `LICENSES/LicenseRef-Sway-Things-Wallpapers.txt`): the terms of the photos
- `.conventional-commit-types.json`: the allowed commit types, source of truth

## Structure

```text
.
├── photos/          # one directory per photographer (first-last/), one JPEG per photo
├── wallpapers.toml  # the index: path, title, photographer, copyright, license, width, height, bytes, sha256
├── LICENSE          # the photos' terms; LICENSES/ holds it again for REUSE, next to the GPL of everything else
├── scripts/         # one script per check (check-*.sh), the ONLY place a check command lives; run-checks.sh runs
│                    #   them; lib.sh holds the shared helpers; every script explains itself with --help
├── tools/           # pinned check tools: npm and pip with hashes, binaries.txt for scripts/install-tool.sh
├── .github/         # workflows (install tools, then call scripts/), issue forms, labels.yml, dependabot.yml, PR template
├── justfile         # convenience wrapper around scripts/ (`just` lists the recipes)
└── REUSE.toml, dprint.json, .markdownlint-cli2.yaml, _typos.toml, lychee.toml, .editorconfig
```

## Hard rules

Never break these, even if a task seems to ask for it. Ask instead. They are the
[rules](CONTRIBUTING.md#rules-non-negotiable), numbered the same.

1. **Only photos whose photographer agreed to the license.**
2. **No personal data in a photo:** no camera serial numbers, no GPS positions, no recognizable people without consent.
3. **A tagged photo never changes.** Never move or delete a tag, never rewrite a tagged file in place.
4. **One file per photo, plain git.** No archives, no Git LFS.
5. **REUSE:** every file declares its copyright and license.
6. **Workflows:** actions pinned to a full SHA, downloaded tools pinned with their SHA-256, least-privilege permissions.
7. **Check commands live only in `scripts/`.**

## Traps

- **Changing a photo's metadata changes its bytes and SHA-256:** update its entry in `wallpapers.toml` in the same
  commit. `scripts/check-photos.sh` says what doesn't match.
- **`LICENSE` and `LICENSES/LicenseRef-Sway-Things-Wallpapers.txt` must stay identical**; the photo check compares them.
- **A new photographer or a new copyright year** needs an entry in `REUSE.toml`, or `reuse lint` fails.
- **Don't change the license text** without the maintainer: it is the photographers' terms.
- Before finishing, run `just fmt` and `just check`.

## Conventions

- Conventional Commits with the types from `.conventional-commit-types.json`, scope = photographer directory or area.
  PRs land as merge commits, so every commit must be meaningful on its own. Rebase, never merge `main` in.
- Branches: `<type>/<issue>-<slug of the issue's full title>`. PR title = issue title, `Closes #N`; labels belong on the
  issue, not the PR.
- Don't hard-wrap PR descriptions, issue bodies or comments: GitHub renders every line break there.
- American English everywhere. Labels only through `.github/labels.yml`.
