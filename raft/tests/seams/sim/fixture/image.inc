        relay seam_pair(73i64, i + 1i64);  // I: node and complete store image
        relay seam_int(img.term);
        relay seam_int(img.vote => int64);
        relay seam_int(img.base);
        relay seam_int(is (img.has_snapshot) : 1i64 : 0i64);
        relay seam_int(img.snap_idx);
        relay seam_int(img.snap_term);
        relay seam_int(img.limits.max_batch => int64);
        relay seam_int(img.limits.max_payload);
        relay seam_int(img.limits.max_snapshot);
        relay seam_int(img.limits.max_nodes => int64);
        relay seam_int(img.fail_after);
        relay seam_bytes(raw entries_pack(@img.entries));
        relay seam_bytes(raw members_pack(@img.snap_members));
        relay seam_bytes(img.snap_data);
