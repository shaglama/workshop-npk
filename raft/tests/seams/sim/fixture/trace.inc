
// Temporary common-module instrumentation. Write signed 64-bit
// big-endian scalars and length-prefixed buffers, with no task waits.
pub func:seam_int = NIL(int64:x) {
    buffer:b = buffer_new(8i64);
    uint64:bits = x =>! uint64;
    for (int64:i in 0i64...8i64) {
        uint64:octet = bits & 255u64;
        b[7i64 - i] = octet =>! uint8;
        bits = bits >> 8u64;
    }
    int64:n = write(1i32 =>! fd, b.ptr, b.len) ?! Unreachable;
    if (n != b.len) { #unreachable(); }
    pass NIL;
};

pub func:seam_bytes = NIL(buffer:b) {
    relay seam_int(b.len);
    if (b.len > 0i64) {
        int64:n = write(1i32 =>! fd, b.ptr, b.len) ?! Unreachable;
        if (n != b.len) { #unreachable(); }
    }
    pass NIL;
};

pub func:seam_pair = NIL(int64:tag, int64:value) {
    relay seam_int(tag);
    relay seam_int(value);
    pass NIL;
};

pub func:seam_delivery = NIL(int64:time, Envelope:e) {
    relay seam_pair(68i64, time);  // D
    relay seam_int(e.from => int64);
    relay seam_int(e.to => int64);
    pick (e.msg) {
        (PeerMsg.RequestVote(v)) {
            relay seam_pair(1i64, v.term);
            relay seam_int(v.candidate => int64);
            relay seam_int(v.last_idx);
            relay seam_int(v.last_term);
        },
        (PeerMsg.RequestVoteResp(v)) {
            relay seam_pair(2i64, v.term);
            relay seam_int(is (v.granted) : 1i64 : 0i64);
        },
        (PeerMsg.AppendEntries(a)) {
            relay seam_pair(3i64, a.term);
            relay seam_int(a.leader => int64);
            relay seam_int(a.prev_idx);
            relay seam_int(a.prev_term);
            relay seam_int(a.leader_commit);
            relay seam_bytes(a.entries);
        },
        (PeerMsg.AppendEntriesResp(a)) {
            relay seam_pair(4i64, a.term);
            relay seam_int(is (a.success) : 1i64 : 0i64);
            relay seam_int(a.current_idx);
            relay seam_int(a.first_idx);
        },
        (PeerMsg.InstallSnapshot(s)) {
            relay seam_pair(5i64, s.term);
            relay seam_int(s.leader => int64);
            relay seam_int(s.last_idx);
            relay seam_int(s.last_term);
            relay seam_bytes(s.members);
            relay seam_bytes(s.data);
        },
        (PeerMsg.InstallSnapshotResp(s)) {
            relay seam_pair(6i64, s.term);
            relay seam_int(is (s.success) : 1i64 : 0i64);
            relay seam_int(s.last_idx);
        }
    }
    pass NIL;
};
