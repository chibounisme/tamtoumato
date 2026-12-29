# Building and releasing tamtoumato

## Verify a download

Each [release page](https://github.com/chibounisme/tamtoumato/releases) includes a command to check each download against its SHA-256 hash. Run the command in the folder containing the download.

For releases with a build attestation, use the [GitHub CLI](https://cli.github.com/) to check that the downloaded disk image came from this repository’s release workflow.

```sh
gh attestation verify tamtoumato-macOS-arm64.dmg --repo chibounisme/tamtoumato --signer-workflow chibounisme/tamtoumato/.github/workflows/release.yml
```

For the ZIP, substitute `tamtoumato-macOS-arm64.zip`. If the release notes say the build was published manually without an attestation, only the SHA-256 check is available.

## Local builds

Use Xcode 27 on an Apple silicon Mac running macOS 27 or later. The app uses SwiftUI, AppKit and WebKit and has no external Swift packages.

| Command | Result |
| --- | --- |
| `make test` | Runs the Swift tests |
| `make app` | Builds and signs `dist/tamtoumato.app` locally |
| `make install` | Installs the app in `~/Applications` for your user |
| `make check` | Tests the app, builds the DMG and ZIP, and verifies both in `dist/release` |

## GitHub Actions

The [CI workflow](../.github/workflows/ci.yml) runs on pull requests and pushes to `main`. Changes confined to `README.md` and `docs/` get a whitespace check on Linux. Other changes and manual runs get the full macOS build. The [release workflow](../.github/workflows/release.yml) always runs the macOS build on the tagged commit and publishes those exact packages.

## Prepare

1. Set `CFBundleShortVersionString` to the next `MAJOR.MINOR.PATCH` in `Info.plist` and increment `CFBundleVersion`.
2. Add `docs/releases/vMAJOR.MINOR.PATCH.md` with the changes and any installation notes.
3. Run `make check` on an Apple silicon Mac with Xcode 27. Open the DMG and check the drag to Applications. Try a one-minute focus session with another app in front, check the break on each display, and follow the scene hint to dismiss it. Check that Return and Esc also work, and that Reduce Motion shows a still scene.
4. Open a pull request against `main`. Both checks must pass or be skipped by the workflow. Only @chibounisme can merge. Contributors need the maintainer’s approval. The maintainer can bypass the review requirement on their own pull requests.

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

If GitHub fails to assign a hosted Mac and no steps run, use **Re-run all jobs** on the failed run. The runner queue is separate from the build timeout. Ship fixes to a published build under a new version.

## Packaging details

The checked-in `Resources/InstallerLayout` provides Finder icon positions. Normal builds use the template directly. To change the layout, edit `scripts/installer-layout.py` and run `uv run --no-project --with ds-store==1.3.4 scripts/installer-layout.py` from the repository root. Commit both files.

The app uses an ad hoc signature. GitHub attestations identify the build workflow. Apple Developer ID signing and [notarization](https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution) require separate Apple credentials. Keep the first-launch notice in the README and release notes while distributing ad hoc builds.
