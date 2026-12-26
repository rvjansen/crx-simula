#!/bin/bash
set -euo pipefail
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
export PATH="$work:$PATH"
cat > "$work/gh" <<'MOCK'
#!/bin/bash
set -eu
[[ "$*" != *DELETE* ]] || exit 1
case "$*" in
    *releases*)
        jq -n '
            def kit($n; $type):
               {id:$n,tag_name:("v"+($n|tostring)),draft:($type=="draft"),prerelease:($type=="pre"),published_at:($n|tostring),
                assets:([{id:($n*10),name:"crx-simula-macos-universal-notarized.tar.gz"},
                         {id:($n*10+1),name:"SHA256SUMS"},{id:($n*10+2),name:"manual.pdf"}]
                        + if $type=="incomplete" then [] else [{id:($n*10+3),name:"crx-simula-forge-macos-universal-notarized.tar.gz"}] end)};
            [[kit(5;"draft"),kit(4;"pre")],[kit(3;"incomplete"),kit(2;"stable"),kit(1;"stable"),kit(0;"incomplete")]] |
            .[1][3].assets += [{id:5,name:"crx-simula-linux-arm64.tar.gz"},{id:6,name:"crx-simula-forge-linux-arm64.tar.gz"},{id:7,name:"SHA256SUMS-linux-arm64"}] |
            .[1][2].assets += [{id:15,name:"crx-simula-linux-arm64.tar.gz"},{id:16,name:"crx-simula-forge-linux-arm64.tar.gz"},{id:17,name:"SHA256SUMS-linux-arm64"}] |
            .[1][1].assets += [{id:25,name:"crx-simula-linux-arm64.tar.gz"}]'
        ;;
    *artifacts*)
        jq -n '[{artifacts:[range(1;6) as $n | {id:$n,name:"crx-simula-macos-arm64",expired:false,created_at:($n|tostring),workflow_run:{id:$n}}]}]'
        ;;
    */jobs*) echo '{"run_id":2,"name":"Build and test macos-arm64"}' ;;
    */runs*)
        jq -n '[{workflow_runs:[range(1;6) as $n | {id:$n,head_branch:"main",
            event:(if $n==4 then "pull_request" else "push" end),
            status:(if $n==5 then "in_progress" else "completed" end),
            conclusion:(if $n==1 then "success" else "failure" end)}]}]'
        ;;
    *) exit 1 ;;
esac
MOCK
chmod +x "$work/gh"
bash .github/scripts/retain.sh builds | cut -f1,2 > "$work/builds"
printf 'remove\t1\nkeep\t2\nremove\t3\n' | diff -u - "$work/builds"
bash .github/scripts/retain.sh releases | cut -f1,2 > "$work/releases"
printf 'keep\t20\nkeep\t21\nkeep\t23\nremove\t10\nremove\t11\nremove\t13\nkeep\t15\nkeep\t16\nkeep\t17\nremove\t5\nremove\t6\nremove\t7\n' | diff -u - "$work/releases"
