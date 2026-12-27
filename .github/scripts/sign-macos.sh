#!/bin/bash
# CI imports an ephemeral identity. Local targets use the login Keychain.
set -euo pipefail
source .github/scripts/providers.sh
[[ $(uname -s) == Darwin ]] || { echo "macOS is required" >&2; exit 1; }
action=${1:-ci}
input=
output=signed
case "$action" in
    ci)
        : "${DEVELOPER_ID_P12:?}" "${DEVELOPER_ID_PASSWORD:?}" "${ASC_KEY_P8:?}" "${ASC_KEY_ID:?}" "${ASC_ISSUER_ID:?}"
        umask 077
        ;;
    sign|notarize|release)
        MAC_ARCH=${2:-$(uname -m)}
        if [[ $action == notarize ]]; then input=-signed; fi
        if [[ $action != sign ]]; then output=notarized; fi
        ;;
    *) echo "Expected sign, notarize or release" >&2; exit 2 ;;
esac
work=$(mktemp -d "${RUNNER_TEMP:-${TMPDIR:-/tmp}}/crx-simula.XXXXXXXX")
keychain="$work/signing.keychain-db"
original=()
cleanup() {
    if [[ $action == ci && -f $keychain ]]; then
        security delete-keychain "$keychain" >/dev/null 2>&1 || true
        if (( ${#original[@]} )); then
            security list-keychains -d user -s "${original[@]}" || echo "Could not restore search list" >&2
        fi
    fi
    rm -rf "$work"
}
trap cleanup EXIT

if [[ $action == ci ]]; then
    security list-keychains -d user > "$work/search-list"
    while IFS= read -r path; do
        original+=("$path")
    done < <(sed -E 's/^[[:space:]]*"//; s/"[[:space:]]*$//' "$work/search-list")
    printf '%s' "$DEVELOPER_ID_P12" | base64 -D > "$work/identity.p12"
    printf '%s' "$ASC_KEY_P8" | base64 -D > "$work/AuthKey.p8"
    unset DEVELOPER_ID_P12 ASC_KEY_P8
    password=$(openssl rand -hex 32)
    security create-keychain -p "$password" "$keychain"
    security set-keychain-settings -lut 21600 "$keychain"
    security unlock-keychain -p "$password" "$keychain"
    security list-keychains -d user -s "$keychain" ${original[@]+"${original[@]}"}
    echo "Importing signing identity"
    security import "$work/identity.p12" -k "$keychain" -P "$DEVELOPER_ID_PASSWORD" -T /usr/bin/codesign
    unset DEVELOPER_ID_PASSWORD
    echo "Configuring private key access"
    security set-key-partition-list -S apple-tool:,apple:,codesign: -t private -k "$password" "$keychain" >/dev/null
    echo "Finding Developer ID Application identity"
    identity=$(security find-identity -v -p codesigning "$keychain" | awk '/"Developer ID Application:/{print $2}')
    notary_args=(--key "$work/AuthKey.p8" --key-id "$ASC_KEY_ID" --issuer "$ASC_ISSUER_ID")
else
    notary_args=(--keychain-profile "${NOTARY_PROFILE:-crx-notary}")
    if [[ $action != notarize ]]; then
        identity=${SIGN_IDENTITY:-}
        if [[ $identity == - && $action == sign ]]; then
            output=adhoc
        else
            # Resolve only valid Developer ID Application certificates.
            identity=$(security find-identity -v -p codesigning |
                awk -v id="$identity" '/"Developer ID Application:/ {
                    name=$0; sub(/^[^"]*"/,"",name); sub(/".*$/,"",name)
                    if (id=="" || name==id || toupper(id)==$2) print $2
                }')
        fi
    fi
fi
if [[ $action != notarize && $output != adhoc && ! $identity =~ ^[[:xdigit:]]{40}$ ]]; then
    echo "Expected one valid Developer ID Application identity. Check security find-identity -v -p codesigning and set SIGN_IDENTITY to its fingerprint." >&2
    exit 1
fi

if [[ $action == sign || $action == release ]]; then
    if [[ -n ${2:-} ]]; then
        bash .github/scripts/macos-sdk.sh "$MAC_ARCH" "$work"
    else
        bash .github/scripts/native.sh "$SDK_BIN/.." "macos-$MAC_ARCH"
    fi
fi

case "$MAC_ARCH" in
    arm64|x86_64) slices=("$MAC_ARCH") ;;
    universal) slices=(arm64 x86_64) ;;
    *) echo "Unexpected macOS architecture" >&2; exit 1 ;;
esac
base="crx-simula-macos-$MAC_ARCH"
addon="crx-simula-forge-macos-$MAC_ARCH"
stage="$work/stage"
mkdir "$stage"
# Extract only the expected files as regular files. Never restore links,
# ownership or other archive metadata on the signing runner.
unpack() {
    local package=$1 file
    shift
    for file in "$@"; do
        tar -xOzf "build/dist/$package$input.tar.gz" "$file" > "$stage/$file"
        test -s "$stage/$file"
    done
}
mkdir -p "$stage/bin" "$stage/providers" "$stage/forge/providers"
unpack "$base" ./LICENSE ./CREXX-LICENSE ./classlib.rxbin ./classlib_native.rxbin ./library.rxbin \
    ./simc ./rxlean ./rxvm ./bin/rxas-boot ./bin/rxdas
for plugin in "${plugins[@]}"; do unpack "$base" "./$plugin"; done
unpack "$addon" "${archives[@]}" forge/{CREXX-LICENSE,LLVM.txt,librxlean_forge.a,rxforge,librxvm_jit_orc.so}
# Recreate shared data from trusted sources instead of extracting archive trees.
bash .github/scripts/stage-examples.sh "$stage" "$stage/forge"
cp "$stage/"{classlib,classlib_native,library}.rxbin "$stage/forge/"
tools=(simc rxlean rxvm "${plugins[@]}" bin/rxas-boot bin/rxdas forge/rxforge forge/librxvm_jit_orc.so)
find "$stage" -type d -exec chmod 755 {} +
find "$stage" -type f -exec chmod 644 {} +
for tool in "${tools[@]}"; do
    for cpu in "${slices[@]}"; do lipo "$stage/$tool" -verify_arch "$cpu"; done
    chmod 755 "$stage/$tool"
done

for archive in forge/librxlean_forge.a "${archives[@]}"; do
    for cpu in "${slices[@]}"; do lipo "$stage/$archive" -verify_arch "$cpu"; done
done
binaries=()
for tool in "${tools[@]}"; do binaries+=("$stage/$tool"); done
for binary in "${binaries[@]}"; do
    if [[ $output == adhoc ]]; then
        codesign --force --sign - "$binary"
    elif [[ $action != notarize ]]; then
        echo "Signing ${binary##*/}"
        codesign --force --sign "$identity" --timestamp --options runtime "$binary"
    fi
    codesign --verify --strict --verbose=2 "$binary"
    if [[ $output != adhoc ]]; then
        codesign --verify -R='anchor apple generic and certificate leaf[field.1.2.840.113635.100.6.1.13] exists' "$binary"
    fi
done

if [[ ( $action == sign || $action == release ) && -n ${2:-} ]]; then
    bash .github/scripts/check-macos-kit.sh "$stage" "$work" "${slices[@]}"
fi

if [[ $action != sign ]]; then
    ditto -c -k --keepParent "$stage" "$work/submission.zip"
    xcrun notarytool submit "$work/submission.zip" --wait --output-format json \
        "${notary_args[@]}" | tee "$work/result.json"
    if [[ "$(plutil -extract status raw "$work/result.json")" != Accepted ]]; then
        echo "Apple did not accept the notarization submission" >&2
        exit 1
    fi
fi
# Standalone Mach-O files have no app bundle to staple. Keep the two
# original install layouts and verify the actual contents after packing.
export COPYFILE_DISABLE=1
tar -czf "$work/$base.tar.gz" -C "$stage" --exclude='./forge' .
tar -czf "$work/$addon.tar.gz" -C "$stage" forge
mkdir "$work/verify"
for package in "$base" "$addon"; do
    tar -xzf "$work/$package.tar.gz" -C "$work/verify"
done
diff -qr "$stage" "$work/verify"
for tool in "${tools[@]}"; do
    test -x "$work/verify/$tool"
    codesign --verify --strict --verbose=2 "$work/verify/$tool"
done
for package in "$base" "$addon"; do
    mv "$work/$package.tar.gz" "build/dist/$package-$output.tar.gz"
    echo "Created build/dist/$package-$output.tar.gz"
done
