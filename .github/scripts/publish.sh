#!/bin/bash
# Publish only the selected notarized pair. Never replace a tag or publish a draft.
set -euo pipefail
source .github/scripts/providers.sh
version=${VERSION:-}
if [[ ! $version =~ ^v?[0-9]+\.[0-9]+\.[0-9]+(-[A-Za-z0-9][A-Za-z0-9.-]*)?$ ]]; then
    echo "Specify a release version, for example VERSION=0.1.0" >&2
    exit 2
fi
tag=v${version#v}
git check-ref-format "refs/tags/$tag"
commit=$(git rev-parse HEAD)
cpu=${RELEASE_ARCH:-universal}
case "$cpu" in
    arm64|x86_64) slices=("$cpu") ;;
    universal) slices=(arm64 x86_64) ;;
    *) echo "RELEASE_ARCH must be arm64, x86_64 or universal" >&2; exit 2 ;;
esac
case "$1" in
    publish-preview) online=() ;;
    publish) online=(--check-notarization) ;;
    *) exit 2 ;;
esac
files=("crx-simula-macos-$cpu-notarized.tar.gz" "crx-simula-forge-macos-$cpu-notarized.tar.gz")
work=$(mktemp -d "$PWD/build/publish.XXXXXXXX")
trap 'rm -rf "$work"' EXIT
mkdir "$work/kit"
for file in "${files[@]}"; do
    cp "build/dist/$file" "$work/"
    tar -xzf "$work/$file" -C "$work/kit"
done
for tool in simc rxlean rxvm "${plugins[@]}" bin/rxas-boot bin/rxdas forge/rxforge forge/librxvm_jit_orc.so; do
    binary="$work/kit/$tool"
    for slice in "${slices[@]}"; do lipo "$binary" -verify_arch "$slice"; done
    codesign --verify --strict ${online[@]+"${online[@]}"} \
        -R='anchor apple generic and certificate leaf[field.1.2.840.113635.100.6.1.13] exists' "$binary"
done
for archive in forge/librxlean_forge.a "${archives[@]}"; do
    for slice in "${slices[@]}"; do lipo "$work/kit/$archive" -verify_arch "$slice"; done
done
echo "Draft crx-Simula $tag for $commit on $(git remote get-url origin | sed 's|.*@||')"
(cd "$work" && shasum -a 256 "${files[@]}" | tee SHA256SUMS)
if [[ $1 == publish-preview ]]; then exit 0; fi

command -v gh >/dev/null || { echo "Install GitHub CLI and run gh auth login" >&2; exit 1; }
if [[ -n $(git status --porcelain) ]]; then
    echo "Commit the release changes and rebuild from the intended commit first." >&2
    exit 1
fi
case "$(git remote get-url --push origin)" in
    git@github.com:rvjansen/crx-simula.git|https://github.com/rvjansen/crx-simula.git|https://github.com/rvjansen/crx-simula) ;;
    *) echo "Expected origin to be rvjansen/crx-simula on GitHub." >&2; exit 1 ;;
esac
repo=github.com/rvjansen/crx-simula
gh auth status --hostname github.com >/dev/null
gh repo view "$repo" --json viewerPermission --jq '.viewerPermission' | grep -Eq '^(WRITE|MAINTAIN|ADMIN)$'
if git show-ref --verify --quiet "refs/tags/$tag"; then
    [[ $(git rev-parse "refs/tags/$tag^{commit}") == "$commit" ]] || { echo "Local tag conflicts with HEAD" >&2; exit 1; }
fi
remote=$(git ls-remote origin "refs/tags/$tag" "refs/tags/$tag^{}")
if [[ -z $remote ]]; then
    git push origin "$commit:refs/tags/$tag"
elif [[ $(echo "$remote" | tail -1 | cut -f1) != "$commit" ]]; then
    echo "Remote tag conflicts with HEAD" >&2
    exit 1
fi
(cd "$work" && gh release create "$tag" --repo "$repo" --draft --verify-tag \
    --title "crx-Simula $tag" --generate-notes "${files[@]}" SHA256SUMS)
