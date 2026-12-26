#!/bin/bash
# Exercise tag and job selection with a fake GitHub CLI and local tar archives.
set -euo pipefail
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
export PATH="$work:$PATH" VERSION=1.2.3 LOG="$work/upload"
cat > "$work/gh" <<'MOCK'
#!/bin/bash
set -eu
case "$1 $2" in
    "release view") test "$3" = v1.2.3 ;;
    "api repos/rvjansen/crx-simula/commits/v1.2.3") echo abc ;;
    "run list")
        [[ $* == *'--commit abc '* ]]
        echo '[{"headBranch":"main","databaseId":2},{"headBranch":"v1.2.3","databaseId":1}]'
        ;;
    "api repos/rvjansen/crx-simula/actions/runs/1/jobs?per_page=100")
        printf '{"jobs":[{"name":"Build and test linux-arm64","conclusion":"%s"}]}' "$JOB"
        ;;
    "run download")
        test "$3" = 1
        cd "${!#}"
        mkdir crx-simula-linux-arm64 crx-simula-forge-linux-arm64 forge
        touch simc forge/rxforge
        tar -czf crx-simula-linux-arm64/crx-simula-linux-arm64.tar.gz ./simc
        tar -czf crx-simula-forge-linux-arm64/crx-simula-forge-linux-arm64.tar.gz forge
        ;;
    "release upload")
        [[ $* == 'release upload v1.2.3 --repo rvjansen/crx-simula crx-simula-linux-arm64.tar.gz crx-simula-forge-linux-arm64.tar.gz SHA256SUMS-linux-arm64' ]]
        shasum -c SHA256SUMS-linux-arm64 > "$LOG"
        ;;
    *) exit 1 ;;
esac
MOCK
chmod +x "$work/gh"
if JOB=failure bash .github/scripts/publish-linux.sh publish-linux-arm64; then exit 1; fi
JOB=success bash .github/scripts/publish-linux.sh publish-linux-arm64-preview
test ! -f "$LOG"
JOB=success bash .github/scripts/publish-linux.sh publish-linux-arm64
test "$(grep -c ': OK$' "$LOG")" = 2
