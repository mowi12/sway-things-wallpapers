# Security policy

This repository holds photos that Sway Things downloads and checks against the SHA-256 in its index. The app itself is
in [mowi12/sway-things](https://github.com/mowi12/sway-things), with its own
[security policy](https://github.com/mowi12/sway-things/blob/main/SECURITY.md).

## Reporting a vulnerability

**Please don't open a public issue.** Report it privately through GitHub instead:
[Report a vulnerability](https://github.com/mowi12/sway-things-wallpapers/security/advisories/new) (or the repository's
**Security** tab → **Report a vulnerability**).

Reports in these areas are particularly welcome:

- a photo whose content differs from what the index or its tag promises, or a tag that moved;
- a crafted photo file meant to attack an image decoder;
- personal data in a photo that the checks missed (GPS positions, serial numbers);
- supply chain issues in the CI workflows or the check tools.

## What to expect

Sway Things is a volunteer project, so responses are best effort. We'll confirm that we received your report, discuss it
with you in the private advisory, and publish the advisory once it is fixed. We credit reporters in the advisory unless
you prefer otherwise.

## Credit and takedown requests

A wrong credit or a request to take a photo down isn't a security issue: open a
[Problem with a Photo](https://github.com/mowi12/sway-things-wallpapers/issues/new/choose) issue. If it can't be public,
report it privately as above.
