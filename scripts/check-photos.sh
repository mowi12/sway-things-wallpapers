#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Sway Things contributors
# SPDX-License-Identifier: GPL-3.0-or-later
#
# Checks the photos against their index, wallpapers.toml, so a download that Sway Things checks against the index can't
# fail for a photo that is right, and no photo carries personal data:
#
# - every file in photos/ is in the index, every entry has its file, and no path is listed twice;
# - paths are photos/first-last/what-it-shows.jpg, the directory named after the photographer;
# - every entry has all its fields; its license is LicenseRef-Sway-Things-Wallpapers and its copyright reads
#   "© YEAR PHOTOGRAPHER";
# - bytes and SHA-256 match the file, and so do width and height;
# - every photo is a JPEG of at most 3840 pixels on its longer side and at most 10 MB;
# - no photo has a GPS tag or a serial number in its metadata;
# - the photographer (EXIF Artist, IPTC By-line, XMP Creator and Credit), the copyright (EXIF Copyright, IPTC
#   CopyrightNotice, XMP Rights: the index's copyright and ". All rights reserved."), the title (XMP Title, IPTC
#   ObjectName) and the terms (XMP UsageTerms, Marked) in its metadata agree with the index;
# - LICENSE and LICENSES/LicenseRef-Sway-Things-Wallpapers.txt are identical.
#
# Check level: lint (see scripts/run-checks.sh)
#
# Usage: scripts/check-photos.sh
#
# Needs exiftool (https://exiftool.org/), yq v4 (https://github.com/mikefarah/yq), jq and sha256sum.

set -euo pipefail

# shellcheck source=scripts/lib.sh
source "$(dirname "$0")/lib.sh"
no_arguments "$@"

cd "$(dirname "$0")/.."

require exiftool jq sha256sum
if ! yq --version 2>/dev/null | grep -q mikefarah; then
  echo "error: needs yq v4 from https://github.com/mikefarah/yq" >&2
  exit 1
fi

readonly index=wallpapers.toml
readonly license=LicenseRef-Sway-Things-Wallpapers
readonly max_pixels=3840
readonly max_bytes=$((10 * 1024 * 1024))
readonly terms="Only for use as a desktop wallpaper with Sway Things. No other use, no sale, no redistribution \
outside Sway Things. See LICENSE in https://github.com/mowi12/sway-things-wallpapers"

errors=0
error() {
  echo "error: $*" >&2
  errors=$((errors + 1))
}

if ! cmp --quiet LICENSE "LICENSES/$license.txt"; then
  error "LICENSE and LICENSES/$license.txt differ"
fi

# The index as JSON, read into a variable first so a parse error stops the script.
entries=$(yq -p toml -o json "$index")
if [[ $(jq -r '.version' <<<"$entries") != 1 ]]; then
  error "$index: version must be 1"
fi
entries=$(jq -c '.wallpaper // []' <<<"$entries")

# Tracked and new files, but none that git ignores.
mapfile -t files < <(repo_files photos | LC_ALL=C sort)
mapfile -t listed < <(jq -r '.[].path // empty' <<<"$entries" | LC_ALL=C sort)

while read -r path; do
  [[ -n $path ]] && error "$index lists $path twice"
done < <(printf '%s\n' "${listed[@]}" | uniq -d)
while read -r path; do
  [[ -n $path ]] && error "$path is not in $index"
done < <(LC_ALL=C comm -23 <(printf '%s\n' "${files[@]}") <(printf '%s\n' "${listed[@]}" | uniq))

# What the files are: path, bytes and SHA-256 of each listed file that exists.
facts='[]'
for path in "${listed[@]}"; do
  if [[ ! -f $path ]]; then
    error "$index lists $path, which doesn't exist"
    continue
  fi
  bytes=$(stat --format=%s -- "$path")
  sha256=$(sha256sum -- "$path" | cut -d ' ' -f 1)
  facts=$(jq -c --arg path "$path" --argjson bytes "$bytes" --arg sha256 "$sha256" \
    '. + [{path: $path, bytes: $bytes, sha256: $sha256}]' <<<"$facts")
done

mapfile -t existing < <(jq -r '.[].path' <<<"$facts")
metadata='[]'
if ((${#existing[@]})); then
  metadata=$(exiftool -q -json -n -a -G1 -- "${existing[@]}")
fi

# One line per problem, from comparing each entry with its file and metadata.
while IFS= read -r problem; do
  [[ -n $problem ]] && error "$problem"
done < <(jq -r -n \
  --argjson entries "$entries" --argjson facts "$facts" --argjson metadata "$metadata" \
  --arg license "$license" --argjson max_pixels "$max_pixels" --argjson max_bytes "$max_bytes" --arg terms "$terms" '
  def text: if type == "array" then join(", ") else tostring end;
  def slug: ascii_downcase | gsub("[^a-z0-9]+"; "-");
  ($facts | INDEX(.path)) as $fact
  | ($metadata | INDEX(.SourceFile)) as $meta
  | $entries[]
  | . as $e
  | .path as $p
  | if $p == null then "an entry in the index has no path" else [
      ( ["path", "title", "photographer", "copyright", "license", "width", "height", "bytes", "sha256"][]
        | select(($e[.] // "") == "") | "\($p // "an entry"): \(.) is missing" ),
      ( select(($p | test("^photos/[a-z0-9]+(-[a-z0-9]+)+/[a-z0-9]+(-[a-z0-9]+)*\\.jpg$")) | not)
        | "\($p): name it photos/first-last/what-it-shows.jpg, in lower case with hyphens" ),
      ( select(($e.photographer // "") != "" and ($p | split("/")[1]) != ($e.photographer | slug))
        | "\($p): the directory of \($e.photographer) is photos/\($e.photographer | slug)/" ),
      ( select(($e.license // "") != "" and $e.license != $license) | "\($p): license must be \($license)" ),
      ( select(($e.photographer // "") != "" and ($e.copyright // "") != "")
        | select(($e.copyright | test("^© [0-9]{4} ")) and ($e.copyright | sub("^© [0-9]{4} "; "")) == $e.photographer
          | not)
        | "\($p): copyright must read \"© YEAR \($e.photographer)\"" ),
      ( $fact[$p] // empty
        | ( select(.bytes != $e.bytes) | "\($p): \(.bytes) bytes, but \($e.bytes) in the index" ),
          ( select(.sha256 != $e.sha256) | "\($p): SHA-256 is \(.sha256), but \($e.sha256) in the index" ),
          ( select(.bytes > $max_bytes) | "\($p): \(.bytes) bytes, more than \($max_bytes)" ) ),
      ( $meta[$p] // empty
        | . as $m
        | ( select($m["File:FileType"] != "JPEG") | "\($p): not a JPEG but \($m["File:FileType"])" ),
          ( "\($m["File:ImageWidth"])×\($m["File:ImageHeight"])" as $size
            | select($size != "\($e.width)×\($e.height)")
            | "\($p): \($size) pixels, but \($e.width)×\($e.height) in the index" ),
          ( select([$m["File:ImageWidth"], $m["File:ImageHeight"]] | map(tonumber) | max > $max_pixels)
            | "\($p): larger than \($max_pixels) pixels on its longer side" ),
          ( $m | keys[] | select(test("GPS|Serial"; "i")) | "\($p): personal data in its metadata: \(.)" ),
          ( ["IFD0:Artist", "IPTC:By-line", "XMP-dc:Creator", "XMP-photoshop:Credit"][]
            | select(($m[.] // "" | text) != $e.photographer) | "\($p): \(.) must be \"\($e.photographer)\"" ),
          ( "\($e.copyright). All rights reserved." as $rights
            | ["IFD0:Copyright", "IPTC:CopyrightNotice", "XMP-dc:Rights"][]
            | select(($m[.] // "" | text) != $rights) | "\($p): \(.) must be \"\($rights)\"" ),
          ( ["XMP-dc:Title", "IPTC:ObjectName"][]
            | select(($m[.] // "" | text) != $e.title) | "\($p): \(.) must be \"\($e.title)\"" ),
          ( select(($m["XMP-xmpRights:UsageTerms"] // "" | text) != $terms)
            | "\($p): XMP-xmpRights:UsageTerms must be the terms in CONTRIBUTING.md" ),
          ( select(($m["XMP-xmpRights:Marked"] // "" | tostring | ascii_downcase) != "true")
            | "\($p): XMP-xmpRights:Marked must be True" ) )
    ] | .[] end')

if ((errors)); then
  echo "$errors problem(s) with the photos; see CONTRIBUTING.md#adding-a-photo." >&2
  exit 1
fi
echo "All ${#listed[@]} photo(s) agree with $index."
