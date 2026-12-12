#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
raft=$(cd "$here/../../.." && pwd)
pin="$raft/../pin"
work=$(mktemp -d "$here/.build-XXXXXXXX")
trap 'rm -rf "$work"' EXIT
export TMPDIR="$work"
cd "$work"
ln -s "$pin/lib" lib
mkdir -p src/net
ln -s "$raft/src/common" src/common
production="$raft/src/net/raft_net.npk"
cp "$production" src/net/
cp "$here/net_seam.npk" .
echo "Compiler commit $(cat "$pin/COMMIT")"
sha256sum "$pin/npkc" "$pin/npkrt.o"
"$pin/npkc" net_seam.npk -o net_seam.ll

failed=0
run_case() {
    local key=$1 label=$2 expected=${3:-0} status=0
    timeout 15s ./net_seam "$key" > "$level-$key" || status=$?
    if [[ $status == "$expected" ]]; then
        echo "-O$level $label PASS (exit $status)"
    else
        echo "-O$level $label FAIL (exit $status, expected $expected)" >&2
        failed=1
    fi
}

build_level() {
    local level=$1 ir=net_seam.ll
    if [[ $level == 2 ]]; then
        opt-20 -O2 "$ir" -o net_seam.bc
        ir=net_seam.bc
    fi
    llc-20 "-O$level" -filetype=obj -relocation-model=static "$ir" -o net_seam.o
    ld.lld-20 -static -o net_seam net_seam.o "$pin/npkrt.o"
}

for level in 0 2; do
    build_level "$level"
    run_case w window
    run_case C window-control 90
    run_case a mixed-draws
    run_case b mixed-draws-regrouped
    run_case c mixed-draws-second-seed
    run_case q quota-three-free
    run_case z quota-zero-free
    run_case p one-way-partition
    run_case d drop-peer
    run_case s encoded-sizes
    run_case e oldest-first-per-direction
    run_case n snapshot-plus-batch
    run_case L delayed-limit-pair
    run_case l small-bound-control
    run_case M mutant-old-bound 101
    run_case r refused-head
    run_case f fill-from-empty
    run_case h shuffle
    run_case g shuffle-regrouped
    run_case j shuffle-second-seed
    run_case x shuffle-after-loss
    if ! cmp -s "$level-h" "$level-g" || cmp -s "$level-h" "$level-j" ||
       cmp -s "$level-h" "$level-x"; then
        echo "-O$level shuffle replay or stream sensitivity FAIL" >&2
        failed=1
    else
        echo "-O$level shuffle replay and stream sensitivity PASS"
    fi
done
for key in h g j x; do
    if ! cmp "0-$key" "2-$key"; then
        echo "Shuffle trace $key differs between levels" >&2
        failed=1
    fi
done

# §6 exposes neither the loss counter nor a refused attempt. In a local
# copy only, sample (cumulative losses, attempts this window) immediately
# before broadcast. No waits, extra draws or changes to delivered messages.
sed -e '/^async func:window =/,/^};/ {
    /List<Due>:due = raw due_packets(net);/a\
    int64:attempts = 0i64;
    /await mailbox.send(NodeMsg.Peer/i\
            attempts = attempts + 1i64;
    /^    for (int64:i in 0i64\.\.\.nodes) {$/i\
    if (net.losses < 0i64 || net.losses > 255i64 || attempts < 0i64 || attempts > 255i64) { fail OverLimit; }\
    buffer:sample = buffer_new(2i64);\
    sample[0i64] = net.losses =>! uint8;\
    sample[1i64] = attempts =>! uint8;\
    int64:written = write(1i32 =>! fd, sample.ptr, sample.len) ?| 0i64;\
    if (written != sample.len) { fail StoreFailed; }
}' "$production" > measured.npk

check_counts() {
    local key=$1 label=$2 status=$3 expected=$4 actual
    run_case "$key" "$label" "$status"
    actual=$(od -An -v -tu1 "$level-$key" | xargs)
    if [[ $actual != "$expected" ]]; then
        echo "-O$level $label losses/attempts FAIL ($actual, expected $expected)" >&2
        failed=1
    else
        echo "-O$level $label losses/attempts PASS ($actual)"
    fi
}

cp measured.npk src/net/raft_net.npk
"$pin/npkc" net_seam.npk -o net_seam.ll
for level in 0 2; do
    build_level "$level"
    check_counts L delayed-limit-pair 0 '0 0 0 6'
    check_counts l small-bound-control 0 '1 0 1 5'
    check_counts M mutant-old-bound 101 '1 0 1 5'
    # Includes one independent signal to mailbox 1 in the first window.
    check_counts r refused-head 0 '0 5 0 3'
    check_counts f fill-from-empty 0 '0 65 0 3'
done

# Change only the DeadlineExceeded path. Each mutant must trip its
# specific delivery assertion and still report zero losses in both windows.
check_mutant() {
    local name=$1 status=$2 counts=$3 edit=$4 level
    sed "$edit" measured.npk > src/net/raft_net.npk
    if cmp -s measured.npk src/net/raft_net.npk; then
        echo "Mutation did not apply for $name" >&2
        exit 2
    fi
    "$pin/npkc" net_seam.npk -o net_seam.ll
    for level in 0 2; do
        build_level "$level"
        check_counts r "$name" "$status" "$counts"
    done
}

check_mutant mutant-discard-refused 95 '0 5 0 2' \
    '/net\.peers\[to\]\.remaining = 0i64;/a\
                    drop remove_queued(@net.links[item.link], item.slot);'
check_mutant mutant-requeue-tail 100 '0 5 0 3' \
    '/net\.peers\[to\]\.remaining = 0i64;/a\
                    Envelope:retry = relay net.links[item.link].slots[item.slot].env.clone();\
                    int64:bytes = net.links[item.link].slots[item.slot].bytes;\
                    drop remove_queued(@net.links[item.link], item.slot);\
                    int64:slot = raw occupy(@net.links[item.link], move(retry), bytes);\
                    discard(raw enqueue(@net.links[item.link], slot, item.time, net.faults.link_queue_max));'
exit "$failed"
