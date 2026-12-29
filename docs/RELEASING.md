# Building and releasing tamtoumato

## Verify a download

Use the [GitHub CLI](https://cli.github.com/) to check that the downloaded disk image came from this repository’s release workflow. Run this command in the folder containing the download.

```sh
gh attestation verify tamtoumato-macOS-arm64.dmg --repo chibounisme/tamtoumato --signer-workflow chibounisme/tamtoumato/.github/workflows/release.yml
```

For the ZIP, substitute `tamtoumato-macOS-arm64.zip`. You can also compare the output of `shasum -a 256 tamtoumato-macOS-arm64.dmg` with the matching entry in `SHA256SUMS` from the [same release](https://github.com/chibounisme/tamtoumato/releases).

## Local builds

Use Xcode 27 on an Apple silicon Mac running macOS 27 or later. The app uses SwiftUI and AppKit and has no external Swift packages.

| Command | Result |
| --- | --- |
| `make test` | Runs the Swift tests |
| `make app` | Builds and signs `dist/tamtoumato.app` locally |
| `make install` | Installs the app in `~/Applications` for your user |
| `make check` | Tests the app, builds the DMG and ZIP, and verifies both in `dist/release` |

## GitHub Actions

The [CI workflow](../.github/workflows/ci.yml) runs on pull requests and pushes to `main`. The [release workflow](../.github/workflows/release.yml) calls the same build on the tagged commit and publishes those exact packages.

## Prepare

1. Set `CFBundleShortVersionString` to the next `MAJOR.MINOR.PATCH` in `Info.plist` and increment `CFBundleVersion`.
2. Add `docs/releases/vMAJOR.MINOR.PATCH.md` with the changes and any installation notes.
3. Run `make check` on an Apple silicon Mac with Xcode 27. Open the DMG and check the drag to Applications. Try a one-minute focus session with another app in front, check the break on each display, and hold Esc to dismiss it.
4. Merge into `main` and wait for CI to pass.

## Publish

From the tested commit on `main`, push an annotated tag.

```sh
tag="v$(plutil -extract CFBundleShortVersionString raw -o - Info.plist)"
git tag -a "$tag" -m "tamtoumato $tag"
git push origin "refs/tags/$tag"
```

The tag must match the app version, reference a commit on `main`, and have release notes. The macOS job tests the app, packages it, mounts the DMG, checks the Finder layout and Applications link, and verifies both app signatures and executables. The publish job checks the transferred files, attests them, and creates the GitHub release. Only the publish job can write releases.

Download the published assets into an empty directory and verify them from the tagged checkout.

```sh
downloads=$(mktemp -d)
gh release download "$tag" --dir "$downloads"
bash scripts/verify.sh "$downloads"
for file in "$downloads"/*.dmg "$downloads"/*.zip; do
  gh attestation verify "$file" --repo chibounisme/tamtoumato
done
```

If a transient failure occurs before publication, rerun the failed jobs. Ship fixes to a published build under a new version.

## Packaging details

The checked-in `Resources/InstallerLayout` provides Finder icon positions. Normal builds use the template directly. To change the layout, edit `scripts/installer-layout.py` and run `uv run --no-project --with ds-store==1.3.4 scripts/installer-layout.py` from the repository root. Commit both files.

The app uses an ad hoc signature. GitHub attestations identify the build workflow. Apple Developer ID signing and [notarization](https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution) require separate Apple credentials. Keep the first-launch notice in the README and release notes while distributing ad hoc builds.
