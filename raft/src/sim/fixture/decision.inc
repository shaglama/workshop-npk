    // C, B and S each append one ticket on S1. Check the evidence
    // itself, so silence or an Unknown cannot pass the positive runs.
    if (d.tickets.count != 1i64) { #unreachable(); }
    Ticket:ticket = d.tickets[0i64];
    if (ticket.from != 1i32 || ticket.idx != 2i64 || ticket.term != 1i64 ||
        ticket.seen.idx != 2i64) { #unreachable(); }
    if (sc.nodes == 1i32) {
        if (ticket.outcome != Outcome.Committed || ticket.seen.replacement ||
            ticket.seen.term != 1i64 || d.history.count != 1i64) { #unreachable(); }
    } else {
        // The snapshot branch restores S1 instead of a sixth Apply.
        bool:r5 = d.report.applied_total == 5i64;
        int64:expected = is (r5) : 1i64 : 2i64;
        if (ticket.outcome != Outcome.Overwritten || ticket.seen.replacement != r5 ||
            ticket.seen.term != expected) { #unreachable(); }
    }
