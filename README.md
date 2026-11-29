# Sway Things Wallpapers

Photos that [Sway Things](https://github.com/mowi12/sway-things), the settings app for the sway Wayland compositor and
SwayFX, offers as wallpapers. They were taken by the people behind Sway Things and by photographer friends.

The photos are **not** free to use: their photographers keep all rights, and you may only use them as the wallpaper of
your own desktop with Sway Things. See [License](#license).

## How Sway Things uses them

Sway Things doesn't ship the photos in its packages. Its Wallpaper page offers them as a collection and downloads them
from this repository only when you ask for them, after saying how many photos and megabytes it will fetch. The command
`sway-things wallpaper download` does the same from a terminal. Both are planned for an upcoming release of Sway Things.

- Each release of Sway Things carries a copy of the index, [`wallpapers.toml`](wallpapers.toml), of one tag of this
  repository (`2026.1`, `2026.2`, …), and downloads every photo from that tag.
- A downloaded photo is kept only if its SHA-256 matches the index.
- Tags never move and are never deleted, so the photos a release of Sway Things knows stay where it looks for them.

## Photos

| Photographer | Directory |
| --- | --- |
| Niko Burkert | [`photos/niko-burkert/`](photos/niko-burkert/) |
| Christoph Schmid | [`photos/christoph-schmid/`](photos/christoph-schmid/) |

`wallpapers.toml` lists every photo with its title, photographer, copyright, size in pixels, size in bytes and SHA-256.
Each photo is a JPEG of at most 3840 pixels on its longer side, without camera serial numbers or GPS positions, and
carries its photographer, copyright and terms in its own metadata (EXIF, IPTC and XMP).

## License

The photos are not covered by the GPL like the rest of Sway Things. Their photographers keep all rights. Anyone using
Sway Things may use them as the wallpaper of their own desktop, on as many of their own devices as they like. Nothing
else is allowed: no sale, no use anywhere else, no redistribution outside Sway Things, no commercial use, no edited
versions, no training of machine learning models. The full terms are in [LICENSE](LICENSE).

Everything else in this repository (the index, scripts, workflows and docs) is under the GNU General Public License v3.0
or later, as Sway Things is. [REUSE.toml](REUSE.toml) says which license covers which file.

## Contributing

To offer your photos, open an [Offer Photos](https://github.com/mowi12/sway-things-wallpapers/issues/new/choose) issue.
For a wrong credit, a broken file or a takedown request, open a Problem with a Photo issue. How to prepare and add a
photo, and the rules for this repository, are in [CONTRIBUTING.md](CONTRIBUTING.md). Problems with the app itself belong
in the [Sway Things issues](https://github.com/mowi12/sway-things/issues).
