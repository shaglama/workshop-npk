#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
src=$(cd "$here/.." && pwd)
pin="$src/../../pin"
work=$(mktemp -d "$here/.build-XXXXXXXX")
trap 'rm -rf "$work"' EXIT
export TMPDIR="$work"
cd "$work"
ln -s "$pin/lib" lib
mkdir common store log core node net sim
for part in common store log core node net sim; do
    cp "$src/$part/raft_$part.npk" "$part/"
done
cp "$here/sim_harness.npk" sim/
echo "Compiler $(cat "$pin/COMMIT")"
sha256sum "$pin/npkc" "$pin/npkrt.o"
build() {
    "$pin/npkc" sim/sim_harness.npk -o test.ll
    for level in 0 2; do
        ir=test.ll
        if [[ $level == 2 ]]; then
            opt-20 -O2 test.ll -o test.bc
            ir=test.bc
        fi
        llc-20 "-O$level" -filetype=obj -relocation-model=static "$ir" -o test.o
        ld.lld-20 -static -o "sim$level" test.o "$pin/npkrt.o"
    done
}
failed=0
check() {
    local key=$1 label=$2 expected=${3:-0} level status
    for level in 0 2; do
        status=0
        timeout 15 "./sim$level" "$key" || status=$?
        if [[ $status == "$expected" ]]; then
            echo "-O$level $label PASS (exit $status)"
        else
            echo "-O$level $label FAIL (exit $status, expected $expected)" >&2
            failed=1
        fi
    done
}
echo "Public endpoints without commit observations"
build
check C commit-then-crash
check B missing-commit-observation 7
check S missing-snapshot-proof 7
echo "Ordered commit and R5 observations"
bash "$here/observe.sh"
cp node/raft_node.npk observed-node
cp sim/raft_sim.npk observed-sim
sed "/relay await finish_replies(@d);/r $here/fixture/decision.inc" observed-sim > sim/raft_sim.npk
grep -q 'Ticket:ticket = d.tickets' sim/raft_sim.npk
build
check C commit-then-crash
check B overwritten-by-committed-batch
check S overwritten-by-snapshot-discard
cp observed-sim sim/raft_sim.npk
build
check f default-link-queue
check a default
check b solo
check c faulty
check d id 3
check r restart-replay
check s restart-snapshot
check p partition-heal
check m membership
check z empty-budget
check q burst
check l stall 6
check v node-limit 105
check w unordered-script 104
check T decreasing-term 8
check R restored-decreasing-term 8
echo "Duet D14"
# Suppress just the host's Remove follow-up. The extra applies on the
# unretired follower must fail m's exact count, even without tracing.
sed 's/pass EntryKind.Remove;/pass EntryKind.NoOp;/' observed-sim > sim/raft_sim.npk
! cmp -s observed-sim sim/raft_sim.npk || exit 1
build
check m missing-remove 86
cp observed-sim sim/raft_sim.npk
echo "Duet G1"
# Deny a commit in the default run and one that never reaches Apply.
sed 's/SubmitResp\.Committed(/SubmitResp.Overwritten(/g' observed-node > node/raft_node.npk
! cmp -s observed-node node/raft_node.npk || exit 1
build
check a committed-as-overwritten 7
check C committed-as-overwritten-before-crash 7
echo "Checker challenges"
cp "$here/fixture/raft_node.npk" node/
build
check 1 skipped-index 1
check 2 divergent-command 2
check 4 separate-leader-lives 4
check 5 lost-on-restart 5
check 6 late-script-reply 102
check L late-default-reply 102
check 7 unknown
check 8 phantom-commit 5
check 9 trap 211
check 0 down-without-ack
check g overwritten-before-later-apply 7
check t overwritten-different-term
check i overwritten-different-id
check x overwritten-different-index
check u unknown-before-later-apply
check n unsupported-overwritten 7
check o observation-after-reply 7
check h observation-wrong-index 7
check y snapshot-wrong-ticket-term 7
check j overwritten-wrong-index 7
check e second-final-after-retirement 7
echo "Same-seed playback"
cp observed-node node/raft_node.npk
cat "$here/fixture/trace.inc" >> common/raft_common.npk
sed '/drop remove_queued(@net.links\[item.link\], item.slot);/i\                relay trace_packet(net.now, net.links[item.link].slots[item.slot].env);
' "$src/net/raft_net.npk" > net/raft_net.npk
sed "/if (!raw durable/r $here/fixture/image.inc" observed-sim > sim/raft_sim.npk
grep -q trace_packet net/raft_net.npk
grep -q trace_number sim/raft_sim.npk
build
for key in c p m; do
    # Use the recorded trace as an independent check on repeatability.
    expected=$(awk -F'`' -v key="$key" '/^\| `/ && $2 == key {print $4}' "$here/NOTES.md")
    [[ $expected =~ ^[0-9a-f]{64}$ ]] || { echo "Invalid NOTES hash for $key" >&2; exit 1; }
    for level in 0 2; do
        for attempt in 1 2; do
            timeout 15 "./sim$level" "$key" > "$key-$level-$attempt"
            test -s "$key-$level-$attempt"
            cmp "$key-0-1" "$key-$level-$attempt"
            printf '%s  %s\n' "$expected" "$key-$level-$attempt" | sha256sum --check
        done
    done
    echo "$key identical deliveries and stores at both levels"
    sha256sum "$key-0-1"
done
# Discard every advisory event in the build copy. A joining
# learner must still be promoted and later retired.
sed '/if (raw advisory(ev.event)) { relay await advise(ep.events, ev, d); }/d' \
    observed-node > node/raft_node.npk
! cmp -s observed-node node/raft_node.npk || exit 1
build
for level in 0 2; do
    timeout 15 "./sim$level" m > "no-advice-$level"
    cmp m-0-1 "no-advice-$level"
    echo "-O$level membership without advisories PASS"
done
exit "$failed"
