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
            [ .[][] | select(.draft==false and .prerelease==false and .published_at!=null) ] |
            sort_by(.published_at,.id) | reverse |
            map(. as $release | [.assets[] | select(.name | test("^crx-simula-(forge-)?macos-(arm64|x86_64|universal)-notarized[.]tar[.]gz$"))] as $kits |
                select(any($kits[]; .name | startswith("crx-simula-macos-") and
                    (sub("^crx-simula-";"crx-simula-forge-") as $addon | any($kits[]; .name==$addon))))) |
            .[0].id as $latest | .[] | . as $release |
            .assets[] | select(.name=="SHA256SUMS" or (.name | test("^crx-simula-(forge-)?macos-(arm64|x86_64|universal)-notarized[.]tar[.]gz$"))) |
            [if $release.id==$latest then "keep" else "remove" end,.id,.name,$release.tag_name] | @tsv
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
