
// Appended to the temporary common module only. Emit self-delimiting
// records so comparison covers packet contents as well as timing.
pub func:trace_number = NIL(int64:x) {
    buffer:b = buffer_new(8i64);
    drop put_i64(@b, 0i64, x);
    int64:n = write(1i32 =>! fd, b.ptr, b.len) ?! Unreachable;
    if (n != b.len) { #unreachable(); }
    pass NIL;
};

pub func:trace_bytes = NIL(buffer:b) {
    relay trace_number(b.len);
    if (b.len > 0i64) {
        int64:n = write(1i32 =>! fd, b.ptr, b.len) ?! Unreachable;
        if (n != b.len) { #unreachable(); }
    }
    pass NIL;
};

pub func:trace_packet = NIL(int64:now, Envelope:e) {
    relay trace_number(now);
    relay trace_number(e.from => int64);
    relay trace_number(e.to => int64);
    pick (e.msg) {
        (PeerMsg.RequestVote(v)) {
            relay trace_number(1i64);
            relay trace_number(v.term);
            relay trace_number(v.candidate => int64);
            relay trace_number(v.last_idx);
            relay trace_number(v.last_term);
        },
        (PeerMsg.RequestVoteResp(v)) {
            relay trace_number(2i64);
            relay trace_number(v.term);
            relay trace_number(is (v.granted) : 1i64 : 0i64);
        },
        (PeerMsg.AppendEntries(v)) {
            relay trace_number(3i64);
            relay trace_number(v.term);
            relay trace_number(v.leader => int64);
            relay trace_number(v.prev_idx);
            relay trace_number(v.prev_term);
            relay trace_number(v.leader_commit);
            relay trace_bytes(v.entries);
        },
        (PeerMsg.AppendEntriesResp(v)) {
            relay trace_number(4i64);
            relay trace_number(v.term);
            relay trace_number(is (v.success) : 1i64 : 0i64);
            relay trace_number(v.current_idx);
            relay trace_number(v.first_idx);
        },
        (PeerMsg.InstallSnapshot(v)) {
            relay trace_number(5i64);
            relay trace_number(v.term);
            relay trace_number(v.leader => int64);
            relay trace_number(v.last_idx);
            relay trace_number(v.last_term);
            relay trace_bytes(v.members);
            relay trace_bytes(v.data);
        },
        (PeerMsg.InstallSnapshotResp(v)) {
            relay trace_number(6i64);
            relay trace_number(v.term);
            relay trace_number(is (v.success) : 1i64 : 0i64);
            relay trace_number(v.last_idx);
        }
    }
    pass NIL;
};
