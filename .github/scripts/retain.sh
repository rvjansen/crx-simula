#!/bin/bash
# Preview by default. Only numeric IDs selected from this repository reach DELETE.
set -euo pipefail
repo=repos/rvjansen/crx-simula
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mode=${2:---preview}
[[ $mode == --preview || $mode == --apply ]] || exit 2
case "${1:-}" in
    builds)
        endpoint=actions/artifacts
        gh api --paginate --slurp "$repo/actions/artifacts?per_page=100" \
            | jq '[.[].artifacts[] | select(.expired == false and
                (.name | test("^crx-simula-(forge-)?(linux-(x64|arm64)|windows-x64|macos-(arm64|x86_64))(-signed)?$")))]' > "$work/files"
        # Only finished runs of this workflow are candidates. A run with a
        # cancelled matrix leg may still have usable packages on other systems.
        gh api --paginate --slurp "$repo/actions/workflows/native.yml/runs?per_page=100" \
            | jq --slurpfile files "$work/files" '
                ($files[0] | map(.workflow_run.id) | unique) as $ids |
                [.[].workflow_runs[] | select(.status=="completed" and .event=="push" and (.head_branch=="main" or (.head_branch|startswith("v"))) and
                  (.id as $id | $ids | index($id) != null))]' > "$work/runs"
        : > "$work/jobs"
        jq -r '.[] | select(.conclusion!="success") | .id' "$work/runs" > "$work/partial"
        while read -r run; do
            gh api "$repo/actions/runs/$run/jobs?per_page=100" --jq '.jobs[] | select(.conclusion=="success") | {run_id,name}' >> "$work/jobs"
        done < "$work/partial"
        jq -r --slurpfile jobs "$work/jobs" --slurpfile runs "$work/runs" '
            def passed:
                .workflow_run.id as $id |
                (.name | sub("^crx-simula-(forge-)?";"")) as $platform |
                (if $platform | endswith("-signed") then
                    "Sign and notarize macOS " + ($platform | sub("^macos-";"") | sub("-signed$";""))
                 else "Build and test " + $platform end) as $job |
                any($runs[0][]; .id==$id and .conclusion=="success") or
                any($jobs[]; .run_id==$id and .name==$job);
            map(select(.workflow_run.id as $id | any($runs[0][]; .id==$id))) |
            group_by(.name)[] | sort_by(.created_at,.id) |
            (map(select(passed)) | last) as $keep |
            select($keep!=null) | .[] |
            [if .id==$keep.id then "keep" else "remove" end,.id,.name,.workflow_run.id] | @tsv
        ' "$work/files" > "$work/plan"
        ;;
    releases)
        endpoint=releases/assets
        # A draft or prerelease must never displace a stable release.
        gh api --paginate --slurp "$repo/releases?per_page=100" | jq -r '
            def plan($platform; $checksum):
                ("^crx-simula-(forge-)?"+$platform+"[.]tar[.]gz$") as $pattern |
                map(select(.assets as $assets | any($assets[];
                    (.name | test($pattern) and startswith("crx-simula-forge-")) and
                    (.name | sub("^crx-simula-forge-";"crx-simula-") as $base | any($assets[]; .name==$base))))) |
                .[0].id as $latest | .[] | . as $release |
                .assets[] | select(.name==$checksum or (.name | test($pattern))) |
                [if $release.id==$latest then "keep" else "remove" end,.id,.name,$release.tag_name] | @tsv;
            [ .[][] | select(.draft==false and .prerelease==false and .published_at!=null) ] |
            sort_by(.published_at,.id) | reverse |
            (plan("macos-(arm64|x86_64|universal)-notarized";"SHA256SUMS"),
             plan("linux-arm64";"SHA256SUMS-linux-arm64"),
             plan("linux-x64";"SHA256SUMS-linux-x64"))
        ' > "$work/plan"
        ;;
    *) echo "Usage: $0 builds|releases [--preview|--apply]" >&2; exit 2 ;;
esac
cat "$work/plan"
if [[ $mode == --apply ]]; then
    while read -r action id rest; do
        if [[ $action == remove && $id =~ ^[0-9]+$ ]]; then
            gh api --method DELETE "$repo/$endpoint/$id" --silent
        fi
    done < "$work/plan"
fi
