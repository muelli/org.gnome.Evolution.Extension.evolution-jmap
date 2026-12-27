# evolution-jmap Flatpak repository

This repository builds [evolution-jmap](https://github.com/muelli/evolution-jmap) as a Flatpak extension.
It adds JMAP support to Evolution.

These are unofficial test builds.
They may contain release candidates.
You need Evolution from Flathub.
The builds are for x86_64 only.

## Install

```bash
flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install --user flathub org.gnome.Evolution

flatpak remote-add --user --if-not-exists evolution-jmap https://muelli.github.io/org.gnome.Evolution.Extension.evolution-jmap/evolution-jmap.flatpakrepo
flatpak install --user evolution-jmap org.gnome.Evolution.Extension.evolution-jmap
flatpak kill org.gnome.Evolution
```

Then start Evolution again.

## Update

```bash
flatpak update
flatpak kill org.gnome.Evolution
```

## Uninstall

```bash
flatpak uninstall --user org.gnome.Evolution.Extension.evolution-jmap
flatpak remote-delete --user evolution-jmap
flatpak kill org.gnome.Evolution
```

## Install from a bundle

Download the `.flatpak` file from the releases page of this repository. Then run:

```bash
flatpak install --user ./evolution-jmap-TAG-x86_64.flatpak
flatpak kill org.gnome.Evolution
```

## Build a new version

```bash
./update-sources.sh TAG
```

Commit the changes and push them to `master`.
The release workflow builds, checks and publishes the new version.
It also builds again when Flathub updates Evolution.

## Setup of this repository

- Set Settings > Pages > Source to "GitHub Actions".
- Add the secret `GPG_PRIVATE_KEY`. It is an ASCII-armored private key without a passphrase.

Without the secret, the workflow only builds, checks and uploads a bundle.
It does not publish anything.

## Known problems

A contact photo can be only a web link.
Evolution 3.62 deletes such a photo when you edit that contact.

## Origin

The code and this packaging were written with AI help (Claude).
This repository is not a Flathub submission.
Do not submit its manifest to Flathub.

## Bugs

Report bugs in the [issues of muelli/evolution-jmap](https://github.com/muelli/evolution-jmap/issues).

## Licence

AGPL-3.0-or-later. See [LICENSE](LICENSE).
