# Contributing to Sway Things Wallpapers

Thanks for your interest! This repository holds the photos that [Sway Things](https://github.com/mowi12/sway-things)
offers as wallpapers. Please follow our [Code of Conduct](CODE_OF_CONDUCT.md), and report security issues privately as
described in [SECURITY.md](SECURITY.md), never in public issues.

## Issues

- Use the **issue forms**: Offer Photos, to contribute photos of your own, and Problem with a Photo, for a wrong credit,
  a broken file or a takedown request. Blank issues are disabled. Problems with the app belong in the
  [Sway Things issues](https://github.com/mowi12/sway-things/issues).
- The **issue type** says what sort of work it is: Bug, Feature, Maintenance, Docs or Security. The forms set it, so
  titles carry no prefix.
- **Labels** are defined in [.github/labels.yml](.github/labels.yml). To change a label, edit the file. The PR shows a
  preview, and `scripts/sync-labels.sh` applies it after merge. Labels created on github.com get deleted.
- **Assign yourself** when you start working on an issue.

## Pull requests

- **Trunk-based.** `main` is the only long-lived branch and is always green.
- **Branch names:** `<type>/<issue>-<slug>`, where the type is the conventional commit type of the PR's main purpose and
  the slug is the issue's full title in kebab case, as GitHub's "Create a branch" makes it:
  `feat/12-add-photos-by-jane-doe`.
- **PR titles** are the title of the linked issue, without a type prefix. Link the issue with `Closes #N`.
- **Every change goes through a pull request**:
  - all required CI checks must pass, and **nobody can bypass them**;
  - **one approving review** is required (the repository owner may bypass the review, never CI);
  - new commits dismiss earlier approvals, and all review conversations must be resolved;
  - no force pushes to `main`.
- **Merge commits only**: a PR lands as a merge commit, and every commit of the PR stays in the history as is. Keep
  commits meaningful and conventional, and clean them up with an interactive rebase before merging. Branches are deleted
  automatically after merge.
- **Updating your branch:** rebase onto `main` (or use **Update with rebase**), never merge `main` in.
- **Labels and milestones go on the issue**, not on the PR.
- Fill in the PR template checklist (tick each item, or cross it out with a reason).

## Commit messages

We use [Conventional Commits](https://www.conventionalcommits.org/) with the types of
[.conventional-commit-types.json](.conventional-commit-types.json), the same as Sway Things. The JSON file is the source
of truth, and CI checks **every commit** of a PR against it.

| Type | Use for |
| --- | --- |
| `feat` | Adds or removes photos |
| `fix` | Corrects a photo's file, metadata or index entry |
| `docs` | Changes only documentation |
| `build` | Tool versions |
| `ci` | CI configuration and scripts |
| `chore` | Maintenance, e.g. `.gitignore` |

**Scope** is a photographer's directory or an area: `feat(niko-burkert): add three winter photos`,
`fix(christoph-schmid): correct the title of the rocky coast`, `ci(photos): check the XMP rights`. Write in American
English, the language of the whole project.

## Rules (non-negotiable)

1. **Only photos whose photographer agreed to [the license](LICENSE)**, in writing, in the Offer Photos issue or in the
   pull request that adds them.
2. **No personal data in a photo.** Camera serial numbers and GPS positions are stripped, and no photo shows a person
   who could be recognized without their consent.
3. **A tagged photo never changes.** Tags are never moved or deleted, and a file in a tag is never rewritten in place. A
   corrected photo gets a new tag; a photo that has to go is removed from `main` and from the next tag.
4. **One file per photo, plain git.** No archives, no Git LFS: the app downloads each photo from
   `raw.githubusercontent.com`, which serves only the pointer of an LFS file.
5. **REUSE.** Every file declares its copyright and license, through an SPDX header or [REUSE.toml](REUSE.toml).
6. **Pin GitHub Actions to a full commit SHA**, with the version as a comment, and download tools only at a pinned
   version with a checked SHA-256 (`tools/binaries.txt`, `scripts/install-tool.sh`). Every workflow job gets only the
   `permissions` it needs. Workflow, job and step names use Title Case.
7. **Check commands live only in `scripts/`.** Workflows and the `justfile` call the scripts, never repeat a command.

## Adding a photo

1. Put it into the photographer's directory, `photos/first-last/`, named after what it shows in lower case with hyphens:
   `photos/jane-doe/lighthouse-at-dawn.jpg`.
2. Scale it down to at most 3840 pixels on its longer side (never up) and save it as JPEG with quality 90.
3. Strip its metadata, then write the photographer, copyright, title and terms into it, as the existing photos have them
   (`exiftool -a -G1 <photo>` shows them). The terms must be exactly these:

   ```sh
   terms='Only for use as a desktop wallpaper with Sway Things. No other use, no sale,'
   terms+=' no redistribution outside Sway Things. See LICENSE in https://github.com/mowi12/sway-things-wallpapers'
   exiftool -all= -overwrite_original photo.jpg
   exiftool -overwrite_original \
     -Artist='Jane Doe' -IPTC:By-line='Jane Doe' -XMP-dc:Creator='Jane Doe' -XMP-photoshop:Credit='Jane Doe' \
     -Copyright='© 2026 Jane Doe. All rights reserved.' -IPTC:CopyrightNotice='© 2026 Jane Doe. All rights reserved.' \
     -XMP-dc:Rights='© 2026 Jane Doe. All rights reserved.' -XMP-xmpRights:Marked=True \
     -XMP-xmpRights:UsageTerms="$terms" \
     -XMP-dc:Title='Lighthouse at dawn' -IPTC:ObjectName='Lighthouse at dawn' photo.jpg
   ```

4. Add it to [wallpapers.toml](wallpapers.toml) with its size in pixels, its size in bytes and its SHA-256, and add the
   photographer's directory and copyright years to [REUSE.toml](REUSE.toml) if it is a new photographer or a new year.
5. Run the checks (see below). `scripts/check-photos.sh` says what doesn't match.

## Checks

**Every check is one script in `scripts/`, and that script is the only place its command is written down**, so local
runs and CI can't drift. Run them before pushing:

```sh
just check              # run every check
just checks             # list every check
scripts/check-photos.sh # or run a single check directly
just fmt                # format Markdown, TOML, YAML and JSON
```

Every script prints its header with `-h` or `--help`, names the tools it needs and refuses arguments it doesn't know.
`npm ci --prefix tools` installs the npm tools where the scripts find them; install the PyPI ones into a virtual
environment with `pip install --require-hashes -r tools/requirements.txt`. `scripts/install-tool.sh NAME…` installs the
tools of `tools/binaries.txt` from their GitHub releases (into `target/tools`, unless `--dir` says otherwise).

| Check | Tools |
| --- | --- |
| Formatting | `dprint` for Markdown (120 columns), TOML, YAML and JSON |
| Lints | `markdownlint-cli2`, `actionlint`, `shellcheck` |
| Spelling | `typos`, locale en-US |
| Links | `lychee --offline` (relative links and anchors) |
| Licensing | `reuse lint` |
| Commits | every PR commit against `.conventional-commit-types.json` |
| Photos | `scripts/check-photos.sh` with `exiftool`: every photo is in the index and every entry has its photo; bytes, size in pixels and SHA-256 match; JPEG of at most 3840 pixels; no GPS or serial numbers; photographer, copyright, title and terms in the metadata agree with the index; file names; `LICENSE` and `LICENSES/LicenseRef-Sway-Things-Wallpapers.txt` are identical |
| Code scanning | CodeQL default setup for GitHub Actions, on every PR and weekly |

Editors pick up indentation and line endings from `.editorconfig`.

## Releases

A tag names a set of photos that a release of Sway Things downloads: calendar versions, `2026.1`, `2026.2`, … The
maintainer pushes a signed, annotated tag after the photos are merged; the tag ruleset lets nobody else create one, and
nobody move or delete one. Sway Things then picks up the new tag with its `scripts/update-wallpapers.sh <tag>`, which
copies the tag's index into the app.

## AI-assisted contributions

AI agents follow [AGENTS.md](AGENTS.md). The same rules, checks and review standards apply to human and AI-written work.
