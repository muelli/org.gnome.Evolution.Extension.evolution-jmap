# evolution-jmap Flatpak repository

This repository builds [evolution-jmap](https://github.com/muelli/evolution-jmap) as a Flatpak extension.
It adds JMAP support to Evolution.

These are unofficial builds.
You need Evolution from Flathub.
The builds are for x86_64 only.

There are two repositories:

- `evolution-jmap-stable` has only releases.
- `evolution-jmap` has releases and release candidates.

Use only one of them.

## Install

```bash
flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install --user flathub org.gnome.Evolution

flatpak remote-add --user --if-not-exists evolution-jmap-stable https://muelli.github.io/org.gnome.Evolution.Extension.evolution-jmap/evolution-jmap-stable.flatpakrepo
flatpak install --user evolution-jmap-stable org.gnome.Evolution.Extension.evolution-jmap
flatpak kill org.gnome.Evolution
```

Then start Evolution again.

To get release candidates too, use these commands instead of the last three:

```bash
flatpak remote-add --user --if-not-exists evolution-jmap https://muelli.github.io/org.gnome.Evolution.Extension.evolution-jmap/evolution-jmap.flatpakrepo
flatpak install --user evolution-jmap org.gnome.Evolution.Extension.evolution-jmap
flatpak kill org.gnome.Evolution
```

To change from one repository to the other, uninstall the extension first.
Your accounts and mail stay.

## Update

```bash
flatpak update
flatpak kill org.gnome.Evolution
```

## Uninstall

```bash
flatpak uninstall --user org.gnome.Evolution.Extension.evolution-jmap
flatpak remote-delete --user evolution-jmap-stable
flatpak kill org.gnome.Evolution
```

If you used the other repository, delete the remote `evolution-jmap` instead.

## Install from a bundle

Download the `.flatpak` file from the releases page of this repository. Then run:

```bash
flatpak install --user ./evolution-jmap-TAG-x86_64.flatpak
flatpak kill org.gnome.Evolution
```

## New versions

The release workflow runs each day.
It builds, checks and publishes a new release of evolution-jmap, release candidates too.
Then it commits the new version to `master`.
It also builds again when Flathub updates Evolution.
If the newest version is a release candidate, it then builds the newest release too.

To start it by hand:

```bash
gh workflow run release.yaml
```

To set a version by hand, run `./update-sources.sh TAG`, commit the changes and push them to `master`.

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
