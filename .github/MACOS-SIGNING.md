# Signing macOS releases

## Local releases on a Mac

Run these targets at the repository root with the usual macOS build prerequisites.
They build the compiler and Forge add-on as two tar archives for the current
architecture under `build/dist/`. They use your local Keychain and leave GitHub
credentials, tags and releases untouched.

1. Run `security find-identity -v -p codesigning`. With one valid Developer ID
   Application identity, selection is automatic. With several, set
   `SIGN_IDENTITY` to the desired certificate's 40-character fingerprint.
   The corresponding private key must be available on this Mac.
2. Once per Mac, run `xcrun notarytool store-credentials crx-notary` interactively
   and follow the prompts. You can use an Apple Account, team ID and app-specific
   password. Both projects can use this profile. For an existing profile with
   another name, set `NOTARY_PROFILE` to its name.
3. Run `make release`. Distribute the resulting `-notarized` package files only
   after the command succeeds. Install both archives into the same folder for native compilation. Standalone tools have no app bundle to staple. The command signs the distribution tools only. Programs you compile later have their own signing lifecycle.

For separate steps, use `make sign` to rebuild and write `-signed` packages with
hardened runtime and a secure timestamp. Then run `make notarize` to verify and
submit those packages without rebuilding. Only the notarization and release
targets upload software to Apple. Timestamping also requires network access.

```sh
make sign
make notarize NOTARY_PROFILE=crx-notary
```

For offline testing, `make sign SIGN_IDENTITY=-` creates separate `-adhoc`
packages. These are for local testing only. No target falls back to ad hoc
signing when a Developer ID is missing.

## Intel and universal packages

On Apple silicon with Rosetta installed, use these targets from the repository root.

| Package | Build and sign | Submit existing signed archives | Build, sign and notarize |
| --- | --- | --- | --- |
| Local architecture | `make sign` | `make notarize` | `make release` |
| Intel | `make sign-intel` | `make notarize-intel` | `make release-intel` |
| Apple silicon and Intel | `make sign-universal` | `make notarize-universal` | `make release-universal` |

The Intel and universal targets build the cREXX revision pinned in
`.github/scripts/build-sdk.sh` and cache the SDKs under `build/release-sdk`.
Each architecture needs its own Homebrew, CMake and Ninja. The upstream
script selects LLVM 18 on Intel and unversioned LLVM on Apple silicon.
The SDK tools run under
their own architecture. The build runs Apple's C compiler on the host CPU
and selects the output architecture with `-arch`. This lets Rosetta builds
use ARM-only Command Line Tools without changing `xcode-select`.

For the universal kit, the build compares both sets of bytecode and licenses
and combines the native programs, LLVM plug-in and static runtime library
with `lipo` before signing. It tests both architectures by running a Simula
example as bytecode and as a native executable. Rosetta tests the Intel
slice on Apple silicon. The existing Intel CI runner tests on Intel hardware.
A universal compiler produces a native executable for the selected architecture.
It does not automatically produce universal user programs.

To test without Developer ID credentials, run `make sign-universal SIGN_IDENTITY=-`.
The SDKs must already be cached for a completely offline build.

## Prepare a draft GitHub release

Install GitHub CLI with `brew install gh` and authenticate with `gh auth login`.
The Git remote named `origin` must point to `rvjansen/crx-simula`. Choose a
version and build the intended commit in a clean working tree. The following
example uses version 0.1.0.

```sh
make release-universal VERSION=0.1.0
make publish-preview VERSION=0.1.0
make publish VERSION=0.1.0
```

The default is the universal compiler and Forge pair. To select a different
pair, append `RELEASE_ARCH=arm64` or `RELEASE_ARCH=x86_64` to both publishing
commands. Publishing uses existing `-notarized.tar.gz` files in `build/dist`.
Rebuild after source changes. The preview shows the commit, tag and checksums
and verifies the architectures and Developer ID signatures locally.

**Publishing pushes a public version tag immediately.** It checks Apple's
notarization tickets and GitHub access first. An existing tag must match HEAD.
If pushing the tag triggers the optional GitHub signing workflow, that workflow
runs independently of the local uploads. The GitHub release itself stays in
draft. Review the generated notes, two packages and `SHA256SUMS` before
publishing it on GitHub. If an upload fails after draft creation, inspect the
existing draft and its assets before retrying. Never move a published tag.

## GitHub Actions

The [Native compiler workflow](workflows/native.yml) keeps ordinary build artifacts
available on every run. When enabled, a push of a tag matching `v*` adds two
signing jobs after the build matrix passes. Each uses a fresh runner and the
tested archives for one architecture. Only the signing step receives credentials.

The [signing script](scripts/sign-macos.sh) signs simc, rxlean, rxas-boot,
rxdas, rxforge and the LLVM plug-in with one Developer ID Application identity,
hardened runtime and secure timestamps. It submits both parts together to Apple,
requires an Accepted response and verifies the repacked binaries. The command-line
tools have no app bundle to staple. Allow network access for the first launch.

Separate jobs run the signed compiler on Apple silicon and Intel without signing
credentials. They check bytecode execution and native linking, including loading
the LLVM plug-in. Use artifacts only from a successful run. The workflow does
not create a GitHub Release or sign executables subsequently built by users.

| Architecture | Base artifact | Optional add-on |
| --- | --- | --- |
| Apple silicon | `crx-simula-macos-arm64-signed` | `crx-simula-forge-macos-arm64-signed` |
| Intel | `crx-simula-macos-x86_64-signed` | `crx-simula-forge-macos-x86_64-signed` |

## One-time setup

1. Create a GitHub environment named `macos-signing`. Restrict it to
   protected release tags matching `v*`. Restrict tag creation to trusted
   maintainers and require review of the workflow and signing script before
   approving a deployment. Anyone who can modify code running with those
   secrets could use the signing identity.
2. On the Mac that owns the Developer ID Application identity, use Keychain
   Access to export that certificate and its private key as a password-protected
   PKCS#12 file. Use a dedicated release identity if preferred. An Apple
   Development certificate for iPad deployment cannot substitute for it.
3. Create an App Store Connect team API key with access to notarization.
   Add these five **environment secrets** to GitHub. For each file, use
   `base64 -i FILE | pbcopy` on macOS, paste the result into the secret field
   and clear the clipboard afterwards. Keep private keys out of Git and logs.

| Secret | Value |
|---|---|
| `DEVELOPER_ID_P12` | Base64 of the password-protected .p12 file |
| `DEVELOPER_ID_PASSWORD` | Password for the .p12 file |
| `ASC_KEY_P8` | Base64 of the API key .p8 file |
| `ASC_KEY_ID` | API key ID |
| `ASC_ISSUER_ID` | Team API issuer UUID |

4. Set the **repository variable** `MACOS_SIGN_RELEASES` to `true`.
   Push a reviewed version tag and approve the environment deployment.
   Only tag pushes run this job. Pull requests, branch pushes and manual
   test builds continue to work without signing credentials.

If signing or notarization fails, the signed artifact is withheld. Inspect
the Actions log for the submission ID and use `xcrun notarytool log` with
your own credentials for details. The ordinary build remains available.

See [GitHub's certificate guidance](https://docs.github.com/en/actions/how-tos/deploy/deploy-to-third-party-platforms/sign-xcode-applications)
and [Apple's notarization guide](https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution).

For Linux artifacts, follow the [tagged release steps](../README.md#linux-release-packages)
after the relevant Linux job succeeds.

## Package retention

After the Native compiler workflow finishes, GitHub Actions retains the
newest successful upload of each compiler and Forge artifact by name from
main and version tag pushes. Each platform and signing variant has its own
slot. A failed or cancelled platform build cannot replace its last working
package. In-progress runs, pull requests and manual runs are excluded.
GitHub's normal expiration policy still applies to retained Actions artifacts.

When a stable release is published, the newest published release with a
complete notarized macOS compiler and Forge pair keeps its downloads.
Older complete stable releases lose their notarized macOS archives and
SHA256SUMS. Linux x64 and ARM64 each keep the latest complete stable pair
and its platform-specific checksum file independently. Attach the Linux
assets to the draft before publication so the release workflow sees them.
Tags, source archives, notes, unrelated attachments, drafts,
prereleases and incomplete releases are preserved. Creating a draft alone
does not trigger this cleanup. GitHub may prevent deletion of immutable assets.

Preview the decisions locally with authenticated GitHub CLI access.

```sh
bash .github/scripts/retain.sh builds
bash .github/scripts/retain.sh releases
```

The workflows use `--apply` to remove the listed superseded assets permanently.
Run `bash tests/retention.sh` to exercise the selection rules with fixture data.
