#!/bin/bash
# Attach the Linux kits produced by a version tag, independently of other jobs.
set -euo pipefail
repo=rvjansen/crx-simula
case "$1" in
    publish-linux-arm64|publish-linux-arm64-preview) cpu=arm64 ;;
    publish-linux-x64|publish-linux-x64-preview) cpu=x64 ;;
    *) exit 2 ;;
esac
version=${VERSION:-}
[[ $version =~ ^v?[0-9]+\.[0-9]+\.[0-9]+(-[A-Za-z0-9][A-Za-z0-9.-]*)?$ ]] || {
    echo 'Specify VERSION matching an existing release' >&2
    exit 2
}
tag=v${version#v}
git check-ref-format "refs/tags/$tag"
gh release view "$tag" --repo "$repo" --json assets > /dev/null
commit=$(gh api "repos/$repo/commits/$tag" --jq .sha)
run=$(gh run list --repo "$repo" --workflow native.yml --event push --commit "$commit" \
    --json headBranch,databaseId | jq -r --arg tag "$tag" '[.[] | select(.headBranch==$tag)][0].databaseId // empty')
job="Build and test linux-$cpu"
if [[ -z $run ]] || ! gh api "repos/$repo/actions/runs/$run/jobs?per_page=100" \
    | jq -e --arg job "$job" 'any(.jobs[]; .name==$job and .conclusion=="success")' >/dev/null; then
    echo "Missing successful $job for $tag ($commit)" >&2
    exit 1
fi
echo "Using $tag at $commit, Actions run $run"
base=crx-simula-linux-$cpu
addon=crx-simula-forge-linux-$cpu
mkdir -p build
work=$(mktemp -d "$PWD/build/linux-release.XXXXXXXX")
trap 'rm -rf "$work"' EXIT
gh run download "$run" --repo "$repo" -n "$base" -n "$addon" --dir "$work"
cd "$work"
for kit in "$base" "$addon"; do
    mv "$kit/$kit.tar.gz" .
    gzip -t "$kit.tar.gz"
done
tar -tzf "$base.tar.gz" | grep -Fx './simc'
tar -tzf "$addon.tar.gz" | grep -Fx 'forge/rxforge'
sums=SHA256SUMS-linux-$cpu
shasum -a 256 "$base.tar.gz" "$addon.tar.gz" | tee "$sums"
if [[ $1 != *-preview ]]; then
    gh release upload "$tag" --repo "$repo" "$base.tar.gz" "$addon.tar.gz" "$sums"
fi
