#!/usr/bin/env bash
# Run in a private build tree with common/, node/ and sim/ copied in.
# The public shell exposes neither CommitMark nor SnapshotReplacement.
# Give each reply FIFO one additional slot for its observation. This
# preserves the two slots for real replies and their relative order.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
if [[ $(pwd -P) == "$(cd "$here/.." && pwd -P)" ]]; then
    echo 'Run observe.sh in a private build copy.' >&2
    exit 1
fi
for file in common/raft_common.npk node/raft_node.npk sim/raft_sim.npk; do
    test "$(grep -c 'Channel<SubmitResp, 3i32, 2i64>' "$file")" -gt 0
    sed 's/Channel<SubmitResp, 3i32, 2i64>/Channel<SubmitResp, 3i32, 3i64>/g' "$file" > "$file.next"
done
sed '/^pub enum:SubmitResp = {/a\    Observed(int64, int64, bool);
' common/raft_common.npk.next > common/raft_common.npk
sed "/^    bool:sm_open = true;/r $here/fixture/observe.inc" node/raft_node.npk.next > node/raft_node.npk
sed '/\/\/ SIM_OBSERVATION/c\            (SubmitResp.Observed(index, term, replacement)) {\
                drop note_evidence(d, i, Evidence{ idx: index, term: term, replacement: replacement });\
            },
' sim/raft_sim.npk.next > sim/raft_sim.npk
test "$(grep -c 'Observed(int64' common/raft_common.npk)" = 1
test "$(grep -c 'SubmitResp.Observed(' node/raft_node.npk)" = 2
test "$(grep -c 'SubmitResp.Observed(' sim/raft_sim.npk)" = 1
rm common/raft_common.npk.next node/raft_node.npk.next sim/raft_sim.npk.next
