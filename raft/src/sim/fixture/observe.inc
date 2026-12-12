    // At entry to drain, after the successful handler and before any
    // resolution. Observe the core's raw records independently of the
    // shell's term comparisons and choice of reply. A ticket's channel
    // identifies its node, incarnation and particular use of the index.
    for (int64:j in 0i64...fx.committed.count) {
        CommitMark:m = fx.committed[j];
        int64:ticket = raw pending_slot(d, m.idx);
        if (ticket >= 0i64) {
            relay await answer(d.pending[ticket].reply, SubmitResp.Observed(m.idx, m.term, false));
        }
    }
    for (int64:j in 0i64...discarded.replaced.count) {
        SnapshotReplacement:p = discarded.replaced[j];
        int64:ticket = raw pending_slot(d, p.idx);
        if (ticket >= 0i64) {
            relay await answer(d.pending[ticket].reply, SubmitResp.Observed(p.idx, p.term, true));
        }
    }
