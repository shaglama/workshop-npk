
// Inserted immediately after the joined cluster's store_image.
        relay trace_number(-1i64);
        relay trace_number(i);
        relay trace_number(img.term);
        relay trace_number(img.vote => int64);
        relay trace_number(img.base);
        relay trace_number(is (img.has_snapshot) : 1i64 : 0i64);
        relay trace_number(img.snap_idx);
        relay trace_number(img.snap_term);
        relay trace_bytes(raw members_pack(@img.snap_members));
        relay trace_bytes(img.snap_data);
        relay trace_bytes(raw entries_pack(@img.entries));
        relay trace_number(img.limits.max_batch => int64);
        relay trace_number(img.limits.max_nodes => int64);
        relay trace_number(img.limits.max_payload);
        relay trace_number(img.limits.max_snapshot);
        relay trace_number(img.fail_after);
