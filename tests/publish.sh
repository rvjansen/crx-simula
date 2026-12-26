#!/bin/bash
# Test draft publication without credentials, platform tools or network access.
set -euo pipefail
script="$PWD/.github/scripts/publish.sh"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$work"
mkdir -p bin build/dist
for prefix in crx-simula crx-simula-forge; do
    tar -czf "build/dist/$prefix-macos-universal-notarized.tar.gz" -T /dev/null
done
cat >bin/git <<'MOCK'
#!/bin/bash
case "$1" in
    check-ref-format|status) ;;
    rev-parse) echo aaaa ;;
    remote) echo git@github.com:rvjansen/crx-simula.git ;;
    ls-remote) if [[ -n ${REMOTE:-} ]]; then printf '%s\trefs/tags/v1.2.3\n' "$REMOTE"; fi ;;
    show-ref) exit 1 ;;
    push) echo "$*" >>"$LOG" ;;
    *) exit 1 ;;
esac
MOCK
cat >bin/gh <<'MOCK'
#!/bin/bash
case "$1" in
    auth) ;;
    repo) echo ADMIN ;;
    release)
        [[ $* == *'create v1.2.3 '* && $* == *'--draft --verify-tag'* ]] || exit 1
        shasum -c SHA256SUMS || exit 1
        echo draft >>"$LOG" ;;
    *) exit 1 ;;
esac
MOCK
for tool in codesign lipo; do printf '#!/bin/bash\nexit 0\n' >"bin/$tool"; done
chmod +x bin/*
export PATH="$work/bin:$PATH" VERSION=1.2.3 RELEASE_ARCH=universal LOG="$work/log"
bash "$script" publish-preview
test ! -f "$LOG"
if REMOTE=bbbb bash "$script" publish; then exit 1; fi
if VERSION=bad bash "$script" publish; then exit 1; fi
test ! -f "$LOG"
REMOTE='' bash "$script" publish
REMOTE=aaaa bash "$script" publish
printf 'push origin aaaa:refs/tags/v1.2.3\ndraft\ndraft\n' | cmp - "$LOG"
