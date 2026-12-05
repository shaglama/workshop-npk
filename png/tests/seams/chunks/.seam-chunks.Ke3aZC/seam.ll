target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%"npk.prelude.Duration" = type { i64 }
%"npk.prelude.Path" = type { { ptr, i64, i64 } }
%"npk.prelude.ByteReader" = type { i32 }
%"npk.prelude.ByteWriter" = type { i32 }
%"npk.prelude.FracParts" = type { i8, i256, i256, i256 }
%"npk.prelude.CplxF32" = type { float, float }
%"npk.prelude.CplxF64" = type { double, double }
%"npk.prelude.CplxT32" = type { i32, i32 }
%"npk.prelude.CplxT64" = type { i64, i64 }
%"npk.png_common.Limits" = type { i32, i64 }
%"npk.png_chunks.Ihdr" = type { i32, i32, i32, i32, i32 }
%"npk.png_chunks.Plte" = type { i32, [768 x i8] }
%"npk.png_chunks.Trns" = type { i8, i16, i16, i16, i16, i32, [256 x i8] }
%"npk.png_chunks.IdatSrc" = type { { ptr, i64 }, i64, i64, i32, i8 }
%"npk.png_chunks.PngHead" = type { %"npk.png_chunks.Ihdr", %"npk.png_chunks.Plte", %"npk.png_chunks.Trns", %"npk.png_chunks.IdatSrc", { ptr, i64 }, i64 }
%"npk.png_chunks.Chunk" = type { i32, i64, i64 }
%"npk.png_chunks.Fork" = type { i64, [2 x i64] }
%"npk.prelude.TextReader<ByteReader>" = type { %"npk.prelude.ByteReader", { ptr, i64, i64 }, i64, i8, i8 }
%"npk.prelude.LineBufWriter<ByteWriter>" = type { %"npk.prelude.ByteWriter", { ptr, i64, i64 } }
%"npk.prelude.TextWriter<LineBufWriter<ByteWriter>>" = type { %"npk.prelude.LineBufWriter<ByteWriter>", i32 }
%"npk.prelude.TextWriter<ByteWriter>" = type { %"npk.prelude.ByteWriter", i32 }
%"npk.prelude.List<Fork>" = type { ptr, i64, i64 }

declare ptr @npk_aalloc(i64, i64)
declare ptr @npk_alloc(i64)
declare ptr @npk_alloc_managed(i64)
declare { i64, i32 } @npk_arena_alloc(ptr, i64)
declare ptr @npk_arena_at(ptr, i64, i64, i32)
declare void @npk_arena_destroy(ptr)
declare i32 @npk_arena_free(ptr, i64, i64, i32)
declare { ptr, ptr, i64, i64, i64 } @npk_arena_make(i64, i64)
declare void @npk_arena_reset(ptr, i64)
declare { { ptr, i64, i64 }, i32 } @npk_buffer_new(i64)
declare ptr @npk_calloc(i64, i64)
declare i32 @npk_chain_depth()
declare i32 @npk_chain_site(i32)
declare { i64, i32 } @npk_clone_exec(ptr)
declare { i32 } @npk_close(i32)
declare void @npk_dalloc(ptr)
declare void @npk_driver_retire(i64)
declare { ptr, i64 } @npk_environ()
declare void @npk_exit(i32)
declare i64 @npk_hardware_concurrency()
declare { { ptr, i64, i64 }, i32 } @npk_int_to_string(i64)
declare ptr @memcpy(ptr, ptr, i64)
declare ptr @memset(ptr, i32, i64)
declare ptr @memmove(ptr, ptr, i64)
declare i64 @npk_mono_now()
declare { i32, i32 } @npk_open({ ptr, i64, i64 }, i64, i64)
declare i8 @npk_path_exists({ ptr, i64, i64 })
declare ptr @npk_ralloc(ptr, i64)
declare { i64, i32 } @npk_read(i32, ptr, i64)
declare { { ptr, i64, i64 }, i32 } @npk_read_file({ ptr, i64, i64 })
declare { { ptr, i64, i64 }, i32 } @npk_read_stdin()
declare i64 @npk_sarena_bump(ptr, i64)
declare void @npk_sarena_destroy(ptr)
declare ptr @npk_sarena_slot(ptr, i64, i64)
declare ptr @npk_sarena_make(i64, i64)
declare { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 }, { ptr, i64, i64 })
declare i8 @npk_string_equals({ ptr, i64, i64 }, { ptr, i64, i64 })
declare { ptr, i64, i64 } @npk_string_from_bytes(ptr, i64)
declare { { ptr, i64, i64 }, i32 } @npk_string_slice({ ptr, i64, i64 }, i64, i64)
declare { { ptr, i64, i64 }, i32 } @npk_to_cstring({ ptr, i64, i64 })
declare i64 @npk_wild_live_count()
declare void @npk_wild_release_all()
declare ptr @npk_wildx_alloc(i64)
declare i64 @npk_wildx_call(ptr, i64)
declare void @npk_wildx_free(ptr)
declare void @npk_wildx_seal(ptr)
declare { i64, i32 } @npk_write(i32, ptr, i64)
declare { i32 } @npk_write_file({ ptr, i64, i64 }, { ptr, i64, i64 })
declare void @npk_trap(i32)
declare void @npk_raise(i32)
declare void @llvm.assume(i1)
declare void @npk_chain_reset(i32)
declare void @npk_chain_push(i32)
declare void @npk_park_until(i64)
declare ptr @npk_exec()
declare void @npk_windup_note(i32)
declare i64 @npk_park_take()
declare void @npk_park_sleep(i64)
declare i32 @npk_frozen_get()
declare void @npk_rq_push(ptr)
declare i32 @npk_run_until(ptr, i64)
declare i32 @npk_task_done(ptr)
declare void @npk_windup_all(ptr)
declare i64 @npk_join_deadline()
declare i64 @npk_windup_grace()
declare ptr @npk_thread_start(ptr, ptr, i64)
declare i32 @npk_thread_join(ptr, i64)
declare i64 @npk_ch_open(i64, i64)
declare i32 @npk_ch_close(i64)
declare i32 @npk_ch_try_send(i64, ptr)
declare i32 @npk_ch_send_wait(i64, ptr, i64, ptr)
declare i32 @npk_ch_recv_wait(i64, ptr, i64, ptr)
declare i32 @npk_ch_try_recv(i64, ptr)
declare i32 @npk_ch_reclaim(i64)
declare i32 @npk_mutex_acquire_wait(ptr, i64, ptr)
declare void @npk_guard_release(ptr)
declare i32 @npk_rw_read_wait(ptr, i64, ptr)
declare i32 @npk_rw_write_wait(ptr, i64, ptr)
declare void @npk_rw_release_read(ptr)
declare void @npk_cv_begin(ptr, ptr, i64, ptr)
declare void @npk_cv_done(ptr, ptr)
declare void @npk_cv_signal(ptr)
declare void @npk_cv_broadcast(ptr)
declare i64 @npk_barrier_arrive(ptr)
declare i32 @npk_barrier_poll(ptr, i64, i64, ptr)
declare void @npk_barrier_cancel(ptr, i64, ptr)
declare void @npk_io_register(i32, i32)
declare void @npk_io_unwatch(i32)
declare void @npk_ofd_close(i32)
%"npk.frame.hdr" = type { ptr, i32, i32, { i32 }, ptr, ptr, ptr, ptr, i64, ptr, ptr, ptr }
declare i64 @npk_sys6(i64, i64, i64, i64, i64, i64, i64)
declare { i8, i1 } @llvm.sadd.with.overflow.i8(i8, i8)
declare { i8, i1 } @llvm.uadd.with.overflow.i8(i8, i8)
declare { i8, i1 } @llvm.ssub.with.overflow.i8(i8, i8)
declare { i8, i1 } @llvm.usub.with.overflow.i8(i8, i8)
declare { i8, i1 } @llvm.smul.with.overflow.i8(i8, i8)
declare { i8, i1 } @llvm.umul.with.overflow.i8(i8, i8)
declare { i16, i1 } @llvm.sadd.with.overflow.i16(i16, i16)
declare { i16, i1 } @llvm.uadd.with.overflow.i16(i16, i16)
declare { i16, i1 } @llvm.ssub.with.overflow.i16(i16, i16)
declare { i16, i1 } @llvm.usub.with.overflow.i16(i16, i16)
declare { i16, i1 } @llvm.smul.with.overflow.i16(i16, i16)
declare { i16, i1 } @llvm.umul.with.overflow.i16(i16, i16)
declare { i32, i1 } @llvm.sadd.with.overflow.i32(i32, i32)
declare { i32, i1 } @llvm.uadd.with.overflow.i32(i32, i32)
declare { i32, i1 } @llvm.ssub.with.overflow.i32(i32, i32)
declare { i32, i1 } @llvm.usub.with.overflow.i32(i32, i32)
declare { i32, i1 } @llvm.smul.with.overflow.i32(i32, i32)
declare { i32, i1 } @llvm.umul.with.overflow.i32(i32, i32)
declare { i64, i1 } @llvm.sadd.with.overflow.i64(i64, i64)
declare { i64, i1 } @llvm.uadd.with.overflow.i64(i64, i64)
declare { i64, i1 } @llvm.ssub.with.overflow.i64(i64, i64)
declare { i64, i1 } @llvm.usub.with.overflow.i64(i64, i64)
declare { i64, i1 } @llvm.smul.with.overflow.i64(i64, i64)
declare { i64, i1 } @llvm.umul.with.overflow.i64(i64, i64)
declare { i128, i1 } @llvm.sadd.with.overflow.i128(i128, i128)
declare { i128, i1 } @llvm.uadd.with.overflow.i128(i128, i128)
declare { i128, i1 } @llvm.ssub.with.overflow.i128(i128, i128)
declare { i128, i1 } @llvm.usub.with.overflow.i128(i128, i128)
declare { i128, i1 } @llvm.smul.with.overflow.i128(i128, i128)
declare { i128, i1 } @llvm.umul.with.overflow.i128(i128, i128)
declare { i256, i1 } @llvm.sadd.with.overflow.i256(i256, i256)
declare { i256, i1 } @llvm.uadd.with.overflow.i256(i256, i256)
declare { i256, i1 } @llvm.ssub.with.overflow.i256(i256, i256)
declare { i256, i1 } @llvm.usub.with.overflow.i256(i256, i256)
declare { i256, i1 } @llvm.smul.with.overflow.i256(i256, i256)
declare { i256, i1 } @llvm.umul.with.overflow.i256(i256, i256)
declare { i512, i1 } @llvm.sadd.with.overflow.i512(i512, i512)
declare { i512, i1 } @llvm.uadd.with.overflow.i512(i512, i512)
declare { i512, i1 } @llvm.ssub.with.overflow.i512(i512, i512)
declare { i512, i1 } @llvm.usub.with.overflow.i512(i512, i512)
declare { i512, i1 } @llvm.smul.with.overflow.i512(i512, i512)
declare { i512, i1 } @llvm.umul.with.overflow.i512(i512, i512)
declare { i1024, i1 } @llvm.sadd.with.overflow.i1024(i1024, i1024)
declare { i1024, i1 } @llvm.uadd.with.overflow.i1024(i1024, i1024)
declare { i1024, i1 } @llvm.ssub.with.overflow.i1024(i1024, i1024)
declare { i1024, i1 } @llvm.usub.with.overflow.i1024(i1024, i1024)
declare { i1024, i1 } @llvm.smul.with.overflow.i1024(i1024, i1024)
declare { i1024, i1 } @llvm.umul.with.overflow.i1024(i1024, i1024)
declare { i2048, i1 } @llvm.sadd.with.overflow.i2048(i2048, i2048)
declare { i2048, i1 } @llvm.uadd.with.overflow.i2048(i2048, i2048)
declare { i2048, i1 } @llvm.ssub.with.overflow.i2048(i2048, i2048)
declare { i2048, i1 } @llvm.usub.with.overflow.i2048(i2048, i2048)
declare { i2048, i1 } @llvm.smul.with.overflow.i2048(i2048, i2048)
declare { i2048, i1 } @llvm.umul.with.overflow.i2048(i2048, i2048)
declare { i4096, i1 } @llvm.sadd.with.overflow.i4096(i4096, i4096)
declare { i4096, i1 } @llvm.uadd.with.overflow.i4096(i4096, i4096)
declare { i4096, i1 } @llvm.ssub.with.overflow.i4096(i4096, i4096)
declare { i4096, i1 } @llvm.usub.with.overflow.i4096(i4096, i4096)
declare { i4096, i1 } @llvm.smul.with.overflow.i4096(i4096, i4096)
declare { i4096, i1 } @llvm.umul.with.overflow.i4096(i4096, i4096)
declare float @llvm.sqrt.f32(float)
declare double @llvm.sqrt.f64(double)

%"npk.frame.prelude.sleep" = type { ptr, i32, i32, { i32 }, ptr, ptr, ptr, ptr, i64, ptr, ptr, ptr, %"npk.prelude.Duration", ptr }
%"npk.frame.prelude.io_ready" = type { ptr, i32, i32, { i32 }, ptr, ptr, ptr, ptr, i64, ptr, ptr, ptr, i32, i32, %"npk.prelude.Duration", ptr, i64, ptr, ptr }
%"npk.frame.prelude.io_ready2" = type { ptr, i32, i32, { i32 }, ptr, ptr, ptr, ptr, i64, ptr, ptr, ptr, i32, i32, i32, i32, %"npk.prelude.Duration", ptr, i64, ptr, ptr, ptr }
%"npk.frame.prelude.ByteReader:Reader.read" = type { ptr, i32, i32, { i64, i32 }, ptr, ptr, ptr, ptr, i64, ptr, ptr, ptr, ptr, { ptr, i64 }, %"npk.prelude.Duration", ptr, i64, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr }
%"npk.frame.prelude.ByteWriter:Writer.write" = type { ptr, i32, i32, { i64, i32 }, ptr, ptr, ptr, ptr, i64, ptr, ptr, ptr, ptr, { ptr, i64 }, %"npk.prelude.Duration", ptr, i64, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr }
%"npk.frame.prelude.ByteWriter:Writer.flush" = type { ptr, i32, i32, { i32 }, ptr, ptr, ptr, ptr, i64, ptr, ptr, ptr, ptr, %"npk.prelude.Duration", ptr }
%"npk.frame.prelude.ByteReader.seek" = type { ptr, i32, i32, { i64, i32 }, ptr, ptr, ptr, ptr, i64, ptr, ptr, ptr, ptr, i32, i64, %"npk.prelude.Duration", ptr, ptr, ptr, ptr }
@"npk.prelude.O_RDONLY" = constant i32 0
@"npk.prelude.O_WRONLY" = constant i32 1
@"npk.prelude.O_RDWR" = constant i32 2
@"npk.prelude.O_CREAT" = constant i32 64
@"npk.prelude.O_EXCL" = constant i32 128
@"npk.prelude.O_NOCTTY" = constant i32 256
@"npk.prelude.O_TRUNC" = constant i32 512
@"npk.prelude.O_APPEND" = constant i32 1024
@"npk.prelude.O_NONBLOCK" = constant i32 2048
@"npk.prelude.O_DSYNC" = constant i32 4096
@"npk.prelude.O_DIRECTORY" = constant i32 65536
@"npk.prelude.O_NOFOLLOW" = constant i32 131072
@"npk.prelude.O_CLOEXEC" = constant i32 524288
@"npk.prelude.O_SYNC" = constant i32 1052672
@"npk.prelude.O_PATH" = constant i32 2097152
@"npk.prelude.PROT_NONE" = constant i32 0
@"npk.prelude.PROT_READ" = constant i32 1
@"npk.prelude.PROT_WRITE" = constant i32 2
@"npk.prelude.PROT_EXEC" = constant i32 4
@"npk.prelude.MAP_SHARED" = constant i32 1
@"npk.prelude.MAP_PRIVATE" = constant i32 2
@"npk.prelude.MAP_FIXED" = constant i32 16
@"npk.prelude.MAP_ANONYMOUS" = constant i32 32
@"npk.prelude.MAP_NORESERVE" = constant i32 16384
@"npk.prelude.MAP_POPULATE" = constant i32 32768
@"npk.prelude.MAP_FIXED_NOREPLACE" = constant i32 1048576
@"npk.prelude.S_NONE" = constant i32 0
@"npk.prelude.S_IXOTH" = constant i32 1
@"npk.prelude.S_IWOTH" = constant i32 2
@"npk.prelude.S_IROTH" = constant i32 4
@"npk.prelude.S_IRWXO" = constant i32 7
@"npk.prelude.S_IXGRP" = constant i32 8
@"npk.prelude.S_IWGRP" = constant i32 16
@"npk.prelude.S_IRGRP" = constant i32 32
@"npk.prelude.S_IRWXG" = constant i32 56
@"npk.prelude.S_IXUSR" = constant i32 64
@"npk.prelude.S_IWUSR" = constant i32 128
@"npk.prelude.S_IRUSR" = constant i32 256
@"npk.prelude.S_IRWXU" = constant i32 448
@"npk.prelude.S_ISVTX" = constant i32 512
@"npk.prelude.S_ISGID" = constant i32 1024
@"npk.prelude.S_ISUID" = constant i32 2048
define i8 @"npk.prelude.ListLen"(i64 %a0) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca i64
  store i64 %a0, ptr %t0
  %t1 = load i64, ptr %t0
  %t2 = icmp sge i64 %t1, 0
  %t3 = zext i1 %t2 to i8
  %t4 = icmp ne i8 %t3, 0
  br i1 %t4, label %rule.c1, label %rule.no0
rule.c1:
  %t5 = load i64, ptr %t0
  %t6 = icmp sle i64 %t5, 140737488355328
  %t7 = zext i1 %t6 to i8
  %t8 = icmp ne i8 %t7, 0
  br i1 %t8, label %rule.c2, label %rule.no0
rule.c2:
  ret i8 1
rule.no0:
  ret i8 0
}

define { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.error_name"(i32 %a0) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca i32
  store i32 %a0, ptr %t0
  %t1 = load i32, ptr %t0
  switch i32 %t1, label %pk2.arm11 [ i32 663207493, label %pk2.arm0 i32 753037663, label %pk2.arm1 i32 127198843, label %pk2.arm2 i32 169809269, label %pk2.arm3 i32 554309339, label %pk2.arm4 i32 185484737, label %pk2.arm5 i32 453023225, label %pk2.arm6 i32 567623289, label %pk2.arm7 i32 439265189, label %pk2.arm8 i32 908901305, label %pk2.arm9 i32 351978537, label %pk2.arm10 i32 560407695, label %pk2.arm10 i32 468186443, label %pk2.arm10 i32 159966019, label %pk2.arm10 i32 793820911, label %pk2.arm10 i32 284919245, label %pk2.arm10 i32 1032582239, label %pk2.arm10 i32 9989483, label %pk2.arm10 i32 445439579, label %pk2.arm10 i32 638996319, label %pk2.arm10 i32 468435813, label %pk2.arm10 i32 419110317, label %pk2.arm10 i32 717173831, label %pk2.arm10 i32 492134911, label %pk2.arm10 i32 315776475, label %pk2.arm10 ]
pk2.arm0:
  %t2 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.94, 0
  %t3 = insertvalue { ptr, i64, i64 } %t2, i64 12, 1
  %t4 = insertvalue { ptr, i64, i64 } %t3, i64 0, 2
  %t5 = insertvalue { { ptr, i64, i64 }, i32 } zeroinitializer, { ptr, i64, i64 } %t4, 0
  %t6 = insertvalue { { ptr, i64, i64 }, i32 } %t5, i32 0, 1
  ret { { ptr, i64, i64 }, i32 } %t6
pk2.arm1:
  %t7 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.95, 0
  %t8 = insertvalue { ptr, i64, i64 } %t7, i64 7, 1
  %t9 = insertvalue { ptr, i64, i64 } %t8, i64 0, 2
  %t10 = insertvalue { { ptr, i64, i64 }, i32 } zeroinitializer, { ptr, i64, i64 } %t9, 0
  %t11 = insertvalue { { ptr, i64, i64 }, i32 } %t10, i32 0, 1
  ret { { ptr, i64, i64 }, i32 } %t11
pk2.arm2:
  %t12 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.96, 0
  %t13 = insertvalue { ptr, i64, i64 } %t12, i64 9, 1
  %t14 = insertvalue { ptr, i64, i64 } %t13, i64 0, 2
  %t15 = insertvalue { { ptr, i64, i64 }, i32 } zeroinitializer, { ptr, i64, i64 } %t14, 0
  %t16 = insertvalue { { ptr, i64, i64 }, i32 } %t15, i32 0, 1
  ret { { ptr, i64, i64 }, i32 } %t16
pk2.arm3:
  %t17 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.97, 0
  %t18 = insertvalue { ptr, i64, i64 } %t17, i64 11, 1
  %t19 = insertvalue { ptr, i64, i64 } %t18, i64 0, 2
  %t20 = insertvalue { { ptr, i64, i64 }, i32 } zeroinitializer, { ptr, i64, i64 } %t19, 0
  %t21 = insertvalue { { ptr, i64, i64 }, i32 } %t20, i32 0, 1
  ret { { ptr, i64, i64 }, i32 } %t21
pk2.arm4:
  %t22 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.98, 0
  %t23 = insertvalue { ptr, i64, i64 } %t22, i64 13, 1
  %t24 = insertvalue { ptr, i64, i64 } %t23, i64 0, 2
  %t25 = insertvalue { { ptr, i64, i64 }, i32 } zeroinitializer, { ptr, i64, i64 } %t24, 0
  %t26 = insertvalue { { ptr, i64, i64 }, i32 } %t25, i32 0, 1
  ret { { ptr, i64, i64 }, i32 } %t26
pk2.arm5:
  %t27 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.99, 0
  %t28 = insertvalue { ptr, i64, i64 } %t27, i64 10, 1
  %t29 = insertvalue { ptr, i64, i64 } %t28, i64 0, 2
  %t30 = insertvalue { { ptr, i64, i64 }, i32 } zeroinitializer, { ptr, i64, i64 } %t29, 0
  %t31 = insertvalue { { ptr, i64, i64 }, i32 } %t30, i32 0, 1
  ret { { ptr, i64, i64 }, i32 } %t31
pk2.arm6:
  %t32 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.100, 0
  %t33 = insertvalue { ptr, i64, i64 } %t32, i64 14, 1
  %t34 = insertvalue { ptr, i64, i64 } %t33, i64 0, 2
  %t35 = insertvalue { { ptr, i64, i64 }, i32 } zeroinitializer, { ptr, i64, i64 } %t34, 0
  %t36 = insertvalue { { ptr, i64, i64 }, i32 } %t35, i32 0, 1
  ret { { ptr, i64, i64 }, i32 } %t36
pk2.arm7:
  %t37 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.101, 0
  %t38 = insertvalue { ptr, i64, i64 } %t37, i64 15, 1
  %t39 = insertvalue { ptr, i64, i64 } %t38, i64 0, 2
  %t40 = insertvalue { { ptr, i64, i64 }, i32 } zeroinitializer, { ptr, i64, i64 } %t39, 0
  %t41 = insertvalue { { ptr, i64, i64 }, i32 } %t40, i32 0, 1
  ret { { ptr, i64, i64 }, i32 } %t41
pk2.arm8:
  %t42 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.102, 0
  %t43 = insertvalue { ptr, i64, i64 } %t42, i64 11, 1
  %t44 = insertvalue { ptr, i64, i64 } %t43, i64 0, 2
  %t45 = insertvalue { { ptr, i64, i64 }, i32 } zeroinitializer, { ptr, i64, i64 } %t44, 0
  %t46 = insertvalue { { ptr, i64, i64 }, i32 } %t45, i32 0, 1
  ret { { ptr, i64, i64 }, i32 } %t46
pk2.arm9:
  %t47 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.103, 0
  %t48 = insertvalue { ptr, i64, i64 } %t47, i64 14, 1
  %t49 = insertvalue { ptr, i64, i64 } %t48, i64 0, 2
  %t50 = insertvalue { { ptr, i64, i64 }, i32 } zeroinitializer, { ptr, i64, i64 } %t49, 0
  %t51 = insertvalue { { ptr, i64, i64 }, i32 } %t50, i32 0, 1
  ret { { ptr, i64, i64 }, i32 } %t51
pk2.arm10:
  %t52 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.104, 0
  %t53 = insertvalue { ptr, i64, i64 } %t52, i64 13, 1
  %t54 = insertvalue { ptr, i64, i64 } %t53, i64 0, 2
  %t55 = insertvalue { { ptr, i64, i64 }, i32 } zeroinitializer, { ptr, i64, i64 } %t54, 0
  %t56 = insertvalue { { ptr, i64, i64 }, i32 } %t55, i32 0, 1
  ret { { ptr, i64, i64 }, i32 } %t56
pk2.arm11:
  %t57 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.105, 0
  %t58 = insertvalue { ptr, i64, i64 } %t57, i64 12, 1
  %t59 = insertvalue { ptr, i64, i64 } %t58, i64 0, 2
  %t60 = insertvalue { { ptr, i64, i64 }, i32 } zeroinitializer, { ptr, i64, i64 } %t59, 0
  %t61 = insertvalue { { ptr, i64, i64 }, i32 } %t60, i32 0, 1
  ret { { ptr, i64, i64 }, i32 } %t61
pk2.done:
  ret { { ptr, i64, i64 }, i32 } zeroinitializer
}

define { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.num"(i64 %a0) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca i64
  %t4 = alloca { ptr, i64, i64 }
  %t5 = alloca i8
  store i8 0, ptr %t5
  store i64 %a0, ptr %t0
  %t1 = load i64, ptr %t0
  %t2 = call { { ptr, i64, i64 }, i32 } @npk_int_to_string(i64 %t1)
  %t3 = extractvalue { { ptr, i64, i64 }, i32 } %t2, 0
  store { ptr, i64, i64 } %t3, ptr %t4
  store i8 1, ptr %t5
  %t6 = insertvalue { { ptr, i64, i64 }, i32 } zeroinitializer, { ptr, i64, i64 } %t3, 0
  %t7 = insertvalue { { ptr, i64, i64 }, i32 } %t6, i32 0, 1
  ret { { ptr, i64, i64 }, i32 } %t7
}

define { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.nl"({ ptr, i64, i64 } %a0, { ptr, i64, i64 } %a1) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca { ptr, i64, i64 }
  %t1 = alloca { ptr, i64, i64 }
  %t8 = alloca { ptr, i64, i64 }
  %t9 = alloca i8
  store i8 0, ptr %t9
  %t13 = alloca { ptr, i64, i64 }
  %t14 = alloca i8
  store i8 0, ptr %t14
  store { ptr, i64, i64 } %a0, ptr %t0
  store { ptr, i64, i64 } %a1, ptr %t1
  %t2 = load { ptr, i64, i64 }, ptr %t0
  %t3 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.106, 0
  %t4 = insertvalue { ptr, i64, i64 } %t3, i64 1, 1
  %t5 = insertvalue { ptr, i64, i64 } %t4, i64 0, 2
  %t6 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t2, { ptr, i64, i64 } %t5)
  %t7 = extractvalue { { ptr, i64, i64 }, i32 } %t6, 0
  store { ptr, i64, i64 } %t7, ptr %t8
  store i8 1, ptr %t9
  %t10 = load { ptr, i64, i64 }, ptr %t1
  %t11 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t7, { ptr, i64, i64 } %t10)
  %t12 = extractvalue { { ptr, i64, i64 }, i32 } %t11, 0
  store { ptr, i64, i64 } %t12, ptr %t13
  store i8 1, ptr %t14
  %t15 = insertvalue { { ptr, i64, i64 }, i32 } zeroinitializer, { ptr, i64, i64 } %t12, 0
  %t16 = insertvalue { { ptr, i64, i64 }, i32 } %t15, i32 0, 1
  %t17 = load i8, ptr %t9
  %t18 = icmp ne i8 %t17, 0
  br i1 %t18, label %tmp.drop0, label %tmp.done1
tmp.drop0:
  call void @"npk.drop.3"(ptr %t8)
  store i8 0, ptr %t9
  br label %tmp.done1
tmp.done1:
  ret { { ptr, i64, i64 }, i32 } %t16
}

define { i64, i32 } @"npk.seam_chunks.parse_job"({ ptr, i64 } %a0, { ptr, i64 } %a1) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca { ptr, i64 }
  %t1 = alloca { ptr, i64 }
  %t2 = alloca i64
  %t3 = alloca i64
  %t4 = alloca i8
  %t5 = alloca i8
  %t23 = alloca i64
  %t24 = alloca i8
  %t26 = alloca i64
  %t29 = alloca i8
  %t43 = alloca i8
  store { ptr, i64 } %a0, ptr %t0
  store { ptr, i64 } %a1, ptr %t1
  store i64 0, ptr %t2
  store i64 0, ptr %t3
  store i8 0, ptr %t4
  store i8 0, ptr %t5
  %t6 = load { ptr, i64 }, ptr %t0
  %t7 = extractvalue { ptr, i64 } %t6, 1
  %t8 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t7, i64 1)
  %t9 = extractvalue { i64, i1 } %t8, 0
  %t10 = extractvalue { i64, i1 } %t8, 1
  br i1 %t10, label %ovf.trap0, label %ovf.ok1
ovf.trap0:
  call void @npk_chain_reset(i32 1)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok1:
  %t11 = insertvalue { i64, i64, i8 } zeroinitializer, i64 0, 0
  %t12 = insertvalue { i64, i64, i8 } %t11, i64 %t9, 1
  %t13 = insertvalue { i64, i64, i8 } %t12, i8 0, 2
  %t14 = extractvalue { i64, i64, i8 } %t13, 0
  %t15 = extractvalue { i64, i64, i8 } %t13, 1
  %t16 = extractvalue { i64, i64, i8 } %t13, 2
  %t17 = icmp ne i8 %t16, 0
  %t18 = icmp sgt i64 %t14, %t15
  %t19 = icmp sge i64 %t14, %t15
  %t20 = select i1 %t17, i1 %t18, i1 %t19
  %t21 = sub i64 %t15, 1
  %t22 = select i1 %t17, i64 %t15, i64 %t21
  store i64 %t22, ptr %t23
  %t25 = zext i1 %t20 to i8
  store i8 %t25, ptr %t24
  store i64 %t14, ptr %t26
  br label %fr.head2
fr.head2:
  %t27 = load i8, ptr %t24
  %t28 = icmp ne i8 %t27, 0
  br i1 %t28, label %fr.done5, label %fr.body3
fr.body3:
  store i8 32, ptr %t29
  %t30 = load i64, ptr %t26
  %t31 = load { ptr, i64 }, ptr %t0
  %t32 = extractvalue { ptr, i64 } %t31, 1
  %t33 = icmp slt i64 %t30, %t32
  %t34 = zext i1 %t33 to i8
  %t35 = icmp ne i8 %t34, 0
  br i1 %t35, label %if.then6, label %if.done7
if.then6:
  %t36 = load { ptr, i64 }, ptr %t0
  %t37 = load i64, ptr %t26
  %t38 = extractvalue { ptr, i64 } %t36, 1
  %t39 = icmp ult i64 %t37, %t38
  br i1 %t39, label %idx.ok9, label %idx.oob8
idx.oob8:
  call void @npk_chain_reset(i32 2)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok9:
  %t40 = extractvalue { ptr, i64 } %t36, 0
  %t41 = getelementptr i8, ptr %t40, i64 %t37
  %t42 = load i8, ptr %t41
  store i8 %t42, ptr %t29
  br label %if.done7
if.done7:
  %t44 = load i8, ptr %t29
  %t45 = icmp uge i8 %t44, 48
  %t46 = zext i1 %t45 to i8
  %t47 = icmp ne i8 %t46, 0
  store i8 0, ptr %t43
  br i1 %t47, label %sc.rhs13, label %sc.done14
sc.rhs13:
  %t48 = load i8, ptr %t29
  %t49 = icmp ule i8 %t48, 57
  %t50 = zext i1 %t49 to i8
  %t51 = icmp ne i8 %t50, 0
  %t52 = zext i1 %t51 to i8
  store i8 %t52, ptr %t43
  br label %sc.done14
sc.done14:
  %t53 = load i8, ptr %t43
  %t54 = icmp ne i8 %t53, 0
  br i1 %t54, label %if.then10, label %if.else12
if.then10:
  %t55 = load i64, ptr %t3
  %t56 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %t55, i64 10)
  %t57 = extractvalue { i64, i1 } %t56, 0
  %t58 = extractvalue { i64, i1 } %t56, 1
  br i1 %t58, label %ovf.trap15, label %ovf.ok16
ovf.trap15:
  call void @npk_chain_reset(i32 3)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok16:
  %t59 = load i8, ptr %t29
  %t60 = call { i8, i1 } @llvm.usub.with.overflow.i8(i8 %t59, i8 48)
  %t61 = extractvalue { i8, i1 } %t60, 0
  %t62 = extractvalue { i8, i1 } %t60, 1
  br i1 %t62, label %ovf.trap17, label %ovf.ok18
ovf.trap17:
  call void @npk_chain_reset(i32 3)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok18:
  %t63 = zext i8 %t61 to i64
  %t64 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t57, i64 %t63)
  %t65 = extractvalue { i64, i1 } %t64, 0
  %t66 = extractvalue { i64, i1 } %t64, 1
  br i1 %t66, label %ovf.trap19, label %ovf.ok20
ovf.trap19:
  call void @npk_chain_reset(i32 3)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok20:
  store i64 %t65, ptr %t3
  store i8 1, ptr %t4
  br label %if.done11
if.else12:
  %t67 = load i8, ptr %t29
  %t68 = icmp eq i8 %t67, 45
  %t69 = zext i1 %t68 to i8
  %t70 = icmp ne i8 %t69, 0
  br i1 %t70, label %if.then21, label %if.else23
if.then21:
  store i8 1, ptr %t5
  br label %if.done22
if.else23:
  %t71 = load i8, ptr %t4
  %t72 = icmp ne i8 %t71, 0
  br i1 %t72, label %if.then24, label %if.done25
if.then24:
  %t73 = load i8, ptr %t5
  %t74 = icmp ne i8 %t73, 0
  br i1 %t74, label %if.then26, label %if.done27
if.then26:
  %t75 = load i64, ptr %t3
  %t76 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 0, i64 %t75)
  %t77 = extractvalue { i64, i1 } %t76, 0
  %t78 = extractvalue { i64, i1 } %t76, 1
  br i1 %t78, label %ovf.trap28, label %ovf.ok29
ovf.trap28:
  call void @npk_chain_reset(i32 4)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok29:
  store i64 %t77, ptr %t3
  br label %if.done27
if.done27:
  %t79 = load i64, ptr %t2
  %t80 = load { ptr, i64 }, ptr %t1
  %t81 = extractvalue { ptr, i64 } %t80, 1
  %t82 = icmp slt i64 %t79, %t81
  %t83 = zext i1 %t82 to i8
  %t84 = icmp ne i8 %t83, 0
  br i1 %t84, label %if.then30, label %if.done31
if.then30:
  %t85 = load { ptr, i64 }, ptr %t1
  %t86 = load i64, ptr %t2
  %t87 = extractvalue { ptr, i64 } %t85, 1
  %t88 = icmp ult i64 %t86, %t87
  br i1 %t88, label %idx.ok33, label %idx.oob32
idx.oob32:
  call void @npk_chain_reset(i32 5)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok33:
  %t89 = extractvalue { ptr, i64 } %t85, 0
  %t90 = getelementptr i64, ptr %t89, i64 %t86
  %t91 = load i64, ptr %t3
  store i64 %t91, ptr %t90
  br label %if.done31
if.done31:
  %t92 = load i64, ptr %t2
  %t93 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t92, i64 1)
  %t94 = extractvalue { i64, i1 } %t93, 0
  %t95 = extractvalue { i64, i1 } %t93, 1
  br i1 %t95, label %ovf.trap34, label %ovf.ok35
ovf.trap34:
  call void @npk_chain_reset(i32 6)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok35:
  store i64 %t94, ptr %t2
  store i64 0, ptr %t3
  store i8 0, ptr %t4
  store i8 0, ptr %t5
  br label %if.done25
if.done25:
  br label %if.done22
if.done22:
  br label %if.done11
if.done11:
  br label %fr.incr4
fr.incr4:
  %t96 = load i64, ptr %t26
  %t97 = load i64, ptr %t23
  %t98 = icmp eq i64 %t96, %t97
  %t99 = zext i1 %t98 to i8
  store i8 %t99, ptr %t24
  %t100 = select i1 %t98, i64 0, i64 1
  %t101 = add i64 %t96, %t100
  store i64 %t101, ptr %t26
  br label %fr.head2
fr.done5:
  %t102 = load i64, ptr %t2
  %t103 = insertvalue { i64, i32 } zeroinitializer, i64 %t102, 0
  %t104 = insertvalue { i64, i32 } %t103, i32 0, 1
  ret { i64, i32 } %t104
}

define { i32, i32 } @"npk.seam_chunks.write_report"({ ptr, i64, i64 } %a0, { ptr, i64, i64 } %a1) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca { ptr, i64, i64 }
  %t1 = alloca { ptr, i64, i64 }
  %t2 = alloca { i32 }
  store { ptr, i64, i64 } %a0, ptr %t0
  store { ptr, i64, i64 } %a1, ptr %t1
  %t3 = load { ptr, i64, i64 }, ptr %t0
  %t4 = load { ptr, i64, i64 }, ptr %t1
  %t5 = call { i32 } @npk_write_file({ ptr, i64, i64 } %t3, { ptr, i64, i64 } %t4)
  store { i32 } %t5, ptr %t2
  %t6 = load { i32 }, ptr %t2
  %t7 = extractvalue { i32 } %t6, 0
  %t8 = icmp ne i32 %t7, 0
  %t9 = zext i1 %t8 to i8
  %t10 = icmp ne i8 %t9, 0
  br i1 %t10, label %if.then0, label %if.done1
if.then0:
  %t11 = insertvalue { i32, i32 } zeroinitializer, i32 1, 0
  %t12 = insertvalue { i32, i32 } %t11, i32 0, 1
  ret { i32, i32 } %t12
if.done1:
  %t13 = insertvalue { i32, i32 } zeroinitializer, i32 0, 0
  %t14 = insertvalue { i32, i32 } %t13, i32 0, 1
  ret { i32, i32 } %t14
}

define { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.list_str"({ ptr, i64 } %a0, i64 %a1) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca { ptr, i64 }
  %t1 = alloca i64
  %t2 = alloca { ptr, i64, i64 }
  %t6 = alloca i8
  %t20 = alloca i64
  %t21 = alloca i8
  %t23 = alloca i64
  %t32 = alloca { ptr, i64, i64 }
  %t33 = alloca i8
  store i8 0, ptr %t33
  %t47 = alloca { ptr, i64, i64 }
  %t48 = alloca i8
  store i8 0, ptr %t48
  %t51 = alloca { ptr, i64, i64 }
  %t52 = alloca i8
  store i8 0, ptr %t52
  store { ptr, i64 } %a0, ptr %t0
  store i64 %a1, ptr %t1
  %t3 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.107, 0
  %t4 = insertvalue { ptr, i64, i64 } %t3, i64 0, 1
  %t5 = insertvalue { ptr, i64, i64 } %t4, i64 0, 2
  store { ptr, i64, i64 } %t5, ptr %t2
  store i8 1, ptr %t6
  %t7 = load i64, ptr %t1
  %t8 = insertvalue { i64, i64, i8 } zeroinitializer, i64 0, 0
  %t9 = insertvalue { i64, i64, i8 } %t8, i64 %t7, 1
  %t10 = insertvalue { i64, i64, i8 } %t9, i8 0, 2
  %t11 = extractvalue { i64, i64, i8 } %t10, 0
  %t12 = extractvalue { i64, i64, i8 } %t10, 1
  %t13 = extractvalue { i64, i64, i8 } %t10, 2
  %t14 = icmp ne i8 %t13, 0
  %t15 = icmp sgt i64 %t11, %t12
  %t16 = icmp sge i64 %t11, %t12
  %t17 = select i1 %t14, i1 %t15, i1 %t16
  %t18 = sub i64 %t12, 1
  %t19 = select i1 %t14, i64 %t12, i64 %t18
  store i64 %t19, ptr %t20
  %t22 = zext i1 %t17 to i8
  store i8 %t22, ptr %t21
  store i64 %t11, ptr %t23
  br label %fr.head0
fr.head0:
  %t24 = load i8, ptr %t21
  %t25 = icmp ne i8 %t24, 0
  br i1 %t25, label %fr.done3, label %fr.body1
fr.body1:
  %t26 = load { ptr, i64, i64 }, ptr %t2
  %t27 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.108, 0
  %t28 = insertvalue { ptr, i64, i64 } %t27, i64 1, 1
  %t29 = insertvalue { ptr, i64, i64 } %t28, i64 0, 2
  %t30 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t26, { ptr, i64, i64 } %t29)
  %t31 = extractvalue { { ptr, i64, i64 }, i32 } %t30, 0
  store { ptr, i64, i64 } %t31, ptr %t32
  store i8 1, ptr %t33
  %t34 = load i8, ptr %t6
  %t35 = icmp ne i8 %t34, 0
  br i1 %t35, label %old.drop4, label %old.kept5
old.drop4:
  call void @"npk.drop.3"(ptr %t2)
  br label %old.kept5
old.kept5:
  store { ptr, i64, i64 } %t31, ptr %t2
  store i8 1, ptr %t6
  %t36 = load { ptr, i64, i64 }, ptr %t2
  %t37 = load { ptr, i64 }, ptr %t0
  %t38 = load i64, ptr %t23
  %t39 = extractvalue { ptr, i64 } %t37, 1
  %t40 = icmp ult i64 %t38, %t39
  br i1 %t40, label %idx.ok7, label %idx.oob6
idx.oob6:
  call void @npk_chain_reset(i32 7)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok7:
  %t41 = extractvalue { ptr, i64 } %t37, 0
  %t42 = getelementptr i8, ptr %t41, i64 %t38
  %t43 = load i8, ptr %t42
  %t44 = zext i8 %t43 to i64
  %t45 = call { { ptr, i64, i64 }, i32 } @npk_int_to_string(i64 %t44)
  %t46 = extractvalue { { ptr, i64, i64 }, i32 } %t45, 0
  store { ptr, i64, i64 } %t46, ptr %t47
  store i8 1, ptr %t48
  %t49 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t36, { ptr, i64, i64 } %t46)
  %t50 = extractvalue { { ptr, i64, i64 }, i32 } %t49, 0
  store { ptr, i64, i64 } %t50, ptr %t51
  store i8 1, ptr %t52
  %t53 = load i8, ptr %t6
  %t54 = icmp ne i8 %t53, 0
  br i1 %t54, label %old.drop8, label %old.kept9
old.drop8:
  call void @"npk.drop.3"(ptr %t2)
  br label %old.kept9
old.kept9:
  store { ptr, i64, i64 } %t50, ptr %t2
  store i8 1, ptr %t6
  %t55 = load i8, ptr %t48
  %t56 = icmp ne i8 %t55, 0
  br i1 %t56, label %tmp.drop10, label %tmp.done11
tmp.drop10:
  call void @"npk.drop.3"(ptr %t47)
  store i8 0, ptr %t48
  br label %tmp.done11
tmp.done11:
  br label %fr.incr2
fr.incr2:
  %t57 = load i64, ptr %t23
  %t58 = load i64, ptr %t20
  %t59 = icmp eq i64 %t57, %t58
  %t60 = zext i1 %t59 to i8
  store i8 %t60, ptr %t21
  %t61 = select i1 %t59, i64 0, i64 1
  %t62 = add i64 %t57, %t61
  store i64 %t62, ptr %t23
  br label %fr.head0
fr.done3:
  %t63 = load { ptr, i64, i64 }, ptr %t2
  store { ptr, i64, i64 } zeroinitializer, ptr %t2
  call void @"npk.vacant.3"(ptr %t2)
  store i8 0, ptr %t6
  %t64 = insertvalue { { ptr, i64, i64 }, i32 } zeroinitializer, { ptr, i64, i64 } %t63, 0
  %t65 = insertvalue { { ptr, i64, i64 }, i32 } %t64, i32 0, 1
  %t66 = load i8, ptr %t6
  %t67 = icmp ne i8 %t66, 0
  br i1 %t67, label %drop.go12, label %drop.done13
drop.go12:
  call void @"npk.drop.3"(ptr %t2)
  br label %drop.done13
drop.done13:
  ret { { ptr, i64, i64 }, i32 } %t65
}

define { i32, i32 } @"npk.seam_chunks.seq"({ ptr, i64 } %a0, { ptr, i64 } %a1, { ptr, i64 } %a2, { ptr, i64, i64 } %a3) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca { ptr, i64 }
  %t1 = alloca { ptr, i64 }
  %t2 = alloca { ptr, i64 }
  %t3 = alloca { ptr, i64, i64 }
  %t4 = alloca i32
  %t12 = alloca i64
  %t19 = alloca i64
  %t26 = alloca i64
  %t33 = alloca i64
  %t40 = alloca %"npk.png_common.Limits"
  %t45 = alloca { ptr, i64, i64 }
  %t49 = alloca i8
  %t50 = alloca { %"npk.png_chunks.PngHead", i32 }
  %t66 = alloca { { ptr, i64, i64 }, i32 }
  %t67 = alloca i8
  store i8 0, ptr %t67
  %t69 = alloca { ptr, i64, i64 }
  %t70 = alloca i8
  store i8 0, ptr %t70
  %t72 = alloca { { ptr, i64, i64 }, i32 }
  %t73 = alloca i8
  store i8 0, ptr %t73
  %t75 = alloca { ptr, i64, i64 }
  %t76 = alloca i8
  store i8 0, ptr %t76
  %t79 = alloca { ptr, i64, i64 }
  %t80 = alloca i8
  store i8 0, ptr %t80
  %t93 = alloca { ptr, i64, i64 }
  %t94 = alloca i8
  store i8 0, ptr %t94
  %t105 = alloca %"npk.png_chunks.PngHead"
  %t114 = alloca { ptr, i64, i64 }
  %t115 = alloca i8
  store i8 0, ptr %t115
  %t118 = alloca %"npk.png_chunks.Ihdr"
  %t129 = alloca { { ptr, i64, i64 }, i32 }
  %t130 = alloca i8
  store i8 0, ptr %t130
  %t132 = alloca { ptr, i64, i64 }
  %t133 = alloca i8
  store i8 0, ptr %t133
  %t135 = alloca { { ptr, i64, i64 }, i32 }
  %t136 = alloca i8
  store i8 0, ptr %t136
  %t138 = alloca { ptr, i64, i64 }
  %t139 = alloca i8
  store i8 0, ptr %t139
  %t142 = alloca { ptr, i64, i64 }
  %t143 = alloca i8
  store i8 0, ptr %t143
  %t158 = alloca { { ptr, i64, i64 }, i32 }
  %t159 = alloca i8
  store i8 0, ptr %t159
  %t161 = alloca { ptr, i64, i64 }
  %t162 = alloca i8
  store i8 0, ptr %t162
  %t164 = alloca { { ptr, i64, i64 }, i32 }
  %t165 = alloca i8
  store i8 0, ptr %t165
  %t167 = alloca { ptr, i64, i64 }
  %t168 = alloca i8
  store i8 0, ptr %t168
  %t171 = alloca { ptr, i64, i64 }
  %t172 = alloca i8
  store i8 0, ptr %t172
  %t187 = alloca { { ptr, i64, i64 }, i32 }
  %t188 = alloca i8
  store i8 0, ptr %t188
  %t190 = alloca { ptr, i64, i64 }
  %t191 = alloca i8
  store i8 0, ptr %t191
  %t193 = alloca { { ptr, i64, i64 }, i32 }
  %t194 = alloca i8
  store i8 0, ptr %t194
  %t196 = alloca { ptr, i64, i64 }
  %t197 = alloca i8
  store i8 0, ptr %t197
  %t200 = alloca { ptr, i64, i64 }
  %t201 = alloca i8
  store i8 0, ptr %t201
  %t216 = alloca { { ptr, i64, i64 }, i32 }
  %t217 = alloca i8
  store i8 0, ptr %t217
  %t219 = alloca { ptr, i64, i64 }
  %t220 = alloca i8
  store i8 0, ptr %t220
  %t222 = alloca { { ptr, i64, i64 }, i32 }
  %t223 = alloca i8
  store i8 0, ptr %t223
  %t225 = alloca { ptr, i64, i64 }
  %t226 = alloca i8
  store i8 0, ptr %t226
  %t229 = alloca { ptr, i64, i64 }
  %t230 = alloca i8
  store i8 0, ptr %t230
  %t245 = alloca { { ptr, i64, i64 }, i32 }
  %t246 = alloca i8
  store i8 0, ptr %t246
  %t248 = alloca { ptr, i64, i64 }
  %t249 = alloca i8
  store i8 0, ptr %t249
  %t251 = alloca { { ptr, i64, i64 }, i32 }
  %t252 = alloca i8
  store i8 0, ptr %t252
  %t254 = alloca { ptr, i64, i64 }
  %t255 = alloca i8
  store i8 0, ptr %t255
  %t258 = alloca { ptr, i64, i64 }
  %t259 = alloca i8
  store i8 0, ptr %t259
  %t272 = alloca { ptr, i64, i64 }
  %t273 = alloca i8
  store i8 0, ptr %t273
  %t276 = alloca %"npk.png_chunks.Plte"
  %t287 = alloca { { ptr, i64, i64 }, i32 }
  %t288 = alloca i8
  store i8 0, ptr %t288
  %t290 = alloca { ptr, i64, i64 }
  %t291 = alloca i8
  store i8 0, ptr %t291
  %t293 = alloca { { ptr, i64, i64 }, i32 }
  %t294 = alloca i8
  store i8 0, ptr %t294
  %t296 = alloca { ptr, i64, i64 }
  %t297 = alloca i8
  store i8 0, ptr %t297
  %t300 = alloca { ptr, i64, i64 }
  %t301 = alloca i8
  store i8 0, ptr %t301
  %t314 = alloca { ptr, i64, i64 }
  %t315 = alloca i8
  store i8 0, ptr %t315
  %t318 = alloca i8
  %t348 = alloca { { ptr, i64, i64 }, i32 }
  %t349 = alloca i8
  store i8 0, ptr %t349
  %t351 = alloca { ptr, i64, i64 }
  %t352 = alloca i8
  store i8 0, ptr %t352
  %t355 = alloca { ptr, i64, i64 }
  %t356 = alloca i8
  store i8 0, ptr %t356
  %t367 = alloca { ptr, i64, i64 }
  %t368 = alloca i8
  store i8 0, ptr %t368
  %t371 = alloca %"npk.png_chunks.Trns"
  %t374 = alloca i64
  %t384 = alloca { { ptr, i64, i64 }, i32 }
  %t385 = alloca i8
  store i8 0, ptr %t385
  %t387 = alloca { ptr, i64, i64 }
  %t388 = alloca i8
  store i8 0, ptr %t388
  %t390 = alloca { { ptr, i64, i64 }, i32 }
  %t391 = alloca i8
  store i8 0, ptr %t391
  %t393 = alloca { ptr, i64, i64 }
  %t394 = alloca i8
  store i8 0, ptr %t394
  %t397 = alloca { ptr, i64, i64 }
  %t398 = alloca i8
  store i8 0, ptr %t398
  %t413 = alloca { { ptr, i64, i64 }, i32 }
  %t414 = alloca i8
  store i8 0, ptr %t414
  %t416 = alloca { ptr, i64, i64 }
  %t417 = alloca i8
  store i8 0, ptr %t417
  %t419 = alloca { { ptr, i64, i64 }, i32 }
  %t420 = alloca i8
  store i8 0, ptr %t420
  %t422 = alloca { ptr, i64, i64 }
  %t423 = alloca i8
  store i8 0, ptr %t423
  %t426 = alloca { ptr, i64, i64 }
  %t427 = alloca i8
  store i8 0, ptr %t427
  %t442 = alloca { { ptr, i64, i64 }, i32 }
  %t443 = alloca i8
  store i8 0, ptr %t443
  %t445 = alloca { ptr, i64, i64 }
  %t446 = alloca i8
  store i8 0, ptr %t446
  %t448 = alloca { { ptr, i64, i64 }, i32 }
  %t449 = alloca i8
  store i8 0, ptr %t449
  %t451 = alloca { ptr, i64, i64 }
  %t452 = alloca i8
  store i8 0, ptr %t452
  %t455 = alloca { ptr, i64, i64 }
  %t456 = alloca i8
  store i8 0, ptr %t456
  %t471 = alloca { { ptr, i64, i64 }, i32 }
  %t472 = alloca i8
  store i8 0, ptr %t472
  %t474 = alloca { ptr, i64, i64 }
  %t475 = alloca i8
  store i8 0, ptr %t475
  %t477 = alloca { { ptr, i64, i64 }, i32 }
  %t478 = alloca i8
  store i8 0, ptr %t478
  %t480 = alloca { ptr, i64, i64 }
  %t481 = alloca i8
  store i8 0, ptr %t481
  %t484 = alloca { ptr, i64, i64 }
  %t485 = alloca i8
  store i8 0, ptr %t485
  %t500 = alloca { { ptr, i64, i64 }, i32 }
  %t501 = alloca i8
  store i8 0, ptr %t501
  %t503 = alloca { ptr, i64, i64 }
  %t504 = alloca i8
  store i8 0, ptr %t504
  %t506 = alloca { { ptr, i64, i64 }, i32 }
  %t507 = alloca i8
  store i8 0, ptr %t507
  %t509 = alloca { ptr, i64, i64 }
  %t510 = alloca i8
  store i8 0, ptr %t510
  %t513 = alloca { ptr, i64, i64 }
  %t514 = alloca i8
  store i8 0, ptr %t514
  %t529 = alloca { { ptr, i64, i64 }, i32 }
  %t530 = alloca i8
  store i8 0, ptr %t530
  %t532 = alloca { ptr, i64, i64 }
  %t533 = alloca i8
  store i8 0, ptr %t533
  %t535 = alloca { { ptr, i64, i64 }, i32 }
  %t536 = alloca i8
  store i8 0, ptr %t536
  %t538 = alloca { ptr, i64, i64 }
  %t539 = alloca i8
  store i8 0, ptr %t539
  %t542 = alloca { ptr, i64, i64 }
  %t543 = alloca i8
  store i8 0, ptr %t543
  %t556 = alloca { ptr, i64, i64 }
  %t557 = alloca i8
  store i8 0, ptr %t557
  %t560 = alloca i8
  %t587 = alloca { { ptr, i64, i64 }, i32 }
  %t588 = alloca i8
  store i8 0, ptr %t588
  %t590 = alloca { ptr, i64, i64 }
  %t591 = alloca i8
  store i8 0, ptr %t591
  %t594 = alloca { ptr, i64, i64 }
  %t595 = alloca i8
  store i8 0, ptr %t595
  %t606 = alloca { ptr, i64, i64 }
  %t607 = alloca i8
  store i8 0, ptr %t607
  %t610 = alloca i64
  %t611 = alloca i64
  %t612 = alloca i64
  %t613 = alloca i8
  %t614 = alloca i8
  %t626 = alloca { ptr, i64, i64 }
  %t629 = alloca { ptr, i64, i64 }
  %t630 = alloca i8
  store i8 0, ptr %t630
  %t631 = alloca i8
  %t644 = alloca i64
  %t645 = alloca i8
  %t647 = alloca i64
  %t650 = alloca i64
  %t677 = alloca { i32, i32 }
  %t709 = alloca { ptr, i64, i64 }
  %t710 = alloca i8
  store i8 0, ptr %t710
  %t729 = alloca { { ptr, i64, i64 }, i32 }
  %t730 = alloca i8
  store i8 0, ptr %t730
  %t732 = alloca { ptr, i64, i64 }
  %t733 = alloca i8
  store i8 0, ptr %t733
  %t735 = alloca { { ptr, i64, i64 }, i32 }
  %t736 = alloca i8
  store i8 0, ptr %t736
  %t738 = alloca { ptr, i64, i64 }
  %t739 = alloca i8
  store i8 0, ptr %t739
  %t742 = alloca { ptr, i64, i64 }
  %t743 = alloca i8
  store i8 0, ptr %t743
  %t756 = alloca { { ptr, i64, i64 }, i32 }
  %t757 = alloca i8
  store i8 0, ptr %t757
  %t759 = alloca { ptr, i64, i64 }
  %t760 = alloca i8
  store i8 0, ptr %t760
  %t762 = alloca { { ptr, i64, i64 }, i32 }
  %t763 = alloca i8
  store i8 0, ptr %t763
  %t765 = alloca { ptr, i64, i64 }
  %t766 = alloca i8
  store i8 0, ptr %t766
  %t769 = alloca { ptr, i64, i64 }
  %t770 = alloca i8
  store i8 0, ptr %t770
  %t783 = alloca { ptr, i64, i64 }
  %t784 = alloca i8
  store i8 0, ptr %t784
  %t787 = alloca i64
  %t791 = alloca i8
  %t811 = alloca { ptr, i64, i64 }
  %t812 = alloca i8
  store i8 0, ptr %t812
  %t819 = alloca { i32, i32 }
  %t834 = alloca { i32, i32 }
  %t860 = alloca { ptr, i64, i64 }
  %t861 = alloca i8
  store i8 0, ptr %t861
  %t875 = alloca { ptr, i64, i64 }
  %t876 = alloca i8
  store i8 0, ptr %t876
  %t879 = alloca i8
  %t899 = alloca { ptr, i64, i64 }
  %t900 = alloca i8
  store i8 0, ptr %t900
  %t916 = alloca i64
  %t917 = alloca i8
  %t919 = alloca i64
  %t941 = alloca i8
  %t987 = alloca i8
  %t1017 = alloca { { ptr, i64, i64 }, i32 }
  %t1018 = alloca i8
  store i8 0, ptr %t1018
  %t1020 = alloca { ptr, i64, i64 }
  %t1021 = alloca i8
  store i8 0, ptr %t1021
  %t1023 = alloca { { ptr, i64, i64 }, i32 }
  %t1024 = alloca i8
  store i8 0, ptr %t1024
  %t1026 = alloca { ptr, i64, i64 }
  %t1027 = alloca i8
  store i8 0, ptr %t1027
  %t1030 = alloca { ptr, i64, i64 }
  %t1031 = alloca i8
  store i8 0, ptr %t1031
  %t1044 = alloca { { ptr, i64, i64 }, i32 }
  %t1045 = alloca i8
  store i8 0, ptr %t1045
  %t1047 = alloca { ptr, i64, i64 }
  %t1048 = alloca i8
  store i8 0, ptr %t1048
  %t1050 = alloca { { ptr, i64, i64 }, i32 }
  %t1051 = alloca i8
  store i8 0, ptr %t1051
  %t1053 = alloca { ptr, i64, i64 }
  %t1054 = alloca i8
  store i8 0, ptr %t1054
  %t1057 = alloca { ptr, i64, i64 }
  %t1058 = alloca i8
  store i8 0, ptr %t1058
  %t1071 = alloca { ptr, i64, i64 }
  %t1072 = alloca i8
  store i8 0, ptr %t1072
  %t1083 = alloca { { ptr, i64, i64 }, i32 }
  %t1084 = alloca i8
  store i8 0, ptr %t1084
  %t1086 = alloca { ptr, i64, i64 }
  %t1087 = alloca i8
  store i8 0, ptr %t1087
  %t1089 = alloca { { ptr, i64, i64 }, i32 }
  %t1090 = alloca i8
  store i8 0, ptr %t1090
  %t1092 = alloca { ptr, i64, i64 }
  %t1093 = alloca i8
  store i8 0, ptr %t1093
  %t1096 = alloca { ptr, i64, i64 }
  %t1097 = alloca i8
  store i8 0, ptr %t1097
  %t1110 = alloca { ptr, i64, i64 }
  %t1111 = alloca i8
  store i8 0, ptr %t1111
  %t1120 = alloca { i32 }
  %t1134 = alloca { { ptr, i64, i64 }, i32 }
  %t1135 = alloca i8
  store i8 0, ptr %t1135
  %t1137 = alloca { ptr, i64, i64 }
  %t1138 = alloca i8
  store i8 0, ptr %t1138
  %t1140 = alloca { { ptr, i64, i64 }, i32 }
  %t1141 = alloca i8
  store i8 0, ptr %t1141
  %t1143 = alloca { ptr, i64, i64 }
  %t1144 = alloca i8
  store i8 0, ptr %t1144
  %t1147 = alloca { ptr, i64, i64 }
  %t1148 = alloca i8
  store i8 0, ptr %t1148
  %t1161 = alloca { ptr, i64, i64 }
  %t1162 = alloca i8
  store i8 0, ptr %t1162
  %t1171 = alloca { ptr, i64, i64 }
  %t1172 = alloca i8
  store i8 0, ptr %t1172
  store { ptr, i64 } %a0, ptr %t0
  store { ptr, i64 } %a1, ptr %t1
  store { ptr, i64 } %a2, ptr %t2
  store { ptr, i64, i64 } %a3, ptr %t3
  %t5 = load { ptr, i64 }, ptr %t1
  %t6 = extractvalue { ptr, i64 } %t5, 1
  %t7 = icmp ult i64 1, %t6
  br i1 %t7, label %idx.ok1, label %idx.oob0
idx.oob0:
  call void @npk_chain_reset(i32 8)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok1:
  %t8 = extractvalue { ptr, i64 } %t5, 0
  %t9 = getelementptr i64, ptr %t8, i64 1
  %t10 = load i64, ptr %t9
  %t11 = trunc i64 %t10 to i32
  store i32 %t11, ptr %t4
  %t13 = load { ptr, i64 }, ptr %t1
  %t14 = extractvalue { ptr, i64 } %t13, 1
  %t15 = icmp ult i64 2, %t14
  br i1 %t15, label %idx.ok3, label %idx.oob2
idx.oob2:
  call void @npk_chain_reset(i32 9)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok3:
  %t16 = extractvalue { ptr, i64 } %t13, 0
  %t17 = getelementptr i64, ptr %t16, i64 2
  %t18 = load i64, ptr %t17
  store i64 %t18, ptr %t12
  %t20 = load { ptr, i64 }, ptr %t1
  %t21 = extractvalue { ptr, i64 } %t20, 1
  %t22 = icmp ult i64 3, %t21
  br i1 %t22, label %idx.ok5, label %idx.oob4
idx.oob4:
  call void @npk_chain_reset(i32 10)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok5:
  %t23 = extractvalue { ptr, i64 } %t20, 0
  %t24 = getelementptr i64, ptr %t23, i64 3
  %t25 = load i64, ptr %t24
  store i64 %t25, ptr %t19
  %t27 = load { ptr, i64 }, ptr %t1
  %t28 = extractvalue { ptr, i64 } %t27, 1
  %t29 = icmp ult i64 4, %t28
  br i1 %t29, label %idx.ok7, label %idx.oob6
idx.oob6:
  call void @npk_chain_reset(i32 11)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok7:
  %t30 = extractvalue { ptr, i64 } %t27, 0
  %t31 = getelementptr i64, ptr %t30, i64 4
  %t32 = load i64, ptr %t31
  store i64 %t32, ptr %t26
  %t34 = load { ptr, i64 }, ptr %t1
  %t35 = extractvalue { ptr, i64 } %t34, 1
  %t36 = icmp ult i64 5, %t35
  br i1 %t36, label %idx.ok9, label %idx.oob8
idx.oob8:
  call void @npk_chain_reset(i32 12)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok9:
  %t37 = extractvalue { ptr, i64 } %t34, 0
  %t38 = getelementptr i64, ptr %t37, i64 5
  %t39 = load i64, ptr %t38
  store i64 %t39, ptr %t33
  %t41 = load i32, ptr %t4
  %t42 = insertvalue %"npk.png_common.Limits" zeroinitializer, i32 %t41, 0
  %t43 = load i64, ptr %t12
  %t44 = insertvalue %"npk.png_common.Limits" %t42, i64 %t43, 1
  store %"npk.png_common.Limits" %t44, ptr %t40
  %t46 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.109, 0
  %t47 = insertvalue { ptr, i64, i64 } %t46, i64 0, 1
  %t48 = insertvalue { ptr, i64, i64 } %t47, i64 0, 2
  store { ptr, i64, i64 } %t48, ptr %t45
  store i8 1, ptr %t49
  %t51 = load { ptr, i64 }, ptr %t0
  %t52 = load %"npk.png_common.Limits", ptr %t40
  %t53 = call { %"npk.png_chunks.PngHead", i32 } @"npk.png_chunks.chunks_open"({ ptr, i64 } %t51, %"npk.png_common.Limits" %t52)
  store { %"npk.png_chunks.PngHead", i32 } %t53, ptr %t50
  %t54 = load { %"npk.png_chunks.PngHead", i32 }, ptr %t50
  %t55 = extractvalue { %"npk.png_chunks.PngHead", i32 } %t54, 1
  %t56 = icmp ne i32 %t55, 0
  %t57 = zext i1 %t56 to i8
  %t58 = icmp ne i8 %t57, 0
  br i1 %t58, label %if.then10, label %if.done11
if.then10:
  %t59 = load { ptr, i64, i64 }, ptr %t45
  %t60 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.110, 0
  %t61 = insertvalue { ptr, i64, i64 } %t60, i64 8, 1
  %t62 = insertvalue { ptr, i64, i64 } %t61, i64 0, 2
  %t63 = load { %"npk.png_chunks.PngHead", i32 }, ptr %t50
  %t64 = extractvalue { %"npk.png_chunks.PngHead", i32 } %t63, 1
  %t65 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.error_name"(i32 %t64)
  store { { ptr, i64, i64 }, i32 } %t65, ptr %t66
  store i8 1, ptr %t67
  %t68 = extractvalue { { ptr, i64, i64 }, i32 } %t65, 0
  store { ptr, i64, i64 } %t68, ptr %t69
  store i8 1, ptr %t70
  %t71 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.nl"({ ptr, i64, i64 } %t62, { ptr, i64, i64 } %t68)
  store { { ptr, i64, i64 }, i32 } %t71, ptr %t72
  store i8 1, ptr %t73
  %t74 = extractvalue { { ptr, i64, i64 }, i32 } %t71, 0
  store { ptr, i64, i64 } %t74, ptr %t75
  store i8 1, ptr %t76
  %t77 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t59, { ptr, i64, i64 } %t74)
  %t78 = extractvalue { { ptr, i64, i64 }, i32 } %t77, 0
  store { ptr, i64, i64 } %t78, ptr %t79
  store i8 1, ptr %t80
  %t81 = load i8, ptr %t49
  %t82 = icmp ne i8 %t81, 0
  br i1 %t82, label %old.drop12, label %old.kept13
old.drop12:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept13
old.kept13:
  store { ptr, i64, i64 } %t78, ptr %t45
  store i8 1, ptr %t49
  %t83 = load i8, ptr %t76
  %t84 = icmp ne i8 %t83, 0
  br i1 %t84, label %tmp.drop14, label %tmp.done15
tmp.drop14:
  call void @"npk.drop.3"(ptr %t75)
  store i8 0, ptr %t76
  br label %tmp.done15
tmp.done15:
  %t85 = load i8, ptr %t70
  %t86 = icmp ne i8 %t85, 0
  br i1 %t86, label %tmp.drop16, label %tmp.done17
tmp.drop16:
  call void @"npk.drop.3"(ptr %t69)
  store i8 0, ptr %t70
  br label %tmp.done17
tmp.done17:
  %t87 = load { ptr, i64, i64 }, ptr %t45
  %t88 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.111, 0
  %t89 = insertvalue { ptr, i64, i64 } %t88, i64 1, 1
  %t90 = insertvalue { ptr, i64, i64 } %t89, i64 0, 2
  %t91 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t87, { ptr, i64, i64 } %t90)
  %t92 = extractvalue { { ptr, i64, i64 }, i32 } %t91, 0
  store { ptr, i64, i64 } %t92, ptr %t93
  store i8 1, ptr %t94
  %t95 = load i8, ptr %t49
  %t96 = icmp ne i8 %t95, 0
  br i1 %t96, label %old.drop18, label %old.kept19
old.drop18:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept19
old.kept19:
  store { ptr, i64, i64 } %t92, ptr %t45
  store i8 1, ptr %t49
  %t97 = load { ptr, i64, i64 }, ptr %t3
  %t98 = load { ptr, i64, i64 }, ptr %t45
  %t99 = call { i32, i32 } @"npk.seam_chunks.write_report"({ ptr, i64, i64 } %t97, { ptr, i64, i64 } %t98)
  %t100 = extractvalue { i32, i32 } %t99, 0
  %t101 = insertvalue { i32, i32 } zeroinitializer, i32 %t100, 0
  %t102 = insertvalue { i32, i32 } %t101, i32 0, 1
  %t103 = load i8, ptr %t49
  %t104 = icmp ne i8 %t103, 0
  br i1 %t104, label %drop.go20, label %drop.done21
drop.go20:
  call void @"npk.drop.3"(ptr %t45)
  br label %drop.done21
drop.done21:
  ret { i32, i32 } %t102
if.done11:
  %t106 = load { %"npk.png_chunks.PngHead", i32 }, ptr %t50
  %t107 = extractvalue { %"npk.png_chunks.PngHead", i32 } %t106, 0
  store %"npk.png_chunks.PngHead" %t107, ptr %t105
  %t108 = load { ptr, i64, i64 }, ptr %t45
  %t109 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.112, 0
  %t110 = insertvalue { ptr, i64, i64 } %t109, i64 8, 1
  %t111 = insertvalue { ptr, i64, i64 } %t110, i64 0, 2
  %t112 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t108, { ptr, i64, i64 } %t111)
  %t113 = extractvalue { { ptr, i64, i64 }, i32 } %t112, 0
  store { ptr, i64, i64 } %t113, ptr %t114
  store i8 1, ptr %t115
  %t116 = load i8, ptr %t49
  %t117 = icmp ne i8 %t116, 0
  br i1 %t117, label %old.drop22, label %old.kept23
old.drop22:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept23
old.kept23:
  store { ptr, i64, i64 } %t113, ptr %t45
  store i8 1, ptr %t49
  %t119 = call { %"npk.png_chunks.Ihdr", i32 } @"npk.png_chunks.head_ihdr"(ptr %t105)
  %t120 = extractvalue { %"npk.png_chunks.Ihdr", i32 } %t119, 0
  store %"npk.png_chunks.Ihdr" %t120, ptr %t118
  %t121 = load { ptr, i64, i64 }, ptr %t45
  %t122 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.113, 0
  %t123 = insertvalue { ptr, i64, i64 } %t122, i64 4, 1
  %t124 = insertvalue { ptr, i64, i64 } %t123, i64 0, 2
  %t125 = load %"npk.png_chunks.Ihdr", ptr %t118
  %t126 = extractvalue %"npk.png_chunks.Ihdr" %t125, 0
  %t127 = sext i32 %t126 to i64
  %t128 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.num"(i64 %t127)
  store { { ptr, i64, i64 }, i32 } %t128, ptr %t129
  store i8 1, ptr %t130
  %t131 = extractvalue { { ptr, i64, i64 }, i32 } %t128, 0
  store { ptr, i64, i64 } %t131, ptr %t132
  store i8 1, ptr %t133
  %t134 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.nl"({ ptr, i64, i64 } %t124, { ptr, i64, i64 } %t131)
  store { { ptr, i64, i64 }, i32 } %t134, ptr %t135
  store i8 1, ptr %t136
  %t137 = extractvalue { { ptr, i64, i64 }, i32 } %t134, 0
  store { ptr, i64, i64 } %t137, ptr %t138
  store i8 1, ptr %t139
  %t140 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t121, { ptr, i64, i64 } %t137)
  %t141 = extractvalue { { ptr, i64, i64 }, i32 } %t140, 0
  store { ptr, i64, i64 } %t141, ptr %t142
  store i8 1, ptr %t143
  %t144 = load i8, ptr %t49
  %t145 = icmp ne i8 %t144, 0
  br i1 %t145, label %old.drop24, label %old.kept25
old.drop24:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept25
old.kept25:
  store { ptr, i64, i64 } %t141, ptr %t45
  store i8 1, ptr %t49
  %t146 = load i8, ptr %t139
  %t147 = icmp ne i8 %t146, 0
  br i1 %t147, label %tmp.drop26, label %tmp.done27
tmp.drop26:
  call void @"npk.drop.3"(ptr %t138)
  store i8 0, ptr %t139
  br label %tmp.done27
tmp.done27:
  %t148 = load i8, ptr %t133
  %t149 = icmp ne i8 %t148, 0
  br i1 %t149, label %tmp.drop28, label %tmp.done29
tmp.drop28:
  call void @"npk.drop.3"(ptr %t132)
  store i8 0, ptr %t133
  br label %tmp.done29
tmp.done29:
  %t150 = load { ptr, i64, i64 }, ptr %t45
  %t151 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.114, 0
  %t152 = insertvalue { ptr, i64, i64 } %t151, i64 0, 1
  %t153 = insertvalue { ptr, i64, i64 } %t152, i64 0, 2
  %t154 = load %"npk.png_chunks.Ihdr", ptr %t118
  %t155 = extractvalue %"npk.png_chunks.Ihdr" %t154, 1
  %t156 = sext i32 %t155 to i64
  %t157 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.num"(i64 %t156)
  store { { ptr, i64, i64 }, i32 } %t157, ptr %t158
  store i8 1, ptr %t159
  %t160 = extractvalue { { ptr, i64, i64 }, i32 } %t157, 0
  store { ptr, i64, i64 } %t160, ptr %t161
  store i8 1, ptr %t162
  %t163 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.nl"({ ptr, i64, i64 } %t153, { ptr, i64, i64 } %t160)
  store { { ptr, i64, i64 }, i32 } %t163, ptr %t164
  store i8 1, ptr %t165
  %t166 = extractvalue { { ptr, i64, i64 }, i32 } %t163, 0
  store { ptr, i64, i64 } %t166, ptr %t167
  store i8 1, ptr %t168
  %t169 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t150, { ptr, i64, i64 } %t166)
  %t170 = extractvalue { { ptr, i64, i64 }, i32 } %t169, 0
  store { ptr, i64, i64 } %t170, ptr %t171
  store i8 1, ptr %t172
  %t173 = load i8, ptr %t49
  %t174 = icmp ne i8 %t173, 0
  br i1 %t174, label %old.drop30, label %old.kept31
old.drop30:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept31
old.kept31:
  store { ptr, i64, i64 } %t170, ptr %t45
  store i8 1, ptr %t49
  %t175 = load i8, ptr %t168
  %t176 = icmp ne i8 %t175, 0
  br i1 %t176, label %tmp.drop32, label %tmp.done33
tmp.drop32:
  call void @"npk.drop.3"(ptr %t167)
  store i8 0, ptr %t168
  br label %tmp.done33
tmp.done33:
  %t177 = load i8, ptr %t162
  %t178 = icmp ne i8 %t177, 0
  br i1 %t178, label %tmp.drop34, label %tmp.done35
tmp.drop34:
  call void @"npk.drop.3"(ptr %t161)
  store i8 0, ptr %t162
  br label %tmp.done35
tmp.done35:
  %t179 = load { ptr, i64, i64 }, ptr %t45
  %t180 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.115, 0
  %t181 = insertvalue { ptr, i64, i64 } %t180, i64 0, 1
  %t182 = insertvalue { ptr, i64, i64 } %t181, i64 0, 2
  %t183 = load %"npk.png_chunks.Ihdr", ptr %t118
  %t184 = extractvalue %"npk.png_chunks.Ihdr" %t183, 2
  %t185 = sext i32 %t184 to i64
  %t186 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.num"(i64 %t185)
  store { { ptr, i64, i64 }, i32 } %t186, ptr %t187
  store i8 1, ptr %t188
  %t189 = extractvalue { { ptr, i64, i64 }, i32 } %t186, 0
  store { ptr, i64, i64 } %t189, ptr %t190
  store i8 1, ptr %t191
  %t192 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.nl"({ ptr, i64, i64 } %t182, { ptr, i64, i64 } %t189)
  store { { ptr, i64, i64 }, i32 } %t192, ptr %t193
  store i8 1, ptr %t194
  %t195 = extractvalue { { ptr, i64, i64 }, i32 } %t192, 0
  store { ptr, i64, i64 } %t195, ptr %t196
  store i8 1, ptr %t197
  %t198 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t179, { ptr, i64, i64 } %t195)
  %t199 = extractvalue { { ptr, i64, i64 }, i32 } %t198, 0
  store { ptr, i64, i64 } %t199, ptr %t200
  store i8 1, ptr %t201
  %t202 = load i8, ptr %t49
  %t203 = icmp ne i8 %t202, 0
  br i1 %t203, label %old.drop36, label %old.kept37
old.drop36:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept37
old.kept37:
  store { ptr, i64, i64 } %t199, ptr %t45
  store i8 1, ptr %t49
  %t204 = load i8, ptr %t197
  %t205 = icmp ne i8 %t204, 0
  br i1 %t205, label %tmp.drop38, label %tmp.done39
tmp.drop38:
  call void @"npk.drop.3"(ptr %t196)
  store i8 0, ptr %t197
  br label %tmp.done39
tmp.done39:
  %t206 = load i8, ptr %t191
  %t207 = icmp ne i8 %t206, 0
  br i1 %t207, label %tmp.drop40, label %tmp.done41
tmp.drop40:
  call void @"npk.drop.3"(ptr %t190)
  store i8 0, ptr %t191
  br label %tmp.done41
tmp.done41:
  %t208 = load { ptr, i64, i64 }, ptr %t45
  %t209 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.116, 0
  %t210 = insertvalue { ptr, i64, i64 } %t209, i64 0, 1
  %t211 = insertvalue { ptr, i64, i64 } %t210, i64 0, 2
  %t212 = load %"npk.png_chunks.Ihdr", ptr %t118
  %t213 = extractvalue %"npk.png_chunks.Ihdr" %t212, 3
  %t214 = sext i32 %t213 to i64
  %t215 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.num"(i64 %t214)
  store { { ptr, i64, i64 }, i32 } %t215, ptr %t216
  store i8 1, ptr %t217
  %t218 = extractvalue { { ptr, i64, i64 }, i32 } %t215, 0
  store { ptr, i64, i64 } %t218, ptr %t219
  store i8 1, ptr %t220
  %t221 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.nl"({ ptr, i64, i64 } %t211, { ptr, i64, i64 } %t218)
  store { { ptr, i64, i64 }, i32 } %t221, ptr %t222
  store i8 1, ptr %t223
  %t224 = extractvalue { { ptr, i64, i64 }, i32 } %t221, 0
  store { ptr, i64, i64 } %t224, ptr %t225
  store i8 1, ptr %t226
  %t227 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t208, { ptr, i64, i64 } %t224)
  %t228 = extractvalue { { ptr, i64, i64 }, i32 } %t227, 0
  store { ptr, i64, i64 } %t228, ptr %t229
  store i8 1, ptr %t230
  %t231 = load i8, ptr %t49
  %t232 = icmp ne i8 %t231, 0
  br i1 %t232, label %old.drop42, label %old.kept43
old.drop42:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept43
old.kept43:
  store { ptr, i64, i64 } %t228, ptr %t45
  store i8 1, ptr %t49
  %t233 = load i8, ptr %t226
  %t234 = icmp ne i8 %t233, 0
  br i1 %t234, label %tmp.drop44, label %tmp.done45
tmp.drop44:
  call void @"npk.drop.3"(ptr %t225)
  store i8 0, ptr %t226
  br label %tmp.done45
tmp.done45:
  %t235 = load i8, ptr %t220
  %t236 = icmp ne i8 %t235, 0
  br i1 %t236, label %tmp.drop46, label %tmp.done47
tmp.drop46:
  call void @"npk.drop.3"(ptr %t219)
  store i8 0, ptr %t220
  br label %tmp.done47
tmp.done47:
  %t237 = load { ptr, i64, i64 }, ptr %t45
  %t238 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.117, 0
  %t239 = insertvalue { ptr, i64, i64 } %t238, i64 0, 1
  %t240 = insertvalue { ptr, i64, i64 } %t239, i64 0, 2
  %t241 = load %"npk.png_chunks.Ihdr", ptr %t118
  %t242 = extractvalue %"npk.png_chunks.Ihdr" %t241, 4
  %t243 = sext i32 %t242 to i64
  %t244 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.num"(i64 %t243)
  store { { ptr, i64, i64 }, i32 } %t244, ptr %t245
  store i8 1, ptr %t246
  %t247 = extractvalue { { ptr, i64, i64 }, i32 } %t244, 0
  store { ptr, i64, i64 } %t247, ptr %t248
  store i8 1, ptr %t249
  %t250 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.nl"({ ptr, i64, i64 } %t240, { ptr, i64, i64 } %t247)
  store { { ptr, i64, i64 }, i32 } %t250, ptr %t251
  store i8 1, ptr %t252
  %t253 = extractvalue { { ptr, i64, i64 }, i32 } %t250, 0
  store { ptr, i64, i64 } %t253, ptr %t254
  store i8 1, ptr %t255
  %t256 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t237, { ptr, i64, i64 } %t253)
  %t257 = extractvalue { { ptr, i64, i64 }, i32 } %t256, 0
  store { ptr, i64, i64 } %t257, ptr %t258
  store i8 1, ptr %t259
  %t260 = load i8, ptr %t49
  %t261 = icmp ne i8 %t260, 0
  br i1 %t261, label %old.drop48, label %old.kept49
old.drop48:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept49
old.kept49:
  store { ptr, i64, i64 } %t257, ptr %t45
  store i8 1, ptr %t49
  %t262 = load i8, ptr %t255
  %t263 = icmp ne i8 %t262, 0
  br i1 %t263, label %tmp.drop50, label %tmp.done51
tmp.drop50:
  call void @"npk.drop.3"(ptr %t254)
  store i8 0, ptr %t255
  br label %tmp.done51
tmp.done51:
  %t264 = load i8, ptr %t249
  %t265 = icmp ne i8 %t264, 0
  br i1 %t265, label %tmp.drop52, label %tmp.done53
tmp.drop52:
  call void @"npk.drop.3"(ptr %t248)
  store i8 0, ptr %t249
  br label %tmp.done53
tmp.done53:
  %t266 = load { ptr, i64, i64 }, ptr %t45
  %t267 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.118, 0
  %t268 = insertvalue { ptr, i64, i64 } %t267, i64 1, 1
  %t269 = insertvalue { ptr, i64, i64 } %t268, i64 0, 2
  %t270 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t266, { ptr, i64, i64 } %t269)
  %t271 = extractvalue { { ptr, i64, i64 }, i32 } %t270, 0
  store { ptr, i64, i64 } %t271, ptr %t272
  store i8 1, ptr %t273
  %t274 = load i8, ptr %t49
  %t275 = icmp ne i8 %t274, 0
  br i1 %t275, label %old.drop54, label %old.kept55
old.drop54:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept55
old.kept55:
  store { ptr, i64, i64 } %t271, ptr %t45
  store i8 1, ptr %t49
  %t277 = call { %"npk.png_chunks.Plte", i32 } @"npk.png_chunks.head_plte"(ptr %t105)
  %t278 = extractvalue { %"npk.png_chunks.Plte", i32 } %t277, 0
  store %"npk.png_chunks.Plte" %t278, ptr %t276
  %t279 = load { ptr, i64, i64 }, ptr %t45
  %t280 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.119, 0
  %t281 = insertvalue { ptr, i64, i64 } %t280, i64 4, 1
  %t282 = insertvalue { ptr, i64, i64 } %t281, i64 0, 2
  %t283 = load %"npk.png_chunks.Plte", ptr %t276
  %t284 = extractvalue %"npk.png_chunks.Plte" %t283, 0
  %t285 = sext i32 %t284 to i64
  %t286 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.num"(i64 %t285)
  store { { ptr, i64, i64 }, i32 } %t286, ptr %t287
  store i8 1, ptr %t288
  %t289 = extractvalue { { ptr, i64, i64 }, i32 } %t286, 0
  store { ptr, i64, i64 } %t289, ptr %t290
  store i8 1, ptr %t291
  %t292 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.nl"({ ptr, i64, i64 } %t282, { ptr, i64, i64 } %t289)
  store { { ptr, i64, i64 }, i32 } %t292, ptr %t293
  store i8 1, ptr %t294
  %t295 = extractvalue { { ptr, i64, i64 }, i32 } %t292, 0
  store { ptr, i64, i64 } %t295, ptr %t296
  store i8 1, ptr %t297
  %t298 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t279, { ptr, i64, i64 } %t295)
  %t299 = extractvalue { { ptr, i64, i64 }, i32 } %t298, 0
  store { ptr, i64, i64 } %t299, ptr %t300
  store i8 1, ptr %t301
  %t302 = load i8, ptr %t49
  %t303 = icmp ne i8 %t302, 0
  br i1 %t303, label %old.drop56, label %old.kept57
old.drop56:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept57
old.kept57:
  store { ptr, i64, i64 } %t299, ptr %t45
  store i8 1, ptr %t49
  %t304 = load i8, ptr %t297
  %t305 = icmp ne i8 %t304, 0
  br i1 %t305, label %tmp.drop58, label %tmp.done59
tmp.drop58:
  call void @"npk.drop.3"(ptr %t296)
  store i8 0, ptr %t297
  br label %tmp.done59
tmp.done59:
  %t306 = load i8, ptr %t291
  %t307 = icmp ne i8 %t306, 0
  br i1 %t307, label %tmp.drop60, label %tmp.done61
tmp.drop60:
  call void @"npk.drop.3"(ptr %t290)
  store i8 0, ptr %t291
  br label %tmp.done61
tmp.done61:
  %t308 = load { ptr, i64, i64 }, ptr %t45
  %t309 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.120, 0
  %t310 = insertvalue { ptr, i64, i64 } %t309, i64 2, 1
  %t311 = insertvalue { ptr, i64, i64 } %t310, i64 0, 2
  %t312 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t308, { ptr, i64, i64 } %t311)
  %t313 = extractvalue { { ptr, i64, i64 }, i32 } %t312, 0
  store { ptr, i64, i64 } %t313, ptr %t314
  store i8 1, ptr %t315
  %t316 = load i8, ptr %t49
  %t317 = icmp ne i8 %t316, 0
  br i1 %t317, label %old.drop62, label %old.kept63
old.drop62:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept63
old.kept63:
  store { ptr, i64, i64 } %t313, ptr %t45
  store i8 1, ptr %t49
  %t319 = load %"npk.png_chunks.Plte", ptr %t276
  %t320 = extractvalue %"npk.png_chunks.Plte" %t319, 0
  %t321 = icmp sge i32 %t320, 0
  %t322 = zext i1 %t321 to i8
  %t323 = icmp ne i8 %t322, 0
  store i8 0, ptr %t318
  br i1 %t323, label %sc.rhs66, label %sc.done67
sc.rhs66:
  %t324 = load %"npk.png_chunks.Plte", ptr %t276
  %t325 = extractvalue %"npk.png_chunks.Plte" %t324, 0
  %t326 = icmp sle i32 %t325, 256
  %t327 = zext i1 %t326 to i8
  %t328 = icmp ne i8 %t327, 0
  %t329 = zext i1 %t328 to i8
  store i8 %t329, ptr %t318
  br label %sc.done67
sc.done67:
  %t330 = load i8, ptr %t318
  %t331 = icmp ne i8 %t330, 0
  br i1 %t331, label %if.then64, label %if.done65
if.then64:
  %t332 = load { ptr, i64, i64 }, ptr %t45
  %t333 = getelementptr %"npk.png_chunks.Plte", ptr %t276, i32 0, i32 1
  %t334 = icmp ule i64 0, 768
  %t335 = icmp ule i64 768, 768
  %t336 = and i1 %t334, %t335
  br i1 %t336, label %rng.ok69, label %rng.oob68
rng.oob68:
  call void @npk_chain_reset(i32 13)
  call void @npk_trap(i32 -4099)
  unreachable
rng.ok69:
  %t337 = getelementptr i8, ptr %t333, i64 0
  %t338 = sub i64 768, 0
  %t339 = insertvalue { ptr, i64 } zeroinitializer, ptr %t337, 0
  %t340 = insertvalue { ptr, i64 } %t339, i64 %t338, 1
  %t341 = load %"npk.png_chunks.Plte", ptr %t276
  %t342 = extractvalue %"npk.png_chunks.Plte" %t341, 0
  %t343 = sext i32 %t342 to i64
  %t344 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %t343, i64 3)
  %t345 = extractvalue { i64, i1 } %t344, 0
  %t346 = extractvalue { i64, i1 } %t344, 1
  br i1 %t346, label %ovf.trap70, label %ovf.ok71
ovf.trap70:
  call void @npk_chain_reset(i32 13)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok71:
  %t347 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.list_str"({ ptr, i64 } %t340, i64 %t345)
  store { { ptr, i64, i64 }, i32 } %t347, ptr %t348
  store i8 1, ptr %t349
  %t350 = extractvalue { { ptr, i64, i64 }, i32 } %t347, 0
  store { ptr, i64, i64 } %t350, ptr %t351
  store i8 1, ptr %t352
  %t353 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t332, { ptr, i64, i64 } %t350)
  %t354 = extractvalue { { ptr, i64, i64 }, i32 } %t353, 0
  store { ptr, i64, i64 } %t354, ptr %t355
  store i8 1, ptr %t356
  %t357 = load i8, ptr %t49
  %t358 = icmp ne i8 %t357, 0
  br i1 %t358, label %old.drop72, label %old.kept73
old.drop72:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept73
old.kept73:
  store { ptr, i64, i64 } %t354, ptr %t45
  store i8 1, ptr %t49
  %t359 = load i8, ptr %t352
  %t360 = icmp ne i8 %t359, 0
  br i1 %t360, label %tmp.drop74, label %tmp.done75
tmp.drop74:
  call void @"npk.drop.3"(ptr %t351)
  store i8 0, ptr %t352
  br label %tmp.done75
tmp.done75:
  br label %if.done65
if.done65:
  %t361 = load { ptr, i64, i64 }, ptr %t45
  %t362 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.121, 0
  %t363 = insertvalue { ptr, i64, i64 } %t362, i64 1, 1
  %t364 = insertvalue { ptr, i64, i64 } %t363, i64 0, 2
  %t365 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t361, { ptr, i64, i64 } %t364)
  %t366 = extractvalue { { ptr, i64, i64 }, i32 } %t365, 0
  store { ptr, i64, i64 } %t366, ptr %t367
  store i8 1, ptr %t368
  %t369 = load i8, ptr %t49
  %t370 = icmp ne i8 %t369, 0
  br i1 %t370, label %old.drop76, label %old.kept77
old.drop76:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept77
old.kept77:
  store { ptr, i64, i64 } %t366, ptr %t45
  store i8 1, ptr %t49
  %t372 = call { %"npk.png_chunks.Trns", i32 } @"npk.png_chunks.head_trns"(ptr %t105)
  %t373 = extractvalue { %"npk.png_chunks.Trns", i32 } %t372, 0
  store %"npk.png_chunks.Trns" %t373, ptr %t371
  store i64 0, ptr %t374
  %t375 = load %"npk.png_chunks.Trns", ptr %t371
  %t376 = extractvalue %"npk.png_chunks.Trns" %t375, 0
  %t377 = icmp ne i8 %t376, 0
  br i1 %t377, label %if.then78, label %if.done79
if.then78:
  store i64 1, ptr %t374
  br label %if.done79
if.done79:
  %t378 = load { ptr, i64, i64 }, ptr %t45
  %t379 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.122, 0
  %t380 = insertvalue { ptr, i64, i64 } %t379, i64 4, 1
  %t381 = insertvalue { ptr, i64, i64 } %t380, i64 0, 2
  %t382 = load i64, ptr %t374
  %t383 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.num"(i64 %t382)
  store { { ptr, i64, i64 }, i32 } %t383, ptr %t384
  store i8 1, ptr %t385
  %t386 = extractvalue { { ptr, i64, i64 }, i32 } %t383, 0
  store { ptr, i64, i64 } %t386, ptr %t387
  store i8 1, ptr %t388
  %t389 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.nl"({ ptr, i64, i64 } %t381, { ptr, i64, i64 } %t386)
  store { { ptr, i64, i64 }, i32 } %t389, ptr %t390
  store i8 1, ptr %t391
  %t392 = extractvalue { { ptr, i64, i64 }, i32 } %t389, 0
  store { ptr, i64, i64 } %t392, ptr %t393
  store i8 1, ptr %t394
  %t395 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t378, { ptr, i64, i64 } %t392)
  %t396 = extractvalue { { ptr, i64, i64 }, i32 } %t395, 0
  store { ptr, i64, i64 } %t396, ptr %t397
  store i8 1, ptr %t398
  %t399 = load i8, ptr %t49
  %t400 = icmp ne i8 %t399, 0
  br i1 %t400, label %old.drop80, label %old.kept81
old.drop80:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept81
old.kept81:
  store { ptr, i64, i64 } %t396, ptr %t45
  store i8 1, ptr %t49
  %t401 = load i8, ptr %t394
  %t402 = icmp ne i8 %t401, 0
  br i1 %t402, label %tmp.drop82, label %tmp.done83
tmp.drop82:
  call void @"npk.drop.3"(ptr %t393)
  store i8 0, ptr %t394
  br label %tmp.done83
tmp.done83:
  %t403 = load i8, ptr %t388
  %t404 = icmp ne i8 %t403, 0
  br i1 %t404, label %tmp.drop84, label %tmp.done85
tmp.drop84:
  call void @"npk.drop.3"(ptr %t387)
  store i8 0, ptr %t388
  br label %tmp.done85
tmp.done85:
  %t405 = load { ptr, i64, i64 }, ptr %t45
  %t406 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.123, 0
  %t407 = insertvalue { ptr, i64, i64 } %t406, i64 0, 1
  %t408 = insertvalue { ptr, i64, i64 } %t407, i64 0, 2
  %t409 = load %"npk.png_chunks.Trns", ptr %t371
  %t410 = extractvalue %"npk.png_chunks.Trns" %t409, 1
  %t411 = zext i16 %t410 to i64
  %t412 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.num"(i64 %t411)
  store { { ptr, i64, i64 }, i32 } %t412, ptr %t413
  store i8 1, ptr %t414
  %t415 = extractvalue { { ptr, i64, i64 }, i32 } %t412, 0
  store { ptr, i64, i64 } %t415, ptr %t416
  store i8 1, ptr %t417
  %t418 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.nl"({ ptr, i64, i64 } %t408, { ptr, i64, i64 } %t415)
  store { { ptr, i64, i64 }, i32 } %t418, ptr %t419
  store i8 1, ptr %t420
  %t421 = extractvalue { { ptr, i64, i64 }, i32 } %t418, 0
  store { ptr, i64, i64 } %t421, ptr %t422
  store i8 1, ptr %t423
  %t424 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t405, { ptr, i64, i64 } %t421)
  %t425 = extractvalue { { ptr, i64, i64 }, i32 } %t424, 0
  store { ptr, i64, i64 } %t425, ptr %t426
  store i8 1, ptr %t427
  %t428 = load i8, ptr %t49
  %t429 = icmp ne i8 %t428, 0
  br i1 %t429, label %old.drop86, label %old.kept87
old.drop86:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept87
old.kept87:
  store { ptr, i64, i64 } %t425, ptr %t45
  store i8 1, ptr %t49
  %t430 = load i8, ptr %t423
  %t431 = icmp ne i8 %t430, 0
  br i1 %t431, label %tmp.drop88, label %tmp.done89
tmp.drop88:
  call void @"npk.drop.3"(ptr %t422)
  store i8 0, ptr %t423
  br label %tmp.done89
tmp.done89:
  %t432 = load i8, ptr %t417
  %t433 = icmp ne i8 %t432, 0
  br i1 %t433, label %tmp.drop90, label %tmp.done91
tmp.drop90:
  call void @"npk.drop.3"(ptr %t416)
  store i8 0, ptr %t417
  br label %tmp.done91
tmp.done91:
  %t434 = load { ptr, i64, i64 }, ptr %t45
  %t435 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.124, 0
  %t436 = insertvalue { ptr, i64, i64 } %t435, i64 0, 1
  %t437 = insertvalue { ptr, i64, i64 } %t436, i64 0, 2
  %t438 = load %"npk.png_chunks.Trns", ptr %t371
  %t439 = extractvalue %"npk.png_chunks.Trns" %t438, 2
  %t440 = zext i16 %t439 to i64
  %t441 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.num"(i64 %t440)
  store { { ptr, i64, i64 }, i32 } %t441, ptr %t442
  store i8 1, ptr %t443
  %t444 = extractvalue { { ptr, i64, i64 }, i32 } %t441, 0
  store { ptr, i64, i64 } %t444, ptr %t445
  store i8 1, ptr %t446
  %t447 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.nl"({ ptr, i64, i64 } %t437, { ptr, i64, i64 } %t444)
  store { { ptr, i64, i64 }, i32 } %t447, ptr %t448
  store i8 1, ptr %t449
  %t450 = extractvalue { { ptr, i64, i64 }, i32 } %t447, 0
  store { ptr, i64, i64 } %t450, ptr %t451
  store i8 1, ptr %t452
  %t453 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t434, { ptr, i64, i64 } %t450)
  %t454 = extractvalue { { ptr, i64, i64 }, i32 } %t453, 0
  store { ptr, i64, i64 } %t454, ptr %t455
  store i8 1, ptr %t456
  %t457 = load i8, ptr %t49
  %t458 = icmp ne i8 %t457, 0
  br i1 %t458, label %old.drop92, label %old.kept93
old.drop92:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept93
old.kept93:
  store { ptr, i64, i64 } %t454, ptr %t45
  store i8 1, ptr %t49
  %t459 = load i8, ptr %t452
  %t460 = icmp ne i8 %t459, 0
  br i1 %t460, label %tmp.drop94, label %tmp.done95
tmp.drop94:
  call void @"npk.drop.3"(ptr %t451)
  store i8 0, ptr %t452
  br label %tmp.done95
tmp.done95:
  %t461 = load i8, ptr %t446
  %t462 = icmp ne i8 %t461, 0
  br i1 %t462, label %tmp.drop96, label %tmp.done97
tmp.drop96:
  call void @"npk.drop.3"(ptr %t445)
  store i8 0, ptr %t446
  br label %tmp.done97
tmp.done97:
  %t463 = load { ptr, i64, i64 }, ptr %t45
  %t464 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.125, 0
  %t465 = insertvalue { ptr, i64, i64 } %t464, i64 0, 1
  %t466 = insertvalue { ptr, i64, i64 } %t465, i64 0, 2
  %t467 = load %"npk.png_chunks.Trns", ptr %t371
  %t468 = extractvalue %"npk.png_chunks.Trns" %t467, 3
  %t469 = zext i16 %t468 to i64
  %t470 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.num"(i64 %t469)
  store { { ptr, i64, i64 }, i32 } %t470, ptr %t471
  store i8 1, ptr %t472
  %t473 = extractvalue { { ptr, i64, i64 }, i32 } %t470, 0
  store { ptr, i64, i64 } %t473, ptr %t474
  store i8 1, ptr %t475
  %t476 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.nl"({ ptr, i64, i64 } %t466, { ptr, i64, i64 } %t473)
  store { { ptr, i64, i64 }, i32 } %t476, ptr %t477
  store i8 1, ptr %t478
  %t479 = extractvalue { { ptr, i64, i64 }, i32 } %t476, 0
  store { ptr, i64, i64 } %t479, ptr %t480
  store i8 1, ptr %t481
  %t482 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t463, { ptr, i64, i64 } %t479)
  %t483 = extractvalue { { ptr, i64, i64 }, i32 } %t482, 0
  store { ptr, i64, i64 } %t483, ptr %t484
  store i8 1, ptr %t485
  %t486 = load i8, ptr %t49
  %t487 = icmp ne i8 %t486, 0
  br i1 %t487, label %old.drop98, label %old.kept99
old.drop98:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept99
old.kept99:
  store { ptr, i64, i64 } %t483, ptr %t45
  store i8 1, ptr %t49
  %t488 = load i8, ptr %t481
  %t489 = icmp ne i8 %t488, 0
  br i1 %t489, label %tmp.drop100, label %tmp.done101
tmp.drop100:
  call void @"npk.drop.3"(ptr %t480)
  store i8 0, ptr %t481
  br label %tmp.done101
tmp.done101:
  %t490 = load i8, ptr %t475
  %t491 = icmp ne i8 %t490, 0
  br i1 %t491, label %tmp.drop102, label %tmp.done103
tmp.drop102:
  call void @"npk.drop.3"(ptr %t474)
  store i8 0, ptr %t475
  br label %tmp.done103
tmp.done103:
  %t492 = load { ptr, i64, i64 }, ptr %t45
  %t493 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.126, 0
  %t494 = insertvalue { ptr, i64, i64 } %t493, i64 0, 1
  %t495 = insertvalue { ptr, i64, i64 } %t494, i64 0, 2
  %t496 = load %"npk.png_chunks.Trns", ptr %t371
  %t497 = extractvalue %"npk.png_chunks.Trns" %t496, 4
  %t498 = zext i16 %t497 to i64
  %t499 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.num"(i64 %t498)
  store { { ptr, i64, i64 }, i32 } %t499, ptr %t500
  store i8 1, ptr %t501
  %t502 = extractvalue { { ptr, i64, i64 }, i32 } %t499, 0
  store { ptr, i64, i64 } %t502, ptr %t503
  store i8 1, ptr %t504
  %t505 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.nl"({ ptr, i64, i64 } %t495, { ptr, i64, i64 } %t502)
  store { { ptr, i64, i64 }, i32 } %t505, ptr %t506
  store i8 1, ptr %t507
  %t508 = extractvalue { { ptr, i64, i64 }, i32 } %t505, 0
  store { ptr, i64, i64 } %t508, ptr %t509
  store i8 1, ptr %t510
  %t511 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t492, { ptr, i64, i64 } %t508)
  %t512 = extractvalue { { ptr, i64, i64 }, i32 } %t511, 0
  store { ptr, i64, i64 } %t512, ptr %t513
  store i8 1, ptr %t514
  %t515 = load i8, ptr %t49
  %t516 = icmp ne i8 %t515, 0
  br i1 %t516, label %old.drop104, label %old.kept105
old.drop104:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept105
old.kept105:
  store { ptr, i64, i64 } %t512, ptr %t45
  store i8 1, ptr %t49
  %t517 = load i8, ptr %t510
  %t518 = icmp ne i8 %t517, 0
  br i1 %t518, label %tmp.drop106, label %tmp.done107
tmp.drop106:
  call void @"npk.drop.3"(ptr %t509)
  store i8 0, ptr %t510
  br label %tmp.done107
tmp.done107:
  %t519 = load i8, ptr %t504
  %t520 = icmp ne i8 %t519, 0
  br i1 %t520, label %tmp.drop108, label %tmp.done109
tmp.drop108:
  call void @"npk.drop.3"(ptr %t503)
  store i8 0, ptr %t504
  br label %tmp.done109
tmp.done109:
  %t521 = load { ptr, i64, i64 }, ptr %t45
  %t522 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.127, 0
  %t523 = insertvalue { ptr, i64, i64 } %t522, i64 0, 1
  %t524 = insertvalue { ptr, i64, i64 } %t523, i64 0, 2
  %t525 = load %"npk.png_chunks.Trns", ptr %t371
  %t526 = extractvalue %"npk.png_chunks.Trns" %t525, 5
  %t527 = sext i32 %t526 to i64
  %t528 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.num"(i64 %t527)
  store { { ptr, i64, i64 }, i32 } %t528, ptr %t529
  store i8 1, ptr %t530
  %t531 = extractvalue { { ptr, i64, i64 }, i32 } %t528, 0
  store { ptr, i64, i64 } %t531, ptr %t532
  store i8 1, ptr %t533
  %t534 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.nl"({ ptr, i64, i64 } %t524, { ptr, i64, i64 } %t531)
  store { { ptr, i64, i64 }, i32 } %t534, ptr %t535
  store i8 1, ptr %t536
  %t537 = extractvalue { { ptr, i64, i64 }, i32 } %t534, 0
  store { ptr, i64, i64 } %t537, ptr %t538
  store i8 1, ptr %t539
  %t540 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t521, { ptr, i64, i64 } %t537)
  %t541 = extractvalue { { ptr, i64, i64 }, i32 } %t540, 0
  store { ptr, i64, i64 } %t541, ptr %t542
  store i8 1, ptr %t543
  %t544 = load i8, ptr %t49
  %t545 = icmp ne i8 %t544, 0
  br i1 %t545, label %old.drop110, label %old.kept111
old.drop110:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept111
old.kept111:
  store { ptr, i64, i64 } %t541, ptr %t45
  store i8 1, ptr %t49
  %t546 = load i8, ptr %t539
  %t547 = icmp ne i8 %t546, 0
  br i1 %t547, label %tmp.drop112, label %tmp.done113
tmp.drop112:
  call void @"npk.drop.3"(ptr %t538)
  store i8 0, ptr %t539
  br label %tmp.done113
tmp.done113:
  %t548 = load i8, ptr %t533
  %t549 = icmp ne i8 %t548, 0
  br i1 %t549, label %tmp.drop114, label %tmp.done115
tmp.drop114:
  call void @"npk.drop.3"(ptr %t532)
  store i8 0, ptr %t533
  br label %tmp.done115
tmp.done115:
  %t550 = load { ptr, i64, i64 }, ptr %t45
  %t551 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.128, 0
  %t552 = insertvalue { ptr, i64, i64 } %t551, i64 2, 1
  %t553 = insertvalue { ptr, i64, i64 } %t552, i64 0, 2
  %t554 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t550, { ptr, i64, i64 } %t553)
  %t555 = extractvalue { { ptr, i64, i64 }, i32 } %t554, 0
  store { ptr, i64, i64 } %t555, ptr %t556
  store i8 1, ptr %t557
  %t558 = load i8, ptr %t49
  %t559 = icmp ne i8 %t558, 0
  br i1 %t559, label %old.drop116, label %old.kept117
old.drop116:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept117
old.kept117:
  store { ptr, i64, i64 } %t555, ptr %t45
  store i8 1, ptr %t49
  %t561 = load %"npk.png_chunks.Trns", ptr %t371
  %t562 = extractvalue %"npk.png_chunks.Trns" %t561, 5
  %t563 = icmp sge i32 %t562, 0
  %t564 = zext i1 %t563 to i8
  %t565 = icmp ne i8 %t564, 0
  store i8 0, ptr %t560
  br i1 %t565, label %sc.rhs120, label %sc.done121
sc.rhs120:
  %t566 = load %"npk.png_chunks.Trns", ptr %t371
  %t567 = extractvalue %"npk.png_chunks.Trns" %t566, 5
  %t568 = icmp sle i32 %t567, 256
  %t569 = zext i1 %t568 to i8
  %t570 = icmp ne i8 %t569, 0
  %t571 = zext i1 %t570 to i8
  store i8 %t571, ptr %t560
  br label %sc.done121
sc.done121:
  %t572 = load i8, ptr %t560
  %t573 = icmp ne i8 %t572, 0
  br i1 %t573, label %if.then118, label %if.done119
if.then118:
  %t574 = load { ptr, i64, i64 }, ptr %t45
  %t575 = getelementptr %"npk.png_chunks.Trns", ptr %t371, i32 0, i32 6
  %t576 = icmp ule i64 0, 256
  %t577 = icmp ule i64 256, 256
  %t578 = and i1 %t576, %t577
  br i1 %t578, label %rng.ok123, label %rng.oob122
rng.oob122:
  call void @npk_chain_reset(i32 14)
  call void @npk_trap(i32 -4099)
  unreachable
rng.ok123:
  %t579 = getelementptr i8, ptr %t575, i64 0
  %t580 = sub i64 256, 0
  %t581 = insertvalue { ptr, i64 } zeroinitializer, ptr %t579, 0
  %t582 = insertvalue { ptr, i64 } %t581, i64 %t580, 1
  %t583 = load %"npk.png_chunks.Trns", ptr %t371
  %t584 = extractvalue %"npk.png_chunks.Trns" %t583, 5
  %t585 = sext i32 %t584 to i64
  %t586 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.list_str"({ ptr, i64 } %t582, i64 %t585)
  store { { ptr, i64, i64 }, i32 } %t586, ptr %t587
  store i8 1, ptr %t588
  %t589 = extractvalue { { ptr, i64, i64 }, i32 } %t586, 0
  store { ptr, i64, i64 } %t589, ptr %t590
  store i8 1, ptr %t591
  %t592 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t574, { ptr, i64, i64 } %t589)
  %t593 = extractvalue { { ptr, i64, i64 }, i32 } %t592, 0
  store { ptr, i64, i64 } %t593, ptr %t594
  store i8 1, ptr %t595
  %t596 = load i8, ptr %t49
  %t597 = icmp ne i8 %t596, 0
  br i1 %t597, label %old.drop124, label %old.kept125
old.drop124:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept125
old.kept125:
  store { ptr, i64, i64 } %t593, ptr %t45
  store i8 1, ptr %t49
  %t598 = load i8, ptr %t591
  %t599 = icmp ne i8 %t598, 0
  br i1 %t599, label %tmp.drop126, label %tmp.done127
tmp.drop126:
  call void @"npk.drop.3"(ptr %t590)
  store i8 0, ptr %t591
  br label %tmp.done127
tmp.done127:
  br label %if.done119
if.done119:
  %t600 = load { ptr, i64, i64 }, ptr %t45
  %t601 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.129, 0
  %t602 = insertvalue { ptr, i64, i64 } %t601, i64 1, 1
  %t603 = insertvalue { ptr, i64, i64 } %t602, i64 0, 2
  %t604 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t600, { ptr, i64, i64 } %t603)
  %t605 = extractvalue { { ptr, i64, i64 }, i32 } %t604, 0
  store { ptr, i64, i64 } %t605, ptr %t606
  store i8 1, ptr %t607
  %t608 = load i8, ptr %t49
  %t609 = icmp ne i8 %t608, 0
  br i1 %t609, label %old.drop128, label %old.kept129
old.drop128:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept129
old.kept129:
  store { ptr, i64, i64 } %t605, ptr %t45
  store i8 1, ptr %t49
  store i64 0, ptr %t610
  store i64 -1, ptr %t611
  store i64 0, ptr %t612
  store i8 0, ptr %t613
  %t615 = load i64, ptr %t19
  %t616 = icmp ne i64 %t615, 0
  %t617 = zext i1 %t616 to i8
  %t618 = icmp ne i8 %t617, 0
  store i8 0, ptr %t614
  br i1 %t618, label %sc.rhs132, label %sc.done133
sc.rhs132:
  %t619 = load i64, ptr %t26
  %t620 = icmp sgt i64 %t619, 0
  %t621 = zext i1 %t620 to i8
  %t622 = icmp ne i8 %t621, 0
  %t623 = zext i1 %t622 to i8
  store i8 %t623, ptr %t614
  br label %sc.done133
sc.done133:
  %t624 = load i8, ptr %t614
  %t625 = icmp ne i8 %t624, 0
  br i1 %t625, label %if.then130, label %if.done131
if.then130:
  %t627 = call { { ptr, i64, i64 }, i32 } @npk_buffer_new(i64 70000)
  %t628 = extractvalue { { ptr, i64, i64 }, i32 } %t627, 0
  store { ptr, i64, i64 } %t628, ptr %t629
  store i8 1, ptr %t630
  store { ptr, i64, i64 } %t628, ptr %t626
  store i8 1, ptr %t631
  %t632 = insertvalue { i64, i64, i8 } zeroinitializer, i64 0, 0
  %t633 = insertvalue { i64, i64, i8 } %t632, i64 5000000, 1
  %t634 = insertvalue { i64, i64, i8 } %t633, i8 0, 2
  %t635 = extractvalue { i64, i64, i8 } %t634, 0
  %t636 = extractvalue { i64, i64, i8 } %t634, 1
  %t637 = extractvalue { i64, i64, i8 } %t634, 2
  %t638 = icmp ne i8 %t637, 0
  %t639 = icmp sgt i64 %t635, %t636
  %t640 = icmp sge i64 %t635, %t636
  %t641 = select i1 %t638, i1 %t639, i1 %t640
  %t642 = sub i64 %t636, 1
  %t643 = select i1 %t638, i64 %t636, i64 %t642
  store i64 %t643, ptr %t644
  %t646 = zext i1 %t641 to i8
  store i8 %t646, ptr %t645
  store i64 %t635, ptr %t647
  br label %fr.head134
fr.head134:
  %t648 = load i8, ptr %t645
  %t649 = icmp ne i8 %t648, 0
  br i1 %t649, label %fr.done137, label %fr.body135
fr.body135:
  %t651 = load { ptr, i64 }, ptr %t1
  %t652 = load i64, ptr %t647
  %t653 = load i64, ptr %t26
  %t654 = icmp eq i64 %t653, 0
  br i1 %t654, label %div.zero140, label %div.chk139
div.zero140:
  call void @npk_chain_reset(i32 15)
  call void @npk_trap(i32 -4097)
  unreachable
div.chk139:
  %t655 = sub i64 0, %t652
  %t656 = icmp eq i64 %t652, %t655
  %t657 = icmp ne i64 %t652, 0
  %t658 = and i1 %t656, %t657
  %t659 = icmp eq i64 %t653, -1
  %t660 = and i1 %t658, %t659
  br i1 %t660, label %div.min141, label %div.ok138
div.min141:
  call void @npk_chain_reset(i32 15)
  call void @npk_trap(i32 -4098)
  unreachable
div.ok138:
  %t661 = srem i64 %t652, %t653
  %t662 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 6, i64 %t661)
  %t663 = extractvalue { i64, i1 } %t662, 0
  %t664 = extractvalue { i64, i1 } %t662, 1
  br i1 %t664, label %ovf.trap142, label %ovf.ok143
ovf.trap142:
  call void @npk_chain_reset(i32 15)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok143:
  %t665 = extractvalue { ptr, i64 } %t651, 1
  %t666 = icmp ult i64 %t663, %t665
  br i1 %t666, label %idx.ok145, label %idx.oob144
idx.oob144:
  call void @npk_chain_reset(i32 15)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok145:
  %t667 = extractvalue { ptr, i64 } %t651, 0
  %t668 = getelementptr i64, ptr %t667, i64 %t663
  %t669 = load i64, ptr %t668
  store i64 %t669, ptr %t650
  %t670 = load i64, ptr %t650
  %t671 = getelementptr { ptr, i64, i64 }, ptr %t626, i32 0, i32 1
  %t672 = load i64, ptr %t671
  %t673 = icmp ult i64 %t670, %t672
  br i1 %t673, label %idx.ok147, label %idx.oob146
idx.oob146:
  call void @npk_chain_reset(i32 16)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok147:
  %t674 = getelementptr { ptr, i64, i64 }, ptr %t626, i32 0, i32 0
  %t675 = load ptr, ptr %t674
  %t676 = getelementptr i8, ptr %t675, i64 %t670
  store i8 165, ptr %t676
  %t678 = getelementptr %"npk.png_chunks.PngHead", ptr %t105, i32 0, i32 3
  %t679 = getelementptr { ptr, i64, i64 }, ptr %t626, i32 0, i32 0
  %t680 = load ptr, ptr %t679
  %t681 = getelementptr { ptr, i64, i64 }, ptr %t626, i32 0, i32 1
  %t682 = load i64, ptr %t681
  %t683 = load i64, ptr %t650
  %t684 = icmp ule i64 0, %t683
  %t685 = icmp ule i64 %t683, %t682
  %t686 = and i1 %t684, %t685
  br i1 %t686, label %rng.ok149, label %rng.oob148
rng.oob148:
  call void @npk_chain_reset(i32 17)
  call void @npk_trap(i32 -4099)
  unreachable
rng.ok149:
  %t687 = getelementptr i8, ptr %t680, i64 0
  %t688 = sub i64 %t683, 0
  %t689 = insertvalue { ptr, i64 } zeroinitializer, ptr %t687, 0
  %t690 = insertvalue { ptr, i64 } %t689, i64 %t688, 1
  %t691 = call { i32, i32 } @"npk.png_chunks.idat_next"(ptr %t678, { ptr, i64 } %t690)
  store { i32, i32 } %t691, ptr %t677
  %t692 = load i64, ptr %t650
  %t693 = getelementptr { ptr, i64, i64 }, ptr %t626, i32 0, i32 1
  %t694 = load i64, ptr %t693
  %t695 = icmp ult i64 %t692, %t694
  br i1 %t695, label %idx.ok153, label %idx.oob152
idx.oob152:
  call void @npk_chain_reset(i32 18)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok153:
  %t696 = getelementptr { ptr, i64, i64 }, ptr %t626, i32 0, i32 0
  %t697 = load ptr, ptr %t696
  %t698 = getelementptr i8, ptr %t697, i64 %t692
  %t699 = load i8, ptr %t698
  %t700 = icmp ne i8 %t699, 165
  %t701 = zext i1 %t700 to i8
  %t702 = icmp ne i8 %t701, 0
  br i1 %t702, label %if.then150, label %if.done151
if.then150:
  %t703 = load { ptr, i64, i64 }, ptr %t45
  %t704 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.130, 0
  %t705 = insertvalue { ptr, i64, i64 } %t704, i64 13, 1
  %t706 = insertvalue { ptr, i64, i64 } %t705, i64 0, 2
  %t707 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t703, { ptr, i64, i64 } %t706)
  %t708 = extractvalue { { ptr, i64, i64 }, i32 } %t707, 0
  store { ptr, i64, i64 } %t708, ptr %t709
  store i8 1, ptr %t710
  %t711 = load i8, ptr %t49
  %t712 = icmp ne i8 %t711, 0
  br i1 %t712, label %old.drop154, label %old.kept155
old.drop154:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept155
old.kept155:
  store { ptr, i64, i64 } %t708, ptr %t45
  store i8 1, ptr %t49
  br label %fr.done137
if.done151:
  %t713 = load i64, ptr %t612
  %t714 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t713, i64 1)
  %t715 = extractvalue { i64, i1 } %t714, 0
  %t716 = extractvalue { i64, i1 } %t714, 1
  br i1 %t716, label %ovf.trap156, label %ovf.ok157
ovf.trap156:
  call void @npk_chain_reset(i32 19)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok157:
  store i64 %t715, ptr %t612
  %t717 = load { i32, i32 }, ptr %t677
  %t718 = extractvalue { i32, i32 } %t717, 1
  %t719 = icmp ne i32 %t718, 0
  %t720 = zext i1 %t719 to i8
  %t721 = icmp ne i8 %t720, 0
  br i1 %t721, label %if.then158, label %if.done159
if.then158:
  %t722 = load { ptr, i64, i64 }, ptr %t45
  %t723 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.131, 0
  %t724 = insertvalue { ptr, i64, i64 } %t723, i64 8, 1
  %t725 = insertvalue { ptr, i64, i64 } %t724, i64 0, 2
  %t726 = load { i32, i32 }, ptr %t677
  %t727 = extractvalue { i32, i32 } %t726, 1
  %t728 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.error_name"(i32 %t727)
  store { { ptr, i64, i64 }, i32 } %t728, ptr %t729
  store i8 1, ptr %t730
  %t731 = extractvalue { { ptr, i64, i64 }, i32 } %t728, 0
  store { ptr, i64, i64 } %t731, ptr %t732
  store i8 1, ptr %t733
  %t734 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.nl"({ ptr, i64, i64 } %t725, { ptr, i64, i64 } %t731)
  store { { ptr, i64, i64 }, i32 } %t734, ptr %t735
  store i8 1, ptr %t736
  %t737 = extractvalue { { ptr, i64, i64 }, i32 } %t734, 0
  store { ptr, i64, i64 } %t737, ptr %t738
  store i8 1, ptr %t739
  %t740 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t722, { ptr, i64, i64 } %t737)
  %t741 = extractvalue { { ptr, i64, i64 }, i32 } %t740, 0
  store { ptr, i64, i64 } %t741, ptr %t742
  store i8 1, ptr %t743
  %t744 = load i8, ptr %t49
  %t745 = icmp ne i8 %t744, 0
  br i1 %t745, label %old.drop160, label %old.kept161
old.drop160:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept161
old.kept161:
  store { ptr, i64, i64 } %t741, ptr %t45
  store i8 1, ptr %t49
  %t746 = load i8, ptr %t739
  %t747 = icmp ne i8 %t746, 0
  br i1 %t747, label %tmp.drop162, label %tmp.done163
tmp.drop162:
  call void @"npk.drop.3"(ptr %t738)
  store i8 0, ptr %t739
  br label %tmp.done163
tmp.done163:
  %t748 = load i8, ptr %t733
  %t749 = icmp ne i8 %t748, 0
  br i1 %t749, label %tmp.drop164, label %tmp.done165
tmp.drop164:
  call void @"npk.drop.3"(ptr %t732)
  store i8 0, ptr %t733
  br label %tmp.done165
tmp.done165:
  %t750 = load { ptr, i64, i64 }, ptr %t45
  %t751 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.132, 0
  %t752 = insertvalue { ptr, i64, i64 } %t751, i64 0, 1
  %t753 = insertvalue { ptr, i64, i64 } %t752, i64 0, 2
  %t754 = load i64, ptr %t610
  %t755 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.num"(i64 %t754)
  store { { ptr, i64, i64 }, i32 } %t755, ptr %t756
  store i8 1, ptr %t757
  %t758 = extractvalue { { ptr, i64, i64 }, i32 } %t755, 0
  store { ptr, i64, i64 } %t758, ptr %t759
  store i8 1, ptr %t760
  %t761 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.nl"({ ptr, i64, i64 } %t753, { ptr, i64, i64 } %t758)
  store { { ptr, i64, i64 }, i32 } %t761, ptr %t762
  store i8 1, ptr %t763
  %t764 = extractvalue { { ptr, i64, i64 }, i32 } %t761, 0
  store { ptr, i64, i64 } %t764, ptr %t765
  store i8 1, ptr %t766
  %t767 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t750, { ptr, i64, i64 } %t764)
  %t768 = extractvalue { { ptr, i64, i64 }, i32 } %t767, 0
  store { ptr, i64, i64 } %t768, ptr %t769
  store i8 1, ptr %t770
  %t771 = load i8, ptr %t49
  %t772 = icmp ne i8 %t771, 0
  br i1 %t772, label %old.drop166, label %old.kept167
old.drop166:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept167
old.kept167:
  store { ptr, i64, i64 } %t768, ptr %t45
  store i8 1, ptr %t49
  %t773 = load i8, ptr %t766
  %t774 = icmp ne i8 %t773, 0
  br i1 %t774, label %tmp.drop168, label %tmp.done169
tmp.drop168:
  call void @"npk.drop.3"(ptr %t765)
  store i8 0, ptr %t766
  br label %tmp.done169
tmp.done169:
  %t775 = load i8, ptr %t760
  %t776 = icmp ne i8 %t775, 0
  br i1 %t776, label %tmp.drop170, label %tmp.done171
tmp.drop170:
  call void @"npk.drop.3"(ptr %t759)
  store i8 0, ptr %t760
  br label %tmp.done171
tmp.done171:
  %t777 = load { ptr, i64, i64 }, ptr %t45
  %t778 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.133, 0
  %t779 = insertvalue { ptr, i64, i64 } %t778, i64 1, 1
  %t780 = insertvalue { ptr, i64, i64 } %t779, i64 0, 2
  %t781 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t777, { ptr, i64, i64 } %t780)
  %t782 = extractvalue { { ptr, i64, i64 }, i32 } %t781, 0
  store { ptr, i64, i64 } %t782, ptr %t783
  store i8 1, ptr %t784
  %t785 = load i8, ptr %t49
  %t786 = icmp ne i8 %t785, 0
  br i1 %t786, label %old.drop172, label %old.kept173
old.drop172:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept173
old.kept173:
  store { ptr, i64, i64 } %t782, ptr %t45
  store i8 1, ptr %t49
  store i8 1, ptr %t613
  br label %fr.done137
if.done159:
  %t788 = load { i32, i32 }, ptr %t677
  %t789 = extractvalue { i32, i32 } %t788, 0
  %t790 = sext i32 %t789 to i64
  store i64 %t790, ptr %t787
  %t792 = load i64, ptr %t787
  %t793 = icmp slt i64 %t792, 0
  %t794 = zext i1 %t793 to i8
  %t795 = icmp ne i8 %t794, 0
  store i8 1, ptr %t791
  br i1 %t795, label %sc.done177, label %sc.rhs176
sc.rhs176:
  %t796 = load i64, ptr %t787
  %t797 = load i64, ptr %t650
  %t798 = icmp sgt i64 %t796, %t797
  %t799 = zext i1 %t798 to i8
  %t800 = icmp ne i8 %t799, 0
  %t801 = zext i1 %t800 to i8
  store i8 %t801, ptr %t791
  br label %sc.done177
sc.done177:
  %t802 = load i8, ptr %t791
  %t803 = icmp ne i8 %t802, 0
  br i1 %t803, label %if.then174, label %if.done175
if.then174:
  %t804 = load i64, ptr %t610
  store i64 %t804, ptr %t611
  store i64 0, ptr %t787
  %t805 = load { ptr, i64, i64 }, ptr %t45
  %t806 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.134, 0
  %t807 = insertvalue { ptr, i64, i64 } %t806, i64 14, 1
  %t808 = insertvalue { ptr, i64, i64 } %t807, i64 0, 2
  %t809 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t805, { ptr, i64, i64 } %t808)
  %t810 = extractvalue { { ptr, i64, i64 }, i32 } %t809, 0
  store { ptr, i64, i64 } %t810, ptr %t811
  store i8 1, ptr %t812
  %t813 = load i8, ptr %t49
  %t814 = icmp ne i8 %t813, 0
  br i1 %t814, label %old.drop178, label %old.kept179
old.drop178:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept179
old.kept179:
  store { ptr, i64, i64 } %t810, ptr %t45
  store i8 1, ptr %t49
  br label %fr.done137
if.done175:
  %t815 = load i64, ptr %t787
  %t816 = icmp eq i64 %t815, 0
  %t817 = zext i1 %t816 to i8
  %t818 = icmp ne i8 %t817, 0
  br i1 %t818, label %if.then180, label %if.done181
if.then180:
  %t820 = getelementptr %"npk.png_chunks.PngHead", ptr %t105, i32 0, i32 3
  %t821 = getelementptr { ptr, i64, i64 }, ptr %t626, i32 0, i32 0
  %t822 = load ptr, ptr %t821
  %t823 = getelementptr { ptr, i64, i64 }, ptr %t626, i32 0, i32 1
  %t824 = load i64, ptr %t823
  %t825 = load i64, ptr %t650
  %t826 = icmp ule i64 0, %t825
  %t827 = icmp ule i64 %t825, %t824
  %t828 = and i1 %t826, %t827
  br i1 %t828, label %rng.ok183, label %rng.oob182
rng.oob182:
  call void @npk_chain_reset(i32 20)
  call void @npk_trap(i32 -4099)
  unreachable
rng.ok183:
  %t829 = getelementptr i8, ptr %t822, i64 0
  %t830 = sub i64 %t825, 0
  %t831 = insertvalue { ptr, i64 } zeroinitializer, ptr %t829, 0
  %t832 = insertvalue { ptr, i64 } %t831, i64 %t830, 1
  %t833 = call { i32, i32 } @"npk.png_chunks.idat_next"(ptr %t820, { ptr, i64 } %t832)
  store { i32, i32 } %t833, ptr %t819
  %t835 = getelementptr %"npk.png_chunks.PngHead", ptr %t105, i32 0, i32 3
  %t836 = getelementptr { ptr, i64, i64 }, ptr %t626, i32 0, i32 0
  %t837 = load ptr, ptr %t836
  %t838 = getelementptr { ptr, i64, i64 }, ptr %t626, i32 0, i32 1
  %t839 = load i64, ptr %t838
  %t840 = load i64, ptr %t650
  %t841 = icmp ule i64 0, %t840
  %t842 = icmp ule i64 %t840, %t839
  %t843 = and i1 %t841, %t842
  br i1 %t843, label %rng.ok185, label %rng.oob184
rng.oob184:
  call void @npk_chain_reset(i32 21)
  call void @npk_trap(i32 -4099)
  unreachable
rng.ok185:
  %t844 = getelementptr i8, ptr %t837, i64 0
  %t845 = sub i64 %t840, 0
  %t846 = insertvalue { ptr, i64 } zeroinitializer, ptr %t844, 0
  %t847 = insertvalue { ptr, i64 } %t846, i64 %t845, 1
  %t848 = call { i32, i32 } @"npk.png_chunks.idat_next"(ptr %t835, { ptr, i64 } %t847)
  store { i32, i32 } %t848, ptr %t834
  %t849 = load { i32, i32 }, ptr %t819
  %t850 = extractvalue { i32, i32 } %t849, 1
  %t851 = icmp ne i32 %t850, 0
  %t852 = zext i1 %t851 to i8
  %t853 = icmp ne i8 %t852, 0
  br i1 %t853, label %if.then186, label %if.else188
if.then186:
  %t854 = load { ptr, i64, i64 }, ptr %t45
  %t855 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.135, 0
  %t856 = insertvalue { ptr, i64, i64 } %t855, i64 15, 1
  %t857 = insertvalue { ptr, i64, i64 } %t856, i64 0, 2
  %t858 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t854, { ptr, i64, i64 } %t857)
  %t859 = extractvalue { { ptr, i64, i64 }, i32 } %t858, 0
  store { ptr, i64, i64 } %t859, ptr %t860
  store i8 1, ptr %t861
  %t862 = load i8, ptr %t49
  %t863 = icmp ne i8 %t862, 0
  br i1 %t863, label %old.drop189, label %old.kept190
old.drop189:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept190
old.kept190:
  store { ptr, i64, i64 } %t859, ptr %t45
  store i8 1, ptr %t49
  br label %if.done187
if.else188:
  %t864 = load { i32, i32 }, ptr %t834
  %t865 = extractvalue { i32, i32 } %t864, 1
  %t866 = icmp ne i32 %t865, 0
  %t867 = zext i1 %t866 to i8
  %t868 = icmp ne i8 %t867, 0
  br i1 %t868, label %if.then191, label %if.else193
if.then191:
  %t869 = load { ptr, i64, i64 }, ptr %t45
  %t870 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.136, 0
  %t871 = insertvalue { ptr, i64, i64 } %t870, i64 15, 1
  %t872 = insertvalue { ptr, i64, i64 } %t871, i64 0, 2
  %t873 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t869, { ptr, i64, i64 } %t872)
  %t874 = extractvalue { { ptr, i64, i64 }, i32 } %t873, 0
  store { ptr, i64, i64 } %t874, ptr %t875
  store i8 1, ptr %t876
  %t877 = load i8, ptr %t49
  %t878 = icmp ne i8 %t877, 0
  br i1 %t878, label %old.drop194, label %old.kept195
old.drop194:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept195
old.kept195:
  store { ptr, i64, i64 } %t874, ptr %t45
  store i8 1, ptr %t49
  br label %if.done192
if.else193:
  %t880 = load { i32, i32 }, ptr %t819
  %t881 = extractvalue { i32, i32 } %t880, 0
  %t882 = icmp ne i32 %t881, 0
  %t883 = zext i1 %t882 to i8
  %t884 = icmp ne i8 %t883, 0
  store i8 1, ptr %t879
  br i1 %t884, label %sc.done199, label %sc.rhs198
sc.rhs198:
  %t885 = load { i32, i32 }, ptr %t834
  %t886 = extractvalue { i32, i32 } %t885, 0
  %t887 = icmp ne i32 %t886, 0
  %t888 = zext i1 %t887 to i8
  %t889 = icmp ne i8 %t888, 0
  %t890 = zext i1 %t889 to i8
  store i8 %t890, ptr %t879
  br label %sc.done199
sc.done199:
  %t891 = load i8, ptr %t879
  %t892 = icmp ne i8 %t891, 0
  br i1 %t892, label %if.then196, label %if.done197
if.then196:
  %t893 = load { ptr, i64, i64 }, ptr %t45
  %t894 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.137, 0
  %t895 = insertvalue { ptr, i64, i64 } %t894, i64 19, 1
  %t896 = insertvalue { ptr, i64, i64 } %t895, i64 0, 2
  %t897 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t893, { ptr, i64, i64 } %t896)
  %t898 = extractvalue { { ptr, i64, i64 }, i32 } %t897, 0
  store { ptr, i64, i64 } %t898, ptr %t899
  store i8 1, ptr %t900
  %t901 = load i8, ptr %t49
  %t902 = icmp ne i8 %t901, 0
  br i1 %t902, label %old.drop200, label %old.kept201
old.drop200:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept201
old.kept201:
  store { ptr, i64, i64 } %t898, ptr %t45
  store i8 1, ptr %t49
  br label %if.done197
if.done197:
  br label %if.done192
if.done192:
  br label %if.done187
if.done187:
  br label %fr.done137
if.done181:
  %t903 = load i64, ptr %t787
  %t904 = insertvalue { i64, i64, i8 } zeroinitializer, i64 0, 0
  %t905 = insertvalue { i64, i64, i8 } %t904, i64 %t903, 1
  %t906 = insertvalue { i64, i64, i8 } %t905, i8 0, 2
  %t907 = extractvalue { i64, i64, i8 } %t906, 0
  %t908 = extractvalue { i64, i64, i8 } %t906, 1
  %t909 = extractvalue { i64, i64, i8 } %t906, 2
  %t910 = icmp ne i8 %t909, 0
  %t911 = icmp sgt i64 %t907, %t908
  %t912 = icmp sge i64 %t907, %t908
  %t913 = select i1 %t910, i1 %t911, i1 %t912
  %t914 = sub i64 %t908, 1
  %t915 = select i1 %t910, i64 %t908, i64 %t914
  store i64 %t915, ptr %t916
  %t918 = zext i1 %t913 to i8
  store i8 %t918, ptr %t917
  store i64 %t907, ptr %t919
  br label %fr.head202
fr.head202:
  %t920 = load i8, ptr %t917
  %t921 = icmp ne i8 %t920, 0
  br i1 %t921, label %fr.done205, label %fr.body203
fr.body203:
  %t922 = load i64, ptr %t610
  %t923 = load i64, ptr %t919
  %t924 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t922, i64 %t923)
  %t925 = extractvalue { i64, i1 } %t924, 0
  %t926 = extractvalue { i64, i1 } %t924, 1
  br i1 %t926, label %ovf.trap209, label %ovf.ok210
ovf.trap209:
  call void @npk_chain_reset(i32 22)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok210:
  %t927 = load { ptr, i64 }, ptr %t2
  %t928 = extractvalue { ptr, i64 } %t927, 1
  %t929 = icmp sge i64 %t925, %t928
  %t930 = zext i1 %t929 to i8
  %t931 = icmp ne i8 %t930, 0
  br i1 %t931, label %if.then206, label %if.else208
if.then206:
  %t932 = load i64, ptr %t611
  %t933 = icmp slt i64 %t932, 0
  %t934 = zext i1 %t933 to i8
  %t935 = icmp ne i8 %t934, 0
  br i1 %t935, label %if.then211, label %if.done212
if.then211:
  %t936 = load i64, ptr %t610
  %t937 = load i64, ptr %t919
  %t938 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t936, i64 %t937)
  %t939 = extractvalue { i64, i1 } %t938, 0
  %t940 = extractvalue { i64, i1 } %t938, 1
  br i1 %t940, label %ovf.trap213, label %ovf.ok214
ovf.trap213:
  call void @npk_chain_reset(i32 23)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok214:
  store i64 %t939, ptr %t611
  br label %if.done212
if.done212:
  br label %if.done207
if.else208:
  %t942 = load i64, ptr %t919
  %t943 = getelementptr { ptr, i64, i64 }, ptr %t626, i32 0, i32 1
  %t944 = load i64, ptr %t943
  %t945 = icmp ult i64 %t942, %t944
  br i1 %t945, label %idx.ok220, label %idx.oob219
idx.oob219:
  call void @npk_chain_reset(i32 24)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok220:
  %t946 = getelementptr { ptr, i64, i64 }, ptr %t626, i32 0, i32 0
  %t947 = load ptr, ptr %t946
  %t948 = getelementptr i8, ptr %t947, i64 %t942
  %t949 = load i8, ptr %t948
  %t950 = load { ptr, i64 }, ptr %t2
  %t951 = load i64, ptr %t610
  %t952 = load i64, ptr %t919
  %t953 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t951, i64 %t952)
  %t954 = extractvalue { i64, i1 } %t953, 0
  %t955 = extractvalue { i64, i1 } %t953, 1
  br i1 %t955, label %ovf.trap221, label %ovf.ok222
ovf.trap221:
  call void @npk_chain_reset(i32 24)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok222:
  %t956 = extractvalue { ptr, i64 } %t950, 1
  %t957 = icmp ult i64 %t954, %t956
  br i1 %t957, label %idx.ok224, label %idx.oob223
idx.oob223:
  call void @npk_chain_reset(i32 24)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok224:
  %t958 = extractvalue { ptr, i64 } %t950, 0
  %t959 = getelementptr i8, ptr %t958, i64 %t954
  %t960 = load i8, ptr %t959
  %t961 = icmp ne i8 %t949, %t960
  %t962 = zext i1 %t961 to i8
  %t963 = icmp ne i8 %t962, 0
  store i8 0, ptr %t941
  br i1 %t963, label %sc.rhs217, label %sc.done218
sc.rhs217:
  %t964 = load i64, ptr %t611
  %t965 = icmp slt i64 %t964, 0
  %t966 = zext i1 %t965 to i8
  %t967 = icmp ne i8 %t966, 0
  %t968 = zext i1 %t967 to i8
  store i8 %t968, ptr %t941
  br label %sc.done218
sc.done218:
  %t969 = load i8, ptr %t941
  %t970 = icmp ne i8 %t969, 0
  br i1 %t970, label %if.then215, label %if.done216
if.then215:
  %t971 = load i64, ptr %t610
  %t972 = load i64, ptr %t919
  %t973 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t971, i64 %t972)
  %t974 = extractvalue { i64, i1 } %t973, 0
  %t975 = extractvalue { i64, i1 } %t973, 1
  br i1 %t975, label %ovf.trap225, label %ovf.ok226
ovf.trap225:
  call void @npk_chain_reset(i32 24)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok226:
  store i64 %t974, ptr %t611
  br label %if.done216
if.done216:
  br label %if.done207
if.done207:
  br label %fr.incr204
fr.incr204:
  %t976 = load i64, ptr %t919
  %t977 = load i64, ptr %t916
  %t978 = icmp eq i64 %t976, %t977
  %t979 = zext i1 %t978 to i8
  store i8 %t979, ptr %t917
  %t980 = select i1 %t978, i64 0, i64 1
  %t981 = add i64 %t976, %t980
  store i64 %t981, ptr %t919
  br label %fr.head202
fr.done205:
  %t982 = load i64, ptr %t610
  %t983 = load i64, ptr %t787
  %t984 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t982, i64 %t983)
  %t985 = extractvalue { i64, i1 } %t984, 0
  %t986 = extractvalue { i64, i1 } %t984, 1
  br i1 %t986, label %ovf.trap227, label %ovf.ok228
ovf.trap227:
  call void @npk_chain_reset(i32 25)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok228:
  store i64 %t985, ptr %t610
  %t988 = load i64, ptr %t19
  %t989 = icmp sgt i64 %t988, 0
  %t990 = zext i1 %t989 to i8
  %t991 = icmp ne i8 %t990, 0
  store i8 0, ptr %t987
  br i1 %t991, label %sc.rhs231, label %sc.done232
sc.rhs231:
  %t992 = load i64, ptr %t610
  %t993 = load i64, ptr %t19
  %t994 = icmp sge i64 %t992, %t993
  %t995 = zext i1 %t994 to i8
  %t996 = icmp ne i8 %t995, 0
  %t997 = zext i1 %t996 to i8
  store i8 %t997, ptr %t987
  br label %sc.done232
sc.done232:
  %t998 = load i8, ptr %t987
  %t999 = icmp ne i8 %t998, 0
  br i1 %t999, label %if.then229, label %if.done230
if.then229:
  br label %fr.done137
if.done230:
  br label %fr.incr136
fr.incr136:
  %t1000 = load i64, ptr %t647
  %t1001 = load i64, ptr %t644
  %t1002 = icmp eq i64 %t1000, %t1001
  %t1003 = zext i1 %t1002 to i8
  store i8 %t1003, ptr %t645
  %t1004 = select i1 %t1002, i64 0, i64 1
  %t1005 = add i64 %t1000, %t1004
  store i64 %t1005, ptr %t647
  br label %fr.head134
fr.done137:
  %t1006 = load i8, ptr %t613
  %t1007 = icmp ne i8 %t1006, 0
  %t1008 = xor i1 %t1007, true
  %t1009 = zext i1 %t1008 to i8
  %t1010 = icmp ne i8 %t1009, 0
  br i1 %t1010, label %if.then233, label %if.done234
if.then233:
  %t1011 = load { ptr, i64, i64 }, ptr %t45
  %t1012 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.138, 0
  %t1013 = insertvalue { ptr, i64, i64 } %t1012, i64 7, 1
  %t1014 = insertvalue { ptr, i64, i64 } %t1013, i64 0, 2
  %t1015 = load i64, ptr %t610
  %t1016 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.num"(i64 %t1015)
  store { { ptr, i64, i64 }, i32 } %t1016, ptr %t1017
  store i8 1, ptr %t1018
  %t1019 = extractvalue { { ptr, i64, i64 }, i32 } %t1016, 0
  store { ptr, i64, i64 } %t1019, ptr %t1020
  store i8 1, ptr %t1021
  %t1022 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.nl"({ ptr, i64, i64 } %t1014, { ptr, i64, i64 } %t1019)
  store { { ptr, i64, i64 }, i32 } %t1022, ptr %t1023
  store i8 1, ptr %t1024
  %t1025 = extractvalue { { ptr, i64, i64 }, i32 } %t1022, 0
  store { ptr, i64, i64 } %t1025, ptr %t1026
  store i8 1, ptr %t1027
  %t1028 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t1011, { ptr, i64, i64 } %t1025)
  %t1029 = extractvalue { { ptr, i64, i64 }, i32 } %t1028, 0
  store { ptr, i64, i64 } %t1029, ptr %t1030
  store i8 1, ptr %t1031
  %t1032 = load i8, ptr %t49
  %t1033 = icmp ne i8 %t1032, 0
  br i1 %t1033, label %old.drop235, label %old.kept236
old.drop235:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept236
old.kept236:
  store { ptr, i64, i64 } %t1029, ptr %t45
  store i8 1, ptr %t49
  %t1034 = load i8, ptr %t1027
  %t1035 = icmp ne i8 %t1034, 0
  br i1 %t1035, label %tmp.drop237, label %tmp.done238
tmp.drop237:
  call void @"npk.drop.3"(ptr %t1026)
  store i8 0, ptr %t1027
  br label %tmp.done238
tmp.done238:
  %t1036 = load i8, ptr %t1021
  %t1037 = icmp ne i8 %t1036, 0
  br i1 %t1037, label %tmp.drop239, label %tmp.done240
tmp.drop239:
  call void @"npk.drop.3"(ptr %t1020)
  store i8 0, ptr %t1021
  br label %tmp.done240
tmp.done240:
  %t1038 = load { ptr, i64, i64 }, ptr %t45
  %t1039 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.139, 0
  %t1040 = insertvalue { ptr, i64, i64 } %t1039, i64 0, 1
  %t1041 = insertvalue { ptr, i64, i64 } %t1040, i64 0, 2
  %t1042 = load i64, ptr %t611
  %t1043 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.num"(i64 %t1042)
  store { { ptr, i64, i64 }, i32 } %t1043, ptr %t1044
  store i8 1, ptr %t1045
  %t1046 = extractvalue { { ptr, i64, i64 }, i32 } %t1043, 0
  store { ptr, i64, i64 } %t1046, ptr %t1047
  store i8 1, ptr %t1048
  %t1049 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.nl"({ ptr, i64, i64 } %t1041, { ptr, i64, i64 } %t1046)
  store { { ptr, i64, i64 }, i32 } %t1049, ptr %t1050
  store i8 1, ptr %t1051
  %t1052 = extractvalue { { ptr, i64, i64 }, i32 } %t1049, 0
  store { ptr, i64, i64 } %t1052, ptr %t1053
  store i8 1, ptr %t1054
  %t1055 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t1038, { ptr, i64, i64 } %t1052)
  %t1056 = extractvalue { { ptr, i64, i64 }, i32 } %t1055, 0
  store { ptr, i64, i64 } %t1056, ptr %t1057
  store i8 1, ptr %t1058
  %t1059 = load i8, ptr %t49
  %t1060 = icmp ne i8 %t1059, 0
  br i1 %t1060, label %old.drop241, label %old.kept242
old.drop241:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept242
old.kept242:
  store { ptr, i64, i64 } %t1056, ptr %t45
  store i8 1, ptr %t49
  %t1061 = load i8, ptr %t1054
  %t1062 = icmp ne i8 %t1061, 0
  br i1 %t1062, label %tmp.drop243, label %tmp.done244
tmp.drop243:
  call void @"npk.drop.3"(ptr %t1053)
  store i8 0, ptr %t1054
  br label %tmp.done244
tmp.done244:
  %t1063 = load i8, ptr %t1048
  %t1064 = icmp ne i8 %t1063, 0
  br i1 %t1064, label %tmp.drop245, label %tmp.done246
tmp.drop245:
  call void @"npk.drop.3"(ptr %t1047)
  store i8 0, ptr %t1048
  br label %tmp.done246
tmp.done246:
  %t1065 = load { ptr, i64, i64 }, ptr %t45
  %t1066 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.140, 0
  %t1067 = insertvalue { ptr, i64, i64 } %t1066, i64 1, 1
  %t1068 = insertvalue { ptr, i64, i64 } %t1067, i64 0, 2
  %t1069 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t1065, { ptr, i64, i64 } %t1068)
  %t1070 = extractvalue { { ptr, i64, i64 }, i32 } %t1069, 0
  store { ptr, i64, i64 } %t1070, ptr %t1071
  store i8 1, ptr %t1072
  %t1073 = load i8, ptr %t49
  %t1074 = icmp ne i8 %t1073, 0
  br i1 %t1074, label %old.drop247, label %old.kept248
old.drop247:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept248
old.kept248:
  store { ptr, i64, i64 } %t1070, ptr %t45
  store i8 1, ptr %t49
  br label %if.done234
if.done234:
  %t1075 = load i8, ptr %t613
  %t1076 = icmp ne i8 %t1075, 0
  br i1 %t1076, label %if.then249, label %if.done250
if.then249:
  %t1077 = load { ptr, i64, i64 }, ptr %t45
  %t1078 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.141, 0
  %t1079 = insertvalue { ptr, i64, i64 } %t1078, i64 9, 1
  %t1080 = insertvalue { ptr, i64, i64 } %t1079, i64 0, 2
  %t1081 = load i64, ptr %t611
  %t1082 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.num"(i64 %t1081)
  store { { ptr, i64, i64 }, i32 } %t1082, ptr %t1083
  store i8 1, ptr %t1084
  %t1085 = extractvalue { { ptr, i64, i64 }, i32 } %t1082, 0
  store { ptr, i64, i64 } %t1085, ptr %t1086
  store i8 1, ptr %t1087
  %t1088 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.nl"({ ptr, i64, i64 } %t1080, { ptr, i64, i64 } %t1085)
  store { { ptr, i64, i64 }, i32 } %t1088, ptr %t1089
  store i8 1, ptr %t1090
  %t1091 = extractvalue { { ptr, i64, i64 }, i32 } %t1088, 0
  store { ptr, i64, i64 } %t1091, ptr %t1092
  store i8 1, ptr %t1093
  %t1094 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t1077, { ptr, i64, i64 } %t1091)
  %t1095 = extractvalue { { ptr, i64, i64 }, i32 } %t1094, 0
  store { ptr, i64, i64 } %t1095, ptr %t1096
  store i8 1, ptr %t1097
  %t1098 = load i8, ptr %t49
  %t1099 = icmp ne i8 %t1098, 0
  br i1 %t1099, label %old.drop251, label %old.kept252
old.drop251:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept252
old.kept252:
  store { ptr, i64, i64 } %t1095, ptr %t45
  store i8 1, ptr %t49
  %t1100 = load i8, ptr %t1093
  %t1101 = icmp ne i8 %t1100, 0
  br i1 %t1101, label %tmp.drop253, label %tmp.done254
tmp.drop253:
  call void @"npk.drop.3"(ptr %t1092)
  store i8 0, ptr %t1093
  br label %tmp.done254
tmp.done254:
  %t1102 = load i8, ptr %t1087
  %t1103 = icmp ne i8 %t1102, 0
  br i1 %t1103, label %tmp.drop255, label %tmp.done256
tmp.drop255:
  call void @"npk.drop.3"(ptr %t1086)
  store i8 0, ptr %t1087
  br label %tmp.done256
tmp.done256:
  %t1104 = load { ptr, i64, i64 }, ptr %t45
  %t1105 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.142, 0
  %t1106 = insertvalue { ptr, i64, i64 } %t1105, i64 1, 1
  %t1107 = insertvalue { ptr, i64, i64 } %t1106, i64 0, 2
  %t1108 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t1104, { ptr, i64, i64 } %t1107)
  %t1109 = extractvalue { { ptr, i64, i64 }, i32 } %t1108, 0
  store { ptr, i64, i64 } %t1109, ptr %t1110
  store i8 1, ptr %t1111
  %t1112 = load i8, ptr %t49
  %t1113 = icmp ne i8 %t1112, 0
  br i1 %t1113, label %old.drop257, label %old.kept258
old.drop257:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept258
old.kept258:
  store { ptr, i64, i64 } %t1109, ptr %t45
  store i8 1, ptr %t49
  br label %if.done250
if.done250:
  %t1114 = load i8, ptr %t631
  %t1115 = icmp ne i8 %t1114, 0
  br i1 %t1115, label %drop.go259, label %drop.done260
drop.go259:
  call void @"npk.drop.1977"(ptr %t626)
  br label %drop.done260
drop.done260:
  br label %if.done131
if.done131:
  %t1116 = load i64, ptr %t33
  %t1117 = icmp ne i64 %t1116, 0
  %t1118 = zext i1 %t1117 to i8
  %t1119 = icmp ne i8 %t1118, 0
  br i1 %t1119, label %if.then261, label %if.done262
if.then261:
  %t1121 = call { i32 } @"npk.png_chunks.chunks_finish"(ptr %t105)
  store { i32 } %t1121, ptr %t1120
  %t1122 = load { i32 }, ptr %t1120
  %t1123 = extractvalue { i32 } %t1122, 0
  %t1124 = icmp ne i32 %t1123, 0
  %t1125 = zext i1 %t1124 to i8
  %t1126 = icmp ne i8 %t1125, 0
  br i1 %t1126, label %if.then263, label %if.else265
if.then263:
  %t1127 = load { ptr, i64, i64 }, ptr %t45
  %t1128 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.143, 0
  %t1129 = insertvalue { ptr, i64, i64 } %t1128, i64 10, 1
  %t1130 = insertvalue { ptr, i64, i64 } %t1129, i64 0, 2
  %t1131 = load { i32 }, ptr %t1120
  %t1132 = extractvalue { i32 } %t1131, 0
  %t1133 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.error_name"(i32 %t1132)
  store { { ptr, i64, i64 }, i32 } %t1133, ptr %t1134
  store i8 1, ptr %t1135
  %t1136 = extractvalue { { ptr, i64, i64 }, i32 } %t1133, 0
  store { ptr, i64, i64 } %t1136, ptr %t1137
  store i8 1, ptr %t1138
  %t1139 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.nl"({ ptr, i64, i64 } %t1130, { ptr, i64, i64 } %t1136)
  store { { ptr, i64, i64 }, i32 } %t1139, ptr %t1140
  store i8 1, ptr %t1141
  %t1142 = extractvalue { { ptr, i64, i64 }, i32 } %t1139, 0
  store { ptr, i64, i64 } %t1142, ptr %t1143
  store i8 1, ptr %t1144
  %t1145 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t1127, { ptr, i64, i64 } %t1142)
  %t1146 = extractvalue { { ptr, i64, i64 }, i32 } %t1145, 0
  store { ptr, i64, i64 } %t1146, ptr %t1147
  store i8 1, ptr %t1148
  %t1149 = load i8, ptr %t49
  %t1150 = icmp ne i8 %t1149, 0
  br i1 %t1150, label %old.drop266, label %old.kept267
old.drop266:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept267
old.kept267:
  store { ptr, i64, i64 } %t1146, ptr %t45
  store i8 1, ptr %t49
  %t1151 = load i8, ptr %t1144
  %t1152 = icmp ne i8 %t1151, 0
  br i1 %t1152, label %tmp.drop268, label %tmp.done269
tmp.drop268:
  call void @"npk.drop.3"(ptr %t1143)
  store i8 0, ptr %t1144
  br label %tmp.done269
tmp.done269:
  %t1153 = load i8, ptr %t1138
  %t1154 = icmp ne i8 %t1153, 0
  br i1 %t1154, label %tmp.drop270, label %tmp.done271
tmp.drop270:
  call void @"npk.drop.3"(ptr %t1137)
  store i8 0, ptr %t1138
  br label %tmp.done271
tmp.done271:
  %t1155 = load { ptr, i64, i64 }, ptr %t45
  %t1156 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.144, 0
  %t1157 = insertvalue { ptr, i64, i64 } %t1156, i64 1, 1
  %t1158 = insertvalue { ptr, i64, i64 } %t1157, i64 0, 2
  %t1159 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t1155, { ptr, i64, i64 } %t1158)
  %t1160 = extractvalue { { ptr, i64, i64 }, i32 } %t1159, 0
  store { ptr, i64, i64 } %t1160, ptr %t1161
  store i8 1, ptr %t1162
  %t1163 = load i8, ptr %t49
  %t1164 = icmp ne i8 %t1163, 0
  br i1 %t1164, label %old.drop272, label %old.kept273
old.drop272:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept273
old.kept273:
  store { ptr, i64, i64 } %t1160, ptr %t45
  store i8 1, ptr %t49
  br label %if.done264
if.else265:
  %t1165 = load { ptr, i64, i64 }, ptr %t45
  %t1166 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.145, 0
  %t1167 = insertvalue { ptr, i64, i64 } %t1166, i64 10, 1
  %t1168 = insertvalue { ptr, i64, i64 } %t1167, i64 0, 2
  %t1169 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t1165, { ptr, i64, i64 } %t1168)
  %t1170 = extractvalue { { ptr, i64, i64 }, i32 } %t1169, 0
  store { ptr, i64, i64 } %t1170, ptr %t1171
  store i8 1, ptr %t1172
  %t1173 = load i8, ptr %t49
  %t1174 = icmp ne i8 %t1173, 0
  br i1 %t1174, label %old.drop274, label %old.kept275
old.drop274:
  call void @"npk.drop.3"(ptr %t45)
  br label %old.kept275
old.kept275:
  store { ptr, i64, i64 } %t1170, ptr %t45
  store i8 1, ptr %t49
  br label %if.done264
if.done264:
  br label %if.done262
if.done262:
  %t1175 = load { ptr, i64, i64 }, ptr %t3
  %t1176 = load { ptr, i64, i64 }, ptr %t45
  %t1177 = call { i32, i32 } @"npk.seam_chunks.write_report"({ ptr, i64, i64 } %t1175, { ptr, i64, i64 } %t1176)
  %t1178 = extractvalue { i32, i32 } %t1177, 0
  %t1179 = insertvalue { i32, i32 } zeroinitializer, i32 %t1178, 0
  %t1180 = insertvalue { i32, i32 } %t1179, i32 0, 1
  %t1181 = load i8, ptr %t49
  %t1182 = icmp ne i8 %t1181, 0
  br i1 %t1182, label %drop.go276, label %drop.done277
drop.go276:
  call void @"npk.drop.3"(ptr %t45)
  br label %drop.done277
drop.done277:
  ret { i32, i32 } %t1180
}

define { i32, i32 } @"npk.seam_chunks.crc_mode"({ ptr, i64 } %a0, { ptr, i64 } %a1, { ptr, i64, i64 } %a2) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca { ptr, i64 }
  %t1 = alloca { ptr, i64 }
  %t2 = alloca { ptr, i64, i64 }
  %t3 = alloca i32
  %t11 = alloca i64
  %t18 = alloca i32
  %t23 = alloca i32
  %t38 = alloca i32
  %t55 = alloca { ptr, i64, i64 }
  %t62 = alloca { { ptr, i64, i64 }, i32 }
  %t63 = alloca i8
  store i8 0, ptr %t63
  %t65 = alloca { ptr, i64, i64 }
  %t66 = alloca i8
  store i8 0, ptr %t66
  %t68 = alloca { { ptr, i64, i64 }, i32 }
  %t69 = alloca i8
  store i8 0, ptr %t69
  %t71 = alloca { ptr, i64, i64 }
  %t72 = alloca i8
  store i8 0, ptr %t72
  %t73 = alloca i8
  %t83 = alloca { { ptr, i64, i64 }, i32 }
  %t84 = alloca i8
  store i8 0, ptr %t84
  %t86 = alloca { ptr, i64, i64 }
  %t87 = alloca i8
  store i8 0, ptr %t87
  %t89 = alloca { { ptr, i64, i64 }, i32 }
  %t90 = alloca i8
  store i8 0, ptr %t90
  %t92 = alloca { ptr, i64, i64 }
  %t93 = alloca i8
  store i8 0, ptr %t93
  %t96 = alloca { ptr, i64, i64 }
  %t97 = alloca i8
  store i8 0, ptr %t97
  %t110 = alloca { ptr, i64, i64 }
  %t111 = alloca i8
  store i8 0, ptr %t111
  store { ptr, i64 } %a0, ptr %t0
  store { ptr, i64 } %a1, ptr %t1
  store { ptr, i64, i64 } %a2, ptr %t2
  %t4 = load { ptr, i64 }, ptr %t1
  %t5 = extractvalue { ptr, i64 } %t4, 1
  %t6 = icmp ult i64 1, %t5
  br i1 %t6, label %idx.ok1, label %idx.oob0
idx.oob0:
  call void @npk_chain_reset(i32 26)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok1:
  %t7 = extractvalue { ptr, i64 } %t4, 0
  %t8 = getelementptr i64, ptr %t7, i64 1
  %t9 = load i64, ptr %t8
  %t10 = trunc i64 %t9 to i32
  store i32 %t10, ptr %t3
  %t12 = load { ptr, i64 }, ptr %t1
  %t13 = extractvalue { ptr, i64 } %t12, 1
  %t14 = icmp ult i64 2, %t13
  br i1 %t14, label %idx.ok3, label %idx.oob2
idx.oob2:
  call void @npk_chain_reset(i32 27)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok3:
  %t15 = extractvalue { ptr, i64 } %t12, 0
  %t16 = getelementptr i64, ptr %t15, i64 2
  %t17 = load i64, ptr %t16
  store i64 %t17, ptr %t11
  %t19 = load i32, ptr %t3
  %t20 = load { ptr, i64 }, ptr %t0
  %t21 = call { i32, i32 } @"npk.png_chunks.crc32"(i32 %t19, { ptr, i64 } %t20)
  %t22 = extractvalue { i32, i32 } %t21, 0
  store i32 %t22, ptr %t18
  %t24 = load i32, ptr %t3
  %t25 = load { ptr, i64 }, ptr %t0
  %t26 = extractvalue { ptr, i64 } %t25, 0
  %t27 = extractvalue { ptr, i64 } %t25, 1
  %t28 = load i64, ptr %t11
  %t29 = icmp ule i64 0, %t28
  %t30 = icmp ule i64 %t28, %t27
  %t31 = and i1 %t29, %t30
  br i1 %t31, label %rng.ok5, label %rng.oob4
rng.oob4:
  call void @npk_chain_reset(i32 28)
  call void @npk_trap(i32 -4099)
  unreachable
rng.ok5:
  %t32 = getelementptr i8, ptr %t26, i64 0
  %t33 = sub i64 %t28, 0
  %t34 = insertvalue { ptr, i64 } zeroinitializer, ptr %t32, 0
  %t35 = insertvalue { ptr, i64 } %t34, i64 %t33, 1
  %t36 = call { i32, i32 } @"npk.png_chunks.crc32"(i32 %t24, { ptr, i64 } %t35)
  %t37 = extractvalue { i32, i32 } %t36, 0
  store i32 %t37, ptr %t23
  %t39 = load i32, ptr %t23
  %t40 = load { ptr, i64 }, ptr %t0
  %t41 = extractvalue { ptr, i64 } %t40, 0
  %t42 = extractvalue { ptr, i64 } %t40, 1
  %t43 = load i64, ptr %t11
  %t44 = load { ptr, i64 }, ptr %t0
  %t45 = extractvalue { ptr, i64 } %t44, 1
  %t46 = icmp ule i64 %t43, %t45
  %t47 = icmp ule i64 %t45, %t42
  %t48 = and i1 %t46, %t47
  br i1 %t48, label %rng.ok7, label %rng.oob6
rng.oob6:
  call void @npk_chain_reset(i32 29)
  call void @npk_trap(i32 -4099)
  unreachable
rng.ok7:
  %t49 = getelementptr i8, ptr %t41, i64 %t43
  %t50 = sub i64 %t45, %t43
  %t51 = insertvalue { ptr, i64 } zeroinitializer, ptr %t49, 0
  %t52 = insertvalue { ptr, i64 } %t51, i64 %t50, 1
  %t53 = call { i32, i32 } @"npk.png_chunks.crc32"(i32 %t39, { ptr, i64 } %t52)
  %t54 = extractvalue { i32, i32 } %t53, 0
  store i32 %t54, ptr %t38
  %t56 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.146, 0
  %t57 = insertvalue { ptr, i64, i64 } %t56, i64 3, 1
  %t58 = insertvalue { ptr, i64, i64 } %t57, i64 0, 2
  %t59 = load i32, ptr %t18
  %t60 = zext i32 %t59 to i64
  %t61 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.num"(i64 %t60)
  store { { ptr, i64, i64 }, i32 } %t61, ptr %t62
  store i8 1, ptr %t63
  %t64 = extractvalue { { ptr, i64, i64 }, i32 } %t61, 0
  store { ptr, i64, i64 } %t64, ptr %t65
  store i8 1, ptr %t66
  %t67 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.nl"({ ptr, i64, i64 } %t58, { ptr, i64, i64 } %t64)
  store { { ptr, i64, i64 }, i32 } %t67, ptr %t68
  store i8 1, ptr %t69
  %t70 = extractvalue { { ptr, i64, i64 }, i32 } %t67, 0
  store { ptr, i64, i64 } %t70, ptr %t71
  store i8 1, ptr %t72
  store { ptr, i64, i64 } %t70, ptr %t55
  store i8 1, ptr %t73
  %t74 = load i8, ptr %t66
  %t75 = icmp ne i8 %t74, 0
  br i1 %t75, label %tmp.drop8, label %tmp.done9
tmp.drop8:
  call void @"npk.drop.3"(ptr %t65)
  store i8 0, ptr %t66
  br label %tmp.done9
tmp.done9:
  %t76 = load { ptr, i64, i64 }, ptr %t55
  %t77 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.147, 0
  %t78 = insertvalue { ptr, i64, i64 } %t77, i64 0, 1
  %t79 = insertvalue { ptr, i64, i64 } %t78, i64 0, 2
  %t80 = load i32, ptr %t38
  %t81 = zext i32 %t80 to i64
  %t82 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.num"(i64 %t81)
  store { { ptr, i64, i64 }, i32 } %t82, ptr %t83
  store i8 1, ptr %t84
  %t85 = extractvalue { { ptr, i64, i64 }, i32 } %t82, 0
  store { ptr, i64, i64 } %t85, ptr %t86
  store i8 1, ptr %t87
  %t88 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.nl"({ ptr, i64, i64 } %t79, { ptr, i64, i64 } %t85)
  store { { ptr, i64, i64 }, i32 } %t88, ptr %t89
  store i8 1, ptr %t90
  %t91 = extractvalue { { ptr, i64, i64 }, i32 } %t88, 0
  store { ptr, i64, i64 } %t91, ptr %t92
  store i8 1, ptr %t93
  %t94 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t76, { ptr, i64, i64 } %t91)
  %t95 = extractvalue { { ptr, i64, i64 }, i32 } %t94, 0
  store { ptr, i64, i64 } %t95, ptr %t96
  store i8 1, ptr %t97
  %t98 = load i8, ptr %t73
  %t99 = icmp ne i8 %t98, 0
  br i1 %t99, label %old.drop10, label %old.kept11
old.drop10:
  call void @"npk.drop.3"(ptr %t55)
  br label %old.kept11
old.kept11:
  store { ptr, i64, i64 } %t95, ptr %t55
  store i8 1, ptr %t73
  %t100 = load i8, ptr %t93
  %t101 = icmp ne i8 %t100, 0
  br i1 %t101, label %tmp.drop12, label %tmp.done13
tmp.drop12:
  call void @"npk.drop.3"(ptr %t92)
  store i8 0, ptr %t93
  br label %tmp.done13
tmp.done13:
  %t102 = load i8, ptr %t87
  %t103 = icmp ne i8 %t102, 0
  br i1 %t103, label %tmp.drop14, label %tmp.done15
tmp.drop14:
  call void @"npk.drop.3"(ptr %t86)
  store i8 0, ptr %t87
  br label %tmp.done15
tmp.done15:
  %t104 = load { ptr, i64, i64 }, ptr %t55
  %t105 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.148, 0
  %t106 = insertvalue { ptr, i64, i64 } %t105, i64 1, 1
  %t107 = insertvalue { ptr, i64, i64 } %t106, i64 0, 2
  %t108 = call { { ptr, i64, i64 }, i32 } @npk_string_concat({ ptr, i64, i64 } %t104, { ptr, i64, i64 } %t107)
  %t109 = extractvalue { { ptr, i64, i64 }, i32 } %t108, 0
  store { ptr, i64, i64 } %t109, ptr %t110
  store i8 1, ptr %t111
  %t112 = load i8, ptr %t73
  %t113 = icmp ne i8 %t112, 0
  br i1 %t113, label %old.drop16, label %old.kept17
old.drop16:
  call void @"npk.drop.3"(ptr %t55)
  br label %old.kept17
old.kept17:
  store { ptr, i64, i64 } %t109, ptr %t55
  store i8 1, ptr %t73
  %t114 = load { ptr, i64, i64 }, ptr %t2
  %t115 = load { ptr, i64, i64 }, ptr %t55
  %t116 = call { i32, i32 } @"npk.seam_chunks.write_report"({ ptr, i64, i64 } %t114, { ptr, i64, i64 } %t115)
  %t117 = extractvalue { i32, i32 } %t116, 0
  %t118 = insertvalue { i32, i32 } zeroinitializer, i32 %t117, 0
  %t119 = insertvalue { i32, i32 } %t118, i32 0, 1
  %t120 = load i8, ptr %t73
  %t121 = icmp ne i8 %t120, 0
  br i1 %t121, label %drop.go18, label %drop.done19
drop.go18:
  call void @"npk.drop.3"(ptr %t55)
  br label %drop.done19
drop.done19:
  ret { i32, i32 } %t119
}

define { i32, i32 } @"npk.seam_chunks.fsize_mode"({ ptr, i64 } %a0, { ptr, i64, i64 } %a1) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca { ptr, i64 }
  %t1 = alloca { ptr, i64, i64 }
  %t2 = alloca %"npk.png_chunks.Ihdr"
  %t43 = alloca i64
  %t53 = alloca { { ptr, i64, i64 }, i32 }
  %t54 = alloca i8
  store i8 0, ptr %t54
  %t56 = alloca { ptr, i64, i64 }
  %t57 = alloca i8
  store i8 0, ptr %t57
  %t59 = alloca { { ptr, i64, i64 }, i32 }
  %t60 = alloca i8
  store i8 0, ptr %t60
  %t62 = alloca { ptr, i64, i64 }
  %t63 = alloca i8
  store i8 0, ptr %t63
  store { ptr, i64 } %a0, ptr %t0
  store { ptr, i64, i64 } %a1, ptr %t1
  %t3 = load { ptr, i64 }, ptr %t0
  %t4 = extractvalue { ptr, i64 } %t3, 1
  %t5 = icmp ult i64 1, %t4
  br i1 %t5, label %idx.ok1, label %idx.oob0
idx.oob0:
  call void @npk_chain_reset(i32 30)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok1:
  %t6 = extractvalue { ptr, i64 } %t3, 0
  %t7 = getelementptr i64, ptr %t6, i64 1
  %t8 = load i64, ptr %t7
  %t9 = trunc i64 %t8 to i32
  %t10 = insertvalue %"npk.png_chunks.Ihdr" zeroinitializer, i32 %t9, 0
  %t11 = load { ptr, i64 }, ptr %t0
  %t12 = extractvalue { ptr, i64 } %t11, 1
  %t13 = icmp ult i64 2, %t12
  br i1 %t13, label %idx.ok3, label %idx.oob2
idx.oob2:
  call void @npk_chain_reset(i32 30)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok3:
  %t14 = extractvalue { ptr, i64 } %t11, 0
  %t15 = getelementptr i64, ptr %t14, i64 2
  %t16 = load i64, ptr %t15
  %t17 = trunc i64 %t16 to i32
  %t18 = insertvalue %"npk.png_chunks.Ihdr" %t10, i32 %t17, 1
  %t19 = load { ptr, i64 }, ptr %t0
  %t20 = extractvalue { ptr, i64 } %t19, 1
  %t21 = icmp ult i64 3, %t20
  br i1 %t21, label %idx.ok5, label %idx.oob4
idx.oob4:
  call void @npk_chain_reset(i32 31)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok5:
  %t22 = extractvalue { ptr, i64 } %t19, 0
  %t23 = getelementptr i64, ptr %t22, i64 3
  %t24 = load i64, ptr %t23
  %t25 = trunc i64 %t24 to i32
  %t26 = insertvalue %"npk.png_chunks.Ihdr" %t18, i32 %t25, 2
  %t27 = load { ptr, i64 }, ptr %t0
  %t28 = extractvalue { ptr, i64 } %t27, 1
  %t29 = icmp ult i64 4, %t28
  br i1 %t29, label %idx.ok7, label %idx.oob6
idx.oob6:
  call void @npk_chain_reset(i32 31)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok7:
  %t30 = extractvalue { ptr, i64 } %t27, 0
  %t31 = getelementptr i64, ptr %t30, i64 4
  %t32 = load i64, ptr %t31
  %t33 = trunc i64 %t32 to i32
  %t34 = insertvalue %"npk.png_chunks.Ihdr" %t26, i32 %t33, 3
  %t35 = load { ptr, i64 }, ptr %t0
  %t36 = extractvalue { ptr, i64 } %t35, 1
  %t37 = icmp ult i64 5, %t36
  br i1 %t37, label %idx.ok9, label %idx.oob8
idx.oob8:
  call void @npk_chain_reset(i32 32)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok9:
  %t38 = extractvalue { ptr, i64 } %t35, 0
  %t39 = getelementptr i64, ptr %t38, i64 5
  %t40 = load i64, ptr %t39
  %t41 = trunc i64 %t40 to i32
  %t42 = insertvalue %"npk.png_chunks.Ihdr" %t34, i32 %t41, 4
  store %"npk.png_chunks.Ihdr" %t42, ptr %t2
  %t44 = load %"npk.png_chunks.Ihdr", ptr %t2
  %t45 = call { i64, i32 } @"npk.png_chunks.filtered_size"(%"npk.png_chunks.Ihdr" %t44)
  %t46 = extractvalue { i64, i32 } %t45, 0
  store i64 %t46, ptr %t43
  %t47 = load { ptr, i64, i64 }, ptr %t1
  %t48 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr @.str.149, 0
  %t49 = insertvalue { ptr, i64, i64 } %t48, i64 5, 1
  %t50 = insertvalue { ptr, i64, i64 } %t49, i64 0, 2
  %t51 = load i64, ptr %t43
  %t52 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.num"(i64 %t51)
  store { { ptr, i64, i64 }, i32 } %t52, ptr %t53
  store i8 1, ptr %t54
  %t55 = extractvalue { { ptr, i64, i64 }, i32 } %t52, 0
  store { ptr, i64, i64 } %t55, ptr %t56
  store i8 1, ptr %t57
  %t58 = call { { ptr, i64, i64 }, i32 } @"npk.seam_chunks.nl"({ ptr, i64, i64 } %t50, { ptr, i64, i64 } %t55)
  store { { ptr, i64, i64 }, i32 } %t58, ptr %t59
  store i8 1, ptr %t60
  %t61 = extractvalue { { ptr, i64, i64 }, i32 } %t58, 0
  store { ptr, i64, i64 } %t61, ptr %t62
  store i8 1, ptr %t63
  %t64 = call { i32, i32 } @"npk.seam_chunks.write_report"({ ptr, i64, i64 } %t47, { ptr, i64, i64 } %t61)
  %t65 = extractvalue { i32, i32 } %t64, 0
  %t66 = insertvalue { i32, i32 } zeroinitializer, i32 %t65, 0
  %t67 = insertvalue { i32, i32 } %t66, i32 0, 1
  %t68 = load i8, ptr %t63
  %t69 = icmp ne i8 %t68, 0
  br i1 %t69, label %tmp.drop10, label %tmp.done11
tmp.drop10:
  call void @"npk.drop.3"(ptr %t62)
  store i8 0, ptr %t63
  br label %tmp.done11
tmp.done11:
  %t70 = load i8, ptr %t57
  %t71 = icmp ne i8 %t70, 0
  br i1 %t71, label %tmp.drop12, label %tmp.done13
tmp.drop12:
  call void @"npk.drop.3"(ptr %t56)
  store i8 0, ptr %t57
  br label %tmp.done13
tmp.done13:
  ret { i32, i32 } %t67
}

define i32 @main({ ptr, i64 } %a0) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca { ptr, i64 }
  %t6 = alloca { { ptr, i64, i64 }, i32 }
  %t14 = alloca { { ptr, i64, i64 }, i32 }
  %t15 = alloca i8
  store i8 0, ptr %t15
  %t16 = alloca i8
  %t22 = alloca { { ptr, i64, i64 }, i32 }
  %t30 = alloca { { ptr, i64, i64 }, i32 }
  %t31 = alloca i8
  store i8 0, ptr %t31
  %t32 = alloca i8
  %t38 = alloca { { ptr, i64, i64 }, i32 }
  %t46 = alloca { { ptr, i64, i64 }, i32 }
  %t47 = alloca i8
  store i8 0, ptr %t47
  %t48 = alloca i8
  %t54 = alloca { ptr, i64 }
  %t61 = alloca i64
  %t64 = alloca { ptr, i64, i64 }
  %t68 = alloca { ptr, i64, i64 }
  %t69 = alloca i8
  store i8 0, ptr %t69
  %t70 = alloca i8
  %t84 = alloca i64
  %t85 = alloca i8
  %t87 = alloca i64
  %t110 = alloca { ptr, i64 }
  %t123 = alloca { ptr, i64 }
  %t130 = alloca { ptr, i64 }
  %t137 = alloca [64 x i64]
  %t138 = alloca i64
  %t153 = alloca i32
  store { ptr, i64 } %a0, ptr %t0
  %t1 = load { ptr, i64 }, ptr %t0
  %t2 = extractvalue { ptr, i64 } %t1, 1
  %t3 = icmp ne i64 %t2, 5
  %t4 = zext i1 %t3 to i8
  %t5 = icmp ne i8 %t4, 0
  br i1 %t5, label %if.then0, label %if.done1
if.then0:
  ret i32 1
if.done1:
  %t7 = load { ptr, i64 }, ptr %t0
  %t8 = extractvalue { ptr, i64 } %t7, 1
  %t9 = icmp ult i64 1, %t8
  br i1 %t9, label %idx.ok3, label %idx.oob2
idx.oob2:
  call void @npk_chain_reset(i32 33)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok3:
  %t10 = extractvalue { ptr, i64 } %t7, 0
  %t11 = getelementptr { ptr, i64, i64 }, ptr %t10, i64 1
  %t12 = load { ptr, i64, i64 }, ptr %t11
  %t13 = call { { ptr, i64, i64 }, i32 } @npk_read_file({ ptr, i64, i64 } %t12)
  store { { ptr, i64, i64 }, i32 } %t13, ptr %t14
  store i8 1, ptr %t15
  store { { ptr, i64, i64 }, i32 } %t13, ptr %t6
  store i8 1, ptr %t16
  %t17 = load { { ptr, i64, i64 }, i32 }, ptr %t6
  %t18 = extractvalue { { ptr, i64, i64 }, i32 } %t17, 1
  %t19 = icmp ne i32 %t18, 0
  %t20 = zext i1 %t19 to i8
  %t21 = icmp ne i8 %t20, 0
  br i1 %t21, label %if.then4, label %if.done5
if.then4:
  ret i32 1
if.done5:
  %t23 = load { ptr, i64 }, ptr %t0
  %t24 = extractvalue { ptr, i64 } %t23, 1
  %t25 = icmp ult i64 2, %t24
  br i1 %t25, label %idx.ok7, label %idx.oob6
idx.oob6:
  call void @npk_chain_reset(i32 34)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok7:
  %t26 = extractvalue { ptr, i64 } %t23, 0
  %t27 = getelementptr { ptr, i64, i64 }, ptr %t26, i64 2
  %t28 = load { ptr, i64, i64 }, ptr %t27
  %t29 = call { { ptr, i64, i64 }, i32 } @npk_read_file({ ptr, i64, i64 } %t28)
  store { { ptr, i64, i64 }, i32 } %t29, ptr %t30
  store i8 1, ptr %t31
  store { { ptr, i64, i64 }, i32 } %t29, ptr %t22
  store i8 1, ptr %t32
  %t33 = load { { ptr, i64, i64 }, i32 }, ptr %t22
  %t34 = extractvalue { { ptr, i64, i64 }, i32 } %t33, 1
  %t35 = icmp ne i32 %t34, 0
  %t36 = zext i1 %t35 to i8
  %t37 = icmp ne i8 %t36, 0
  br i1 %t37, label %if.then8, label %if.done9
if.then8:
  ret i32 1
if.done9:
  %t39 = load { ptr, i64 }, ptr %t0
  %t40 = extractvalue { ptr, i64 } %t39, 1
  %t41 = icmp ult i64 3, %t40
  br i1 %t41, label %idx.ok11, label %idx.oob10
idx.oob10:
  call void @npk_chain_reset(i32 35)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok11:
  %t42 = extractvalue { ptr, i64 } %t39, 0
  %t43 = getelementptr { ptr, i64, i64 }, ptr %t42, i64 3
  %t44 = load { ptr, i64, i64 }, ptr %t43
  %t45 = call { { ptr, i64, i64 }, i32 } @npk_read_file({ ptr, i64, i64 } %t44)
  store { { ptr, i64, i64 }, i32 } %t45, ptr %t46
  store i8 1, ptr %t47
  store { { ptr, i64, i64 }, i32 } %t45, ptr %t38
  store i8 1, ptr %t48
  %t49 = load { { ptr, i64, i64 }, i32 }, ptr %t38
  %t50 = extractvalue { { ptr, i64, i64 }, i32 } %t49, 1
  %t51 = icmp ne i32 %t50, 0
  %t52 = zext i1 %t51 to i8
  %t53 = icmp ne i8 %t52, 0
  br i1 %t53, label %if.then12, label %if.done13
if.then12:
  ret i32 1
if.done13:
  %t55 = load { { ptr, i64, i64 }, i32 }, ptr %t6
  %t56 = extractvalue { { ptr, i64, i64 }, i32 } %t55, 0
  %t57 = extractvalue { ptr, i64, i64 } %t56, 0
  %t58 = extractvalue { ptr, i64, i64 } %t56, 1
  %t59 = insertvalue { ptr, i64 } zeroinitializer, ptr %t57, 0
  %t60 = insertvalue { ptr, i64 } %t59, i64 %t58, 1
  store { ptr, i64 } %t60, ptr %t54
  %t62 = load { ptr, i64 }, ptr %t54
  %t63 = extractvalue { ptr, i64 } %t62, 1
  store i64 %t63, ptr %t61
  %t65 = load i64, ptr %t61
  %t66 = call { { ptr, i64, i64 }, i32 } @npk_buffer_new(i64 %t65)
  %t67 = extractvalue { { ptr, i64, i64 }, i32 } %t66, 0
  store { ptr, i64, i64 } %t67, ptr %t68
  store i8 1, ptr %t69
  store { ptr, i64, i64 } %t67, ptr %t64
  store i8 1, ptr %t70
  %t71 = load i64, ptr %t61
  %t72 = insertvalue { i64, i64, i8 } zeroinitializer, i64 0, 0
  %t73 = insertvalue { i64, i64, i8 } %t72, i64 %t71, 1
  %t74 = insertvalue { i64, i64, i8 } %t73, i8 0, 2
  %t75 = extractvalue { i64, i64, i8 } %t74, 0
  %t76 = extractvalue { i64, i64, i8 } %t74, 1
  %t77 = extractvalue { i64, i64, i8 } %t74, 2
  %t78 = icmp ne i8 %t77, 0
  %t79 = icmp sgt i64 %t75, %t76
  %t80 = icmp sge i64 %t75, %t76
  %t81 = select i1 %t78, i1 %t79, i1 %t80
  %t82 = sub i64 %t76, 1
  %t83 = select i1 %t78, i64 %t76, i64 %t82
  store i64 %t83, ptr %t84
  %t86 = zext i1 %t81 to i8
  store i8 %t86, ptr %t85
  store i64 %t75, ptr %t87
  br label %fr.head14
fr.head14:
  %t88 = load i8, ptr %t85
  %t89 = icmp ne i8 %t88, 0
  br i1 %t89, label %fr.done17, label %fr.body15
fr.body15:
  %t90 = load i64, ptr %t87
  %t91 = getelementptr { ptr, i64, i64 }, ptr %t64, i32 0, i32 1
  %t92 = load i64, ptr %t91
  %t93 = icmp ult i64 %t90, %t92
  br i1 %t93, label %idx.ok19, label %idx.oob18
idx.oob18:
  call void @npk_chain_reset(i32 36)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok19:
  %t94 = getelementptr { ptr, i64, i64 }, ptr %t64, i32 0, i32 0
  %t95 = load ptr, ptr %t94
  %t96 = getelementptr i8, ptr %t95, i64 %t90
  %t97 = load { ptr, i64 }, ptr %t54
  %t98 = load i64, ptr %t87
  %t99 = extractvalue { ptr, i64 } %t97, 1
  %t100 = icmp ult i64 %t98, %t99
  br i1 %t100, label %idx.ok21, label %idx.oob20
idx.oob20:
  call void @npk_chain_reset(i32 36)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok21:
  %t101 = extractvalue { ptr, i64 } %t97, 0
  %t102 = getelementptr i8, ptr %t101, i64 %t98
  %t103 = load i8, ptr %t102
  store i8 %t103, ptr %t96
  br label %fr.incr16
fr.incr16:
  %t104 = load i64, ptr %t87
  %t105 = load i64, ptr %t84
  %t106 = icmp eq i64 %t104, %t105
  %t107 = zext i1 %t106 to i8
  store i8 %t107, ptr %t85
  %t108 = select i1 %t106, i64 0, i64 1
  %t109 = add i64 %t104, %t108
  store i64 %t109, ptr %t87
  br label %fr.head14
fr.done17:
  %t111 = getelementptr { ptr, i64, i64 }, ptr %t64, i32 0, i32 0
  %t112 = load ptr, ptr %t111
  %t113 = getelementptr { ptr, i64, i64 }, ptr %t64, i32 0, i32 1
  %t114 = load i64, ptr %t113
  %t115 = load i64, ptr %t61
  %t116 = icmp ule i64 0, %t115
  %t117 = icmp ule i64 %t115, %t114
  %t118 = and i1 %t116, %t117
  br i1 %t118, label %rng.ok23, label %rng.oob22
rng.oob22:
  call void @npk_chain_reset(i32 37)
  call void @npk_trap(i32 -4099)
  unreachable
rng.ok23:
  %t119 = getelementptr i8, ptr %t112, i64 0
  %t120 = sub i64 %t115, 0
  %t121 = insertvalue { ptr, i64 } zeroinitializer, ptr %t119, 0
  %t122 = insertvalue { ptr, i64 } %t121, i64 %t120, 1
  store { ptr, i64 } %t122, ptr %t110
  %t124 = load { { ptr, i64, i64 }, i32 }, ptr %t22
  %t125 = extractvalue { { ptr, i64, i64 }, i32 } %t124, 0
  %t126 = extractvalue { ptr, i64, i64 } %t125, 0
  %t127 = extractvalue { ptr, i64, i64 } %t125, 1
  %t128 = insertvalue { ptr, i64 } zeroinitializer, ptr %t126, 0
  %t129 = insertvalue { ptr, i64 } %t128, i64 %t127, 1
  store { ptr, i64 } %t129, ptr %t123
  %t131 = load { { ptr, i64, i64 }, i32 }, ptr %t38
  %t132 = extractvalue { { ptr, i64, i64 }, i32 } %t131, 0
  %t133 = extractvalue { ptr, i64, i64 } %t132, 0
  %t134 = extractvalue { ptr, i64, i64 } %t132, 1
  %t135 = insertvalue { ptr, i64 } zeroinitializer, ptr %t133, 0
  %t136 = insertvalue { ptr, i64 } %t135, i64 %t134, 1
  store { ptr, i64 } %t136, ptr %t130
  store [64 x i64] zeroinitializer, ptr %t137
  %t139 = load { ptr, i64 }, ptr %t123
  %t140 = icmp ule i64 0, 64
  %t141 = icmp ule i64 64, 64
  %t142 = and i1 %t140, %t141
  br i1 %t142, label %rng.ok25, label %rng.oob24
rng.oob24:
  call void @npk_chain_reset(i32 38)
  call void @npk_trap(i32 -4099)
  unreachable
rng.ok25:
  %t143 = getelementptr i64, ptr %t137, i64 0
  %t144 = sub i64 64, 0
  %t145 = insertvalue { ptr, i64 } zeroinitializer, ptr %t143, 0
  %t146 = insertvalue { ptr, i64 } %t145, i64 %t144, 1
  %t147 = call { i64, i32 } @"npk.seam_chunks.parse_job"({ ptr, i64 } %t139, { ptr, i64 } %t146)
  %t148 = extractvalue { i64, i32 } %t147, 0
  store i64 %t148, ptr %t138
  %t149 = load i64, ptr %t138
  %t150 = icmp slt i64 %t149, 1
  %t151 = zext i1 %t150 to i8
  %t152 = icmp ne i8 %t151, 0
  br i1 %t152, label %if.then26, label %if.done27
if.then26:
  ret i32 1
if.done27:
  store i32 1, ptr %t153
  %t154 = icmp ult i64 0, 64
  br i1 %t154, label %idx.ok31, label %idx.oob30
idx.oob30:
  call void @npk_chain_reset(i32 39)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok31:
  %t155 = getelementptr [64 x i64], ptr %t137, i64 0, i64 0
  %t156 = load i64, ptr %t155
  %t157 = icmp eq i64 %t156, 0
  %t158 = zext i1 %t157 to i8
  %t159 = icmp ne i8 %t158, 0
  br i1 %t159, label %if.then28, label %if.done29
if.then28:
  %t160 = load { ptr, i64 }, ptr %t110
  %t161 = icmp ule i64 0, 64
  %t162 = icmp ule i64 64, 64
  %t163 = and i1 %t161, %t162
  br i1 %t163, label %rng.ok33, label %rng.oob32
rng.oob32:
  call void @npk_chain_reset(i32 39)
  call void @npk_trap(i32 -4099)
  unreachable
rng.ok33:
  %t164 = getelementptr i64, ptr %t137, i64 0
  %t165 = sub i64 64, 0
  %t166 = insertvalue { ptr, i64 } zeroinitializer, ptr %t164, 0
  %t167 = insertvalue { ptr, i64 } %t166, i64 %t165, 1
  %t168 = load { ptr, i64 }, ptr %t130
  %t169 = load { ptr, i64 }, ptr %t0
  %t170 = extractvalue { ptr, i64 } %t169, 1
  %t171 = icmp ult i64 4, %t170
  br i1 %t171, label %idx.ok35, label %idx.oob34
idx.oob34:
  call void @npk_chain_reset(i32 39)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok35:
  %t172 = extractvalue { ptr, i64 } %t169, 0
  %t173 = getelementptr { ptr, i64, i64 }, ptr %t172, i64 4
  %t174 = load { ptr, i64, i64 }, ptr %t173
  %t175 = call { i32, i32 } @"npk.seam_chunks.seq"({ ptr, i64 } %t160, { ptr, i64 } %t167, { ptr, i64 } %t168, { ptr, i64, i64 } %t174)
  %t176 = extractvalue { i32, i32 } %t175, 0
  store i32 %t176, ptr %t153
  br label %if.done29
if.done29:
  %t177 = icmp ult i64 0, 64
  br i1 %t177, label %idx.ok39, label %idx.oob38
idx.oob38:
  call void @npk_chain_reset(i32 40)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok39:
  %t178 = getelementptr [64 x i64], ptr %t137, i64 0, i64 0
  %t179 = load i64, ptr %t178
  %t180 = icmp eq i64 %t179, 1
  %t181 = zext i1 %t180 to i8
  %t182 = icmp ne i8 %t181, 0
  br i1 %t182, label %if.then36, label %if.done37
if.then36:
  %t183 = load { ptr, i64 }, ptr %t110
  %t184 = icmp ule i64 0, 64
  %t185 = icmp ule i64 64, 64
  %t186 = and i1 %t184, %t185
  br i1 %t186, label %rng.ok41, label %rng.oob40
rng.oob40:
  call void @npk_chain_reset(i32 40)
  call void @npk_trap(i32 -4099)
  unreachable
rng.ok41:
  %t187 = getelementptr i64, ptr %t137, i64 0
  %t188 = sub i64 64, 0
  %t189 = insertvalue { ptr, i64 } zeroinitializer, ptr %t187, 0
  %t190 = insertvalue { ptr, i64 } %t189, i64 %t188, 1
  %t191 = load { ptr, i64 }, ptr %t0
  %t192 = extractvalue { ptr, i64 } %t191, 1
  %t193 = icmp ult i64 4, %t192
  br i1 %t193, label %idx.ok43, label %idx.oob42
idx.oob42:
  call void @npk_chain_reset(i32 40)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok43:
  %t194 = extractvalue { ptr, i64 } %t191, 0
  %t195 = getelementptr { ptr, i64, i64 }, ptr %t194, i64 4
  %t196 = load { ptr, i64, i64 }, ptr %t195
  %t197 = call { i32, i32 } @"npk.seam_chunks.crc_mode"({ ptr, i64 } %t183, { ptr, i64 } %t190, { ptr, i64, i64 } %t196)
  %t198 = extractvalue { i32, i32 } %t197, 0
  store i32 %t198, ptr %t153
  br label %if.done37
if.done37:
  %t199 = icmp ult i64 0, 64
  br i1 %t199, label %idx.ok47, label %idx.oob46
idx.oob46:
  call void @npk_chain_reset(i32 41)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok47:
  %t200 = getelementptr [64 x i64], ptr %t137, i64 0, i64 0
  %t201 = load i64, ptr %t200
  %t202 = icmp eq i64 %t201, 2
  %t203 = zext i1 %t202 to i8
  %t204 = icmp ne i8 %t203, 0
  br i1 %t204, label %if.then44, label %if.done45
if.then44:
  %t205 = icmp ule i64 0, 64
  %t206 = icmp ule i64 64, 64
  %t207 = and i1 %t205, %t206
  br i1 %t207, label %rng.ok49, label %rng.oob48
rng.oob48:
  call void @npk_chain_reset(i32 41)
  call void @npk_trap(i32 -4099)
  unreachable
rng.ok49:
  %t208 = getelementptr i64, ptr %t137, i64 0
  %t209 = sub i64 64, 0
  %t210 = insertvalue { ptr, i64 } zeroinitializer, ptr %t208, 0
  %t211 = insertvalue { ptr, i64 } %t210, i64 %t209, 1
  %t212 = load { ptr, i64 }, ptr %t0
  %t213 = extractvalue { ptr, i64 } %t212, 1
  %t214 = icmp ult i64 4, %t213
  br i1 %t214, label %idx.ok51, label %idx.oob50
idx.oob50:
  call void @npk_chain_reset(i32 41)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok51:
  %t215 = extractvalue { ptr, i64 } %t212, 0
  %t216 = getelementptr { ptr, i64, i64 }, ptr %t215, i64 4
  %t217 = load { ptr, i64, i64 }, ptr %t216
  %t218 = call { i32, i32 } @"npk.seam_chunks.fsize_mode"({ ptr, i64 } %t211, { ptr, i64, i64 } %t217)
  %t219 = extractvalue { i32, i32 } %t218, 0
  store i32 %t219, ptr %t153
  br label %if.done45
if.done45:
  %t220 = load i32, ptr %t153
  ret i32 %t220
}

define i32 @npk_failsafe(i32 %a0) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca i32
  store i32 %a0, ptr %t0
  %t1 = load i32, ptr %t0
  switch i32 %t1, label %pk3.arm3 [ i32 -4099, label %pk3.arm0 i32 -4110, label %pk3.arm1 i32 -4115, label %pk3.arm1 i32 -4119, label %pk3.arm1 i32 -4102, label %pk3.arm1 i32 -4103, label %pk3.arm1 i32 -4104, label %pk3.arm1 i32 -4105, label %pk3.arm1 i32 -4118, label %pk3.arm1 i32 -4120, label %pk3.arm1 i32 -4097, label %pk3.arm1 i32 -4098, label %pk3.arm1 i32 -4111, label %pk3.arm1 i32 663207493, label %pk3.arm2 i32 753037663, label %pk3.arm2 i32 127198843, label %pk3.arm2 i32 169809269, label %pk3.arm2 i32 554309339, label %pk3.arm2 i32 185484737, label %pk3.arm2 i32 453023225, label %pk3.arm2 i32 567623289, label %pk3.arm2 i32 439265189, label %pk3.arm2 i32 908901305, label %pk3.arm2 ]
pk3.arm0:
  %t2 = icmp sgt i32 71, 0
  br i1 %t2, label %ctr.ok0, label %ctr.bad1
ctr.bad1:
  call void @npk_chain_reset(i32 42)
  call void @npk_trap(i32 -4113)
  unreachable
ctr.ok0:
  ret i32 71
pk3.arm1:
  %t3 = icmp sgt i32 70, 0
  br i1 %t3, label %ctr.ok2, label %ctr.bad3
ctr.bad3:
  call void @npk_chain_reset(i32 43)
  call void @npk_trap(i32 -4113)
  unreachable
ctr.ok2:
  ret i32 70
pk3.arm2:
  %t4 = icmp sgt i32 72, 0
  br i1 %t4, label %ctr.ok4, label %ctr.bad5
ctr.bad5:
  call void @npk_chain_reset(i32 44)
  call void @npk_trap(i32 -4113)
  unreachable
ctr.ok4:
  ret i32 72
pk3.arm3:
  %t5 = icmp sgt i32 70, 0
  br i1 %t5, label %ctr.ok6, label %ctr.bad7
ctr.bad7:
  call void @npk_chain_reset(i32 45)
  call void @npk_trap(i32 -4113)
  unreachable
ctr.ok6:
  ret i32 70
pk3.done:
  ret i32 0
}

@"npk.png_chunks.IHDR" = constant i32 1229472850
@"npk.png_chunks.PLTE" = constant i32 1347179589
@"npk.png_chunks.IDAT" = constant i32 1229209940
@"npk.png_chunks.IEND" = constant i32 1229278788
@"npk.png_chunks.tRNS" = constant i32 1951551059
@"npk.png_chunks.cHRM" = constant i32 1665684045
@"npk.png_chunks.gAMA" = constant i32 1732332865
@"npk.png_chunks.iCCP" = constant i32 1766015824
@"npk.png_chunks.sBIT" = constant i32 1933723988
@"npk.png_chunks.sRGB" = constant i32 1934772034
@"npk.png_chunks.cICP" = constant i32 1665745744
@"npk.png_chunks.mDCV" = constant i32 1833190230
@"npk.png_chunks.cLLI" = constant i32 1665944649
@"npk.png_chunks.bKGD" = constant i32 1649100612
@"npk.png_chunks.hIST" = constant i32 1749635924
@"npk.png_chunks.pHYs" = constant i32 1883789683
@"npk.png_chunks.sPLT" = constant i32 1934642260
@"npk.png_chunks.eXIf" = constant i32 1700284774
@"npk.png_chunks.tIME" = constant i32 1950960965
@"npk.png_chunks.oFFs" = constant i32 1866876531
@"npk.png_chunks.tEXt" = constant i32 1950701684
@"npk.png_chunks.zTXt" = constant i32 2052348020
@"npk.png_chunks.iTXt" = constant i32 1767135348
@"npk.png_chunks.crc_table" = constant [256 x i32] [ i32 0, i32 1996959894, i32 3993919788, i32 2567524794, i32 124634137, i32 1886057615, i32 3915621685, i32 2657392035, i32 249268274, i32 2044508324, i32 3772115230, i32 2547177864, i32 162941995, i32 2125561021, i32 3887607047, i32 2428444049, i32 498536548, i32 1789927666, i32 4089016648, i32 2227061214, i32 450548861, i32 1843258603, i32 4107580753, i32 2211677639, i32 325883990, i32 1684777152, i32 4251122042, i32 2321926636, i32 335633487, i32 1661365465, i32 4195302755, i32 2366115317, i32 997073096, i32 1281953886, i32 3579855332, i32 2724688242, i32 1006888145, i32 1258607687, i32 3524101629, i32 2768942443, i32 901097722, i32 1119000684, i32 3686517206, i32 2898065728, i32 853044451, i32 1172266101, i32 3705015759, i32 2882616665, i32 651767980, i32 1373503546, i32 3369554304, i32 3218104598, i32 565507253, i32 1454621731, i32 3485111705, i32 3099436303, i32 671266974, i32 1594198024, i32 3322730930, i32 2970347812, i32 795835527, i32 1483230225, i32 3244367275, i32 3060149565, i32 1994146192, i32 31158534, i32 2563907772, i32 4023717930, i32 1907459465, i32 112637215, i32 2680153253, i32 3904427059, i32 2013776290, i32 251722036, i32 2517215374, i32 3775830040, i32 2137656763, i32 141376813, i32 2439277719, i32 3865271297, i32 1802195444, i32 476864866, i32 2238001368, i32 4066508878, i32 1812370925, i32 453092731, i32 2181625025, i32 4111451223, i32 1706088902, i32 314042704, i32 2344532202, i32 4240017532, i32 1658658271, i32 366619977, i32 2362670323, i32 4224994405, i32 1303535960, i32 984961486, i32 2747007092, i32 3569037538, i32 1256170817, i32 1037604311, i32 2765210733, i32 3554079995, i32 1131014506, i32 879679996, i32 2909243462, i32 3663771856, i32 1141124467, i32 855842277, i32 2852801631, i32 3708648649, i32 1342533948, i32 654459306, i32 3188396048, i32 3373015174, i32 1466479909, i32 544179635, i32 3110523913, i32 3462522015, i32 1591671054, i32 702138776, i32 2966460450, i32 3352799412, i32 1504918807, i32 783551873, i32 3082640443, i32 3233442989, i32 3988292384, i32 2596254646, i32 62317068, i32 1957810842, i32 3939845945, i32 2647816111, i32 81470997, i32 1943803523, i32 3814918930, i32 2489596804, i32 225274430, i32 2053790376, i32 3826175755, i32 2466906013, i32 167816743, i32 2097651377, i32 4027552580, i32 2265490386, i32 503444072, i32 1762050814, i32 4150417245, i32 2154129355, i32 426522225, i32 1852507879, i32 4275313526, i32 2312317920, i32 282753626, i32 1742555852, i32 4189708143, i32 2394877945, i32 397917763, i32 1622183637, i32 3604390888, i32 2714866558, i32 953729732, i32 1340076626, i32 3518719985, i32 2797360999, i32 1068828381, i32 1219638859, i32 3624741850, i32 2936675148, i32 906185462, i32 1090812512, i32 3747672003, i32 2825379669, i32 829329135, i32 1181335161, i32 3412177804, i32 3160834842, i32 628085408, i32 1382605366, i32 3423369109, i32 3138078467, i32 570562233, i32 1426400815, i32 3317316542, i32 2998733608, i32 733239954, i32 1555261956, i32 3268935591, i32 3050360625, i32 752459403, i32 1541320221, i32 2607071920, i32 3965973030, i32 1969922972, i32 40735498, i32 2617837225, i32 3943577151, i32 1913087877, i32 83908371, i32 2512341634, i32 3803740692, i32 2075208622, i32 213261112, i32 2463272603, i32 3855990285, i32 2094854071, i32 198958881, i32 2262029012, i32 4057260610, i32 1759359992, i32 534414190, i32 2176718541, i32 4139329115, i32 1873836001, i32 414664567, i32 2282248934, i32 4279200368, i32 1711684554, i32 285281116, i32 2405801727, i32 4167216745, i32 1634467795, i32 376229701, i32 2685067896, i32 3608007406, i32 1308918612, i32 956543938, i32 2808555105, i32 3495958263, i32 1231636301, i32 1047427035, i32 2932959818, i32 3654703836, i32 1088359270, i32 936918000, i32 2847714899, i32 3736837829, i32 1202900863, i32 817233897, i32 3183342108, i32 3401237130, i32 1404277552, i32 615818150, i32 3134207493, i32 3453421203, i32 1423857449, i32 601450431, i32 3009837614, i32 3294710456, i32 1567103746, i32 711928724, i32 3020668471, i32 3272380065, i32 1510334235, i32 755167117 ]
define { i32, i32 } @"npk.png_chunks.crc32"(i32 %a0, { ptr, i64 } %a1) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca i32
  %t1 = alloca { ptr, i64 }
  %t2 = alloca i32
  %t7 = alloca ptr
  %t8 = alloca i64
  %t9 = alloca i64
  %t10 = alloca i8
  store i32 %a0, ptr %t0
  store { ptr, i64 } %a1, ptr %t1
  %t3 = load i32, ptr %t0
  store i32 %t3, ptr %t2
  %t4 = load { ptr, i64 }, ptr %t1
  %t5 = extractvalue { ptr, i64 } %t4, 0
  %t6 = extractvalue { ptr, i64 } %t4, 1
  store ptr %t5, ptr %t7
  store i64 %t6, ptr %t8
  store i64 0, ptr %t9
  br label %fe.head0
fe.head0:
  %t11 = load i64, ptr %t9
  %t12 = load i64, ptr %t8
  %t13 = icmp ult i64 %t11, %t12
  br i1 %t13, label %fe.body1, label %fe.done3
fe.body1:
  %t14 = load ptr, ptr %t7
  %t15 = getelementptr i8, ptr %t14, i64 %t11
  %t16 = load i8, ptr %t15
  store i8 %t16, ptr %t10
  %t17 = load i32, ptr %t2
  %t18 = load i8, ptr %t10
  %t19 = zext i8 %t18 to i32
  %t20 = xor i32 %t17, %t19
  %t21 = and i32 %t20, 255
  %t22 = sext i32 %t21 to i64
  %t23 = icmp ult i64 %t22, 256
  br i1 %t23, label %idx.ok5, label %idx.oob4
idx.oob4:
  call void @npk_chain_reset(i32 46)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok5:
  %t24 = getelementptr [256 x i32], ptr @"npk.png_chunks.crc_table", i64 0, i64 %t22
  %t25 = load i32, ptr %t24
  %t26 = load i32, ptr %t2
  %t27 = lshr i32 %t26, 8
  %t28 = xor i32 %t25, %t27
  store i32 %t28, ptr %t2
  br label %fe.incr2
fe.incr2:
  %t29 = load i64, ptr %t9
  %t30 = add i64 %t29, 1
  store i64 %t30, ptr %t9
  br label %fe.head0
fe.done3:
  %t31 = load i32, ptr %t2
  %t32 = insertvalue { i32, i32 } zeroinitializer, i32 %t31, 0
  %t33 = insertvalue { i32, i32 } %t32, i32 0, 1
  ret { i32, i32 } %t33
}

define { i32, i32 } @"npk.png_chunks.be32"({ ptr, i64 } %a0, i64 %a1) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca { ptr, i64 }
  %t1 = alloca i64
  store { ptr, i64 } %a0, ptr %t0
  store i64 %a1, ptr %t1
  %t2 = load { ptr, i64 }, ptr %t0
  %t3 = load i64, ptr %t1
  %t4 = extractvalue { ptr, i64 } %t2, 1
  %t5 = icmp ult i64 %t3, %t4
  br i1 %t5, label %idx.ok1, label %idx.oob0
idx.oob0:
  call void @npk_chain_reset(i32 47)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok1:
  %t6 = extractvalue { ptr, i64 } %t2, 0
  %t7 = getelementptr i8, ptr %t6, i64 %t3
  %t8 = load i8, ptr %t7
  %t9 = zext i8 %t8 to i32
  %t10 = shl i32 %t9, 24
  %t11 = load { ptr, i64 }, ptr %t0
  %t12 = load i64, ptr %t1
  %t13 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t12, i64 1)
  %t14 = extractvalue { i64, i1 } %t13, 0
  %t15 = extractvalue { i64, i1 } %t13, 1
  br i1 %t15, label %ovf.trap2, label %ovf.ok3
ovf.trap2:
  call void @npk_chain_reset(i32 47)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok3:
  %t16 = extractvalue { ptr, i64 } %t11, 1
  %t17 = icmp ult i64 %t14, %t16
  br i1 %t17, label %idx.ok5, label %idx.oob4
idx.oob4:
  call void @npk_chain_reset(i32 47)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok5:
  %t18 = extractvalue { ptr, i64 } %t11, 0
  %t19 = getelementptr i8, ptr %t18, i64 %t14
  %t20 = load i8, ptr %t19
  %t21 = zext i8 %t20 to i32
  %t22 = shl i32 %t21, 16
  %t23 = or i32 %t10, %t22
  %t24 = load { ptr, i64 }, ptr %t0
  %t25 = load i64, ptr %t1
  %t26 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t25, i64 2)
  %t27 = extractvalue { i64, i1 } %t26, 0
  %t28 = extractvalue { i64, i1 } %t26, 1
  br i1 %t28, label %ovf.trap6, label %ovf.ok7
ovf.trap6:
  call void @npk_chain_reset(i32 48)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok7:
  %t29 = extractvalue { ptr, i64 } %t24, 1
  %t30 = icmp ult i64 %t27, %t29
  br i1 %t30, label %idx.ok9, label %idx.oob8
idx.oob8:
  call void @npk_chain_reset(i32 48)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok9:
  %t31 = extractvalue { ptr, i64 } %t24, 0
  %t32 = getelementptr i8, ptr %t31, i64 %t27
  %t33 = load i8, ptr %t32
  %t34 = zext i8 %t33 to i32
  %t35 = shl i32 %t34, 8
  %t36 = or i32 %t23, %t35
  %t37 = load { ptr, i64 }, ptr %t0
  %t38 = load i64, ptr %t1
  %t39 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t38, i64 3)
  %t40 = extractvalue { i64, i1 } %t39, 0
  %t41 = extractvalue { i64, i1 } %t39, 1
  br i1 %t41, label %ovf.trap10, label %ovf.ok11
ovf.trap10:
  call void @npk_chain_reset(i32 48)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok11:
  %t42 = extractvalue { ptr, i64 } %t37, 1
  %t43 = icmp ult i64 %t40, %t42
  br i1 %t43, label %idx.ok13, label %idx.oob12
idx.oob12:
  call void @npk_chain_reset(i32 48)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok13:
  %t44 = extractvalue { ptr, i64 } %t37, 0
  %t45 = getelementptr i8, ptr %t44, i64 %t40
  %t46 = load i8, ptr %t45
  %t47 = zext i8 %t46 to i32
  %t48 = or i32 %t36, %t47
  %t49 = insertvalue { i32, i32 } zeroinitializer, i32 %t48, 0
  %t50 = insertvalue { i32, i32 } %t49, i32 0, 1
  ret { i32, i32 } %t50
}

define { %"npk.png_chunks.Chunk", i32 } @"npk.png_chunks.header"({ ptr, i64 } %a0, i64 %a1) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca { ptr, i64 }
  %t1 = alloca i64
  %t13 = alloca i32
  store { ptr, i64 } %a0, ptr %t0
  store i64 %a1, ptr %t1
  %t2 = load { ptr, i64 }, ptr %t0
  %t3 = extractvalue { ptr, i64 } %t2, 1
  %t4 = load i64, ptr %t1
  %t5 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t3, i64 %t4)
  %t6 = extractvalue { i64, i1 } %t5, 0
  %t7 = extractvalue { i64, i1 } %t5, 1
  br i1 %t7, label %ovf.trap2, label %ovf.ok3
ovf.trap2:
  call void @npk_chain_reset(i32 49)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok3:
  %t8 = icmp slt i64 %t6, 8
  %t9 = zext i1 %t8 to i8
  %t10 = icmp ne i8 %t9, 0
  br i1 %t10, label %if.then0, label %if.done1
if.then0:
  call void @npk_chain_reset(i32 49)
  %t11 = insertvalue { %"npk.png_chunks.Chunk", i32 } zeroinitializer, %"npk.png_chunks.Chunk" zeroinitializer, 0
  %t12 = insertvalue { %"npk.png_chunks.Chunk", i32 } %t11, i32 908901305, 1
  ret { %"npk.png_chunks.Chunk", i32 } %t12
if.done1:
  %t14 = load { ptr, i64 }, ptr %t0
  %t15 = load i64, ptr %t1
  %t16 = call { i32, i32 } @"npk.png_chunks.be32"({ ptr, i64 } %t14, i64 %t15)
  %t17 = extractvalue { i32, i32 } %t16, 0
  store i32 %t17, ptr %t13
  %t18 = load i32, ptr %t13
  %t19 = icmp ugt i32 %t18, 2147483647
  %t20 = zext i1 %t19 to i8
  %t21 = icmp ne i8 %t20, 0
  br i1 %t21, label %if.then4, label %if.done5
if.then4:
  call void @npk_chain_reset(i32 50)
  %t22 = insertvalue { %"npk.png_chunks.Chunk", i32 } zeroinitializer, %"npk.png_chunks.Chunk" zeroinitializer, 0
  %t23 = insertvalue { %"npk.png_chunks.Chunk", i32 } %t22, i32 554309339, 1
  ret { %"npk.png_chunks.Chunk", i32 } %t23
if.done5:
  %t24 = load { ptr, i64 }, ptr %t0
  %t25 = load i64, ptr %t1
  %t26 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t25, i64 4)
  %t27 = extractvalue { i64, i1 } %t26, 0
  %t28 = extractvalue { i64, i1 } %t26, 1
  br i1 %t28, label %ovf.trap6, label %ovf.ok7
ovf.trap6:
  call void @npk_chain_reset(i32 51)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok7:
  %t29 = call { i32, i32 } @"npk.png_chunks.be32"({ ptr, i64 } %t24, i64 %t27)
  %t30 = extractvalue { i32, i32 } %t29, 0
  %t31 = insertvalue %"npk.png_chunks.Chunk" zeroinitializer, i32 %t30, 0
  %t32 = load i64, ptr %t1
  %t33 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t32, i64 8)
  %t34 = extractvalue { i64, i1 } %t33, 0
  %t35 = extractvalue { i64, i1 } %t33, 1
  br i1 %t35, label %ovf.trap8, label %ovf.ok9
ovf.trap8:
  call void @npk_chain_reset(i32 51)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok9:
  %t36 = insertvalue %"npk.png_chunks.Chunk" %t31, i64 %t34, 1
  %t37 = load i32, ptr %t13
  %t38 = zext i32 %t37 to i64
  %t39 = insertvalue %"npk.png_chunks.Chunk" %t36, i64 %t38, 2
  %t40 = insertvalue { %"npk.png_chunks.Chunk", i32 } zeroinitializer, %"npk.png_chunks.Chunk" %t39, 0
  %t41 = insertvalue { %"npk.png_chunks.Chunk", i32 } %t40, i32 0, 1
  ret { %"npk.png_chunks.Chunk", i32 } %t41
}

define { i32 } @"npk.png_chunks.check_crc"({ ptr, i64 } %a0, i64 %a1, i32 %a2) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca { ptr, i64 }
  %t1 = alloca i64
  %t2 = alloca i32
  store { ptr, i64 } %a0, ptr %t0
  store i64 %a1, ptr %t1
  store i32 %a2, ptr %t2
  %t3 = load { ptr, i64 }, ptr %t0
  %t4 = extractvalue { ptr, i64 } %t3, 1
  %t5 = load i64, ptr %t1
  %t6 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t4, i64 %t5)
  %t7 = extractvalue { i64, i1 } %t6, 0
  %t8 = extractvalue { i64, i1 } %t6, 1
  br i1 %t8, label %ovf.trap2, label %ovf.ok3
ovf.trap2:
  call void @npk_chain_reset(i32 52)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok3:
  %t9 = icmp slt i64 %t7, 4
  %t10 = zext i1 %t9 to i8
  %t11 = icmp ne i8 %t10, 0
  br i1 %t11, label %if.then0, label %if.done1
if.then0:
  call void @npk_chain_reset(i32 52)
  %t12 = insertvalue { i32 } zeroinitializer, i32 908901305, 0
  ret { i32 } %t12
if.done1:
  %t13 = load { ptr, i64 }, ptr %t0
  %t14 = load i64, ptr %t1
  %t15 = call { i32, i32 } @"npk.png_chunks.be32"({ ptr, i64 } %t13, i64 %t14)
  %t16 = extractvalue { i32, i32 } %t15, 0
  %t17 = load i32, ptr %t2
  %t18 = xor i32 %t17, 4294967295
  %t19 = icmp ne i32 %t16, %t18
  %t20 = zext i1 %t19 to i8
  %t21 = icmp ne i8 %t20, 0
  br i1 %t21, label %if.then4, label %if.done5
if.then4:
  call void @npk_chain_reset(i32 53)
  %t22 = insertvalue { i32 } zeroinitializer, i32 169809269, 0
  ret { i32 } %t22
if.done5:
  ret { i32 } { i32 0 }
}

define { i64, i32 } @"npk.png_chunks.checked_end"({ ptr, i64 } %a0, %"npk.png_chunks.Chunk" %a1) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca { ptr, i64 }
  %t1 = alloca %"npk.png_chunks.Chunk"
  %t16 = alloca i64
  %t24 = alloca i32
  store { ptr, i64 } %a0, ptr %t0
  store %"npk.png_chunks.Chunk" %a1, ptr %t1
  %t2 = load %"npk.png_chunks.Chunk", ptr %t1
  %t3 = extractvalue %"npk.png_chunks.Chunk" %t2, 2
  %t4 = load { ptr, i64 }, ptr %t0
  %t5 = extractvalue { ptr, i64 } %t4, 1
  %t6 = load %"npk.png_chunks.Chunk", ptr %t1
  %t7 = extractvalue %"npk.png_chunks.Chunk" %t6, 1
  %t8 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t5, i64 %t7)
  %t9 = extractvalue { i64, i1 } %t8, 0
  %t10 = extractvalue { i64, i1 } %t8, 1
  br i1 %t10, label %ovf.trap2, label %ovf.ok3
ovf.trap2:
  call void @npk_chain_reset(i32 54)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok3:
  %t11 = icmp sgt i64 %t3, %t9
  %t12 = zext i1 %t11 to i8
  %t13 = icmp ne i8 %t12, 0
  br i1 %t13, label %if.then0, label %if.done1
if.then0:
  call void @npk_chain_reset(i32 54)
  %t14 = insertvalue { i64, i32 } zeroinitializer, i64 0, 0
  %t15 = insertvalue { i64, i32 } %t14, i32 908901305, 1
  ret { i64, i32 } %t15
if.done1:
  %t17 = load %"npk.png_chunks.Chunk", ptr %t1
  %t18 = extractvalue %"npk.png_chunks.Chunk" %t17, 1
  %t19 = load %"npk.png_chunks.Chunk", ptr %t1
  %t20 = extractvalue %"npk.png_chunks.Chunk" %t19, 2
  %t21 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t18, i64 %t20)
  %t22 = extractvalue { i64, i1 } %t21, 0
  %t23 = extractvalue { i64, i1 } %t21, 1
  br i1 %t23, label %ovf.trap4, label %ovf.ok5
ovf.trap4:
  call void @npk_chain_reset(i32 55)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok5:
  store i64 %t22, ptr %t16
  %t25 = load { ptr, i64 }, ptr %t0
  %t26 = extractvalue { ptr, i64 } %t25, 0
  %t27 = extractvalue { ptr, i64 } %t25, 1
  %t28 = load %"npk.png_chunks.Chunk", ptr %t1
  %t29 = extractvalue %"npk.png_chunks.Chunk" %t28, 1
  %t30 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t29, i64 4)
  %t31 = extractvalue { i64, i1 } %t30, 0
  %t32 = extractvalue { i64, i1 } %t30, 1
  br i1 %t32, label %ovf.trap6, label %ovf.ok7
ovf.trap6:
  call void @npk_chain_reset(i32 56)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok7:
  %t33 = load i64, ptr %t16
  %t34 = icmp ule i64 %t31, %t33
  %t35 = icmp ule i64 %t33, %t27
  %t36 = and i1 %t34, %t35
  br i1 %t36, label %rng.ok9, label %rng.oob8
rng.oob8:
  call void @npk_chain_reset(i32 56)
  call void @npk_trap(i32 -4099)
  unreachable
rng.ok9:
  %t37 = getelementptr i8, ptr %t26, i64 %t31
  %t38 = sub i64 %t33, %t31
  %t39 = insertvalue { ptr, i64 } zeroinitializer, ptr %t37, 0
  %t40 = insertvalue { ptr, i64 } %t39, i64 %t38, 1
  %t41 = call { i32, i32 } @"npk.png_chunks.crc32"(i32 4294967295, { ptr, i64 } %t40)
  %t42 = extractvalue { i32, i32 } %t41, 0
  store i32 %t42, ptr %t24
  %t43 = load { ptr, i64 }, ptr %t0
  %t44 = load i64, ptr %t16
  %t45 = load i32, ptr %t24
  %t46 = call { i32 } @"npk.png_chunks.check_crc"({ ptr, i64 } %t43, i64 %t44, i32 %t45)
  %t47 = extractvalue { i32 } %t46, 0
  %t48 = icmp ne i32 %t47, 0
  br i1 %t48, label %relay.err10, label %relay.ok11
relay.err10:
  call void @npk_chain_push(i32 57)
  %t49 = insertvalue { i64, i32 } zeroinitializer, i64 0, 0
  %t50 = insertvalue { i64, i32 } %t49, i32 %t47, 1
  ret { i64, i32 } %t50
relay.ok11:
  %t51 = load i64, ptr %t16
  %t52 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t51, i64 4)
  %t53 = extractvalue { i64, i1 } %t52, 0
  %t54 = extractvalue { i64, i1 } %t52, 1
  br i1 %t54, label %ovf.trap12, label %ovf.ok13
ovf.trap12:
  call void @npk_chain_reset(i32 58)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok13:
  %t55 = insertvalue { i64, i32 } zeroinitializer, i64 %t53, 0
  %t56 = insertvalue { i64, i32 } %t55, i32 0, 1
  ret { i64, i32 } %t56
}

@"npk.png_chunks.signature" = constant [8 x i8] [ i8 137, i8 80, i8 78, i8 71, i8 13, i8 10, i8 26, i8 10 ]
define { %"npk.png_chunks.Ihdr", i32 } @"npk.png_chunks.parse_ihdr"({ ptr, i64 } %a0, %"npk.png_chunks.Chunk" %a1, %"npk.png_common.Limits" %a2) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca { ptr, i64 }
  %t1 = alloca %"npk.png_chunks.Chunk"
  %t2 = alloca %"npk.png_common.Limits"
  %t26 = alloca i64
  %t29 = alloca i32
  %t34 = alloca i32
  %t42 = alloca i8
  %t43 = alloca i8
  %t44 = alloca i8
  %t72 = alloca i32
  %t84 = alloca i32
  %t96 = alloca i8
  %t97 = alloca i8
  %t98 = alloca i8
  %t99 = alloca i8
  %t148 = alloca i8
  %t149 = alloca i8
  %t176 = alloca i8
  %t177 = alloca i8
  %t225 = alloca i64
  %t233 = alloca i8
  %t234 = alloca i8
  store { ptr, i64 } %a0, ptr %t0
  store %"npk.png_chunks.Chunk" %a1, ptr %t1
  store %"npk.png_common.Limits" %a2, ptr %t2
  %t3 = load %"npk.png_chunks.Chunk", ptr %t1
  %t4 = extractvalue %"npk.png_chunks.Chunk" %t3, 0
  %t5 = load i32, ptr @"npk.png_chunks.IHDR"
  %t6 = icmp ne i32 %t4, %t5
  %t7 = zext i1 %t6 to i8
  %t8 = icmp ne i8 %t7, 0
  br i1 %t8, label %if.then0, label %if.done1
if.then0:
  call void @npk_chain_reset(i32 59)
  %t9 = insertvalue { %"npk.png_chunks.Ihdr", i32 } zeroinitializer, %"npk.png_chunks.Ihdr" zeroinitializer, 0
  %t10 = insertvalue { %"npk.png_chunks.Ihdr", i32 } %t9, i32 185484737, 1
  ret { %"npk.png_chunks.Ihdr", i32 } %t10
if.done1:
  %t11 = load %"npk.png_chunks.Chunk", ptr %t1
  %t12 = extractvalue %"npk.png_chunks.Chunk" %t11, 2
  %t13 = icmp ne i64 %t12, 13
  %t14 = zext i1 %t13 to i8
  %t15 = icmp ne i8 %t14, 0
  br i1 %t15, label %if.then2, label %if.done3
if.then2:
  call void @npk_chain_reset(i32 60)
  %t16 = insertvalue { %"npk.png_chunks.Ihdr", i32 } zeroinitializer, %"npk.png_chunks.Ihdr" zeroinitializer, 0
  %t17 = insertvalue { %"npk.png_chunks.Ihdr", i32 } %t16, i32 753037663, 1
  ret { %"npk.png_chunks.Ihdr", i32 } %t17
if.done3:
  %t18 = load { ptr, i64 }, ptr %t0
  %t19 = load %"npk.png_chunks.Chunk", ptr %t1
  %t20 = call { i64, i32 } @"npk.png_chunks.checked_end"({ ptr, i64 } %t18, %"npk.png_chunks.Chunk" %t19)
  %t21 = extractvalue { i64, i32 } %t20, 0
  %t22 = extractvalue { i64, i32 } %t20, 1
  %t23 = icmp ne i32 %t22, 0
  br i1 %t23, label %relay.err4, label %relay.ok5
relay.err4:
  call void @npk_chain_push(i32 61)
  %t24 = insertvalue { %"npk.png_chunks.Ihdr", i32 } zeroinitializer, %"npk.png_chunks.Ihdr" zeroinitializer, 0
  %t25 = insertvalue { %"npk.png_chunks.Ihdr", i32 } %t24, i32 %t22, 1
  ret { %"npk.png_chunks.Ihdr", i32 } %t25
relay.ok5:
  %t27 = load %"npk.png_chunks.Chunk", ptr %t1
  %t28 = extractvalue %"npk.png_chunks.Chunk" %t27, 1
  store i64 %t28, ptr %t26
  %t30 = load { ptr, i64 }, ptr %t0
  %t31 = load i64, ptr %t26
  %t32 = call { i32, i32 } @"npk.png_chunks.be32"({ ptr, i64 } %t30, i64 %t31)
  %t33 = extractvalue { i32, i32 } %t32, 0
  store i32 %t33, ptr %t29
  %t35 = load { ptr, i64 }, ptr %t0
  %t36 = load i64, ptr %t26
  %t37 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t36, i64 4)
  %t38 = extractvalue { i64, i1 } %t37, 0
  %t39 = extractvalue { i64, i1 } %t37, 1
  br i1 %t39, label %ovf.trap6, label %ovf.ok7
ovf.trap6:
  call void @npk_chain_reset(i32 62)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok7:
  %t40 = call { i32, i32 } @"npk.png_chunks.be32"({ ptr, i64 } %t35, i64 %t38)
  %t41 = extractvalue { i32, i32 } %t40, 0
  store i32 %t41, ptr %t34
  %t45 = load i32, ptr %t29
  %t46 = icmp eq i32 %t45, 0
  %t47 = zext i1 %t46 to i8
  %t48 = icmp ne i8 %t47, 0
  store i8 1, ptr %t44
  br i1 %t48, label %sc.done15, label %sc.rhs14
sc.rhs14:
  %t49 = load i32, ptr %t34
  %t50 = icmp eq i32 %t49, 0
  %t51 = zext i1 %t50 to i8
  %t52 = icmp ne i8 %t51, 0
  %t53 = zext i1 %t52 to i8
  store i8 %t53, ptr %t44
  br label %sc.done15
sc.done15:
  %t54 = load i8, ptr %t44
  %t55 = icmp ne i8 %t54, 0
  store i8 1, ptr %t43
  br i1 %t55, label %sc.done13, label %sc.rhs12
sc.rhs12:
  %t56 = load i32, ptr %t29
  %t57 = icmp ugt i32 %t56, 2147483647
  %t58 = zext i1 %t57 to i8
  %t59 = icmp ne i8 %t58, 0
  %t60 = zext i1 %t59 to i8
  store i8 %t60, ptr %t43
  br label %sc.done13
sc.done13:
  %t61 = load i8, ptr %t43
  %t62 = icmp ne i8 %t61, 0
  store i8 1, ptr %t42
  br i1 %t62, label %sc.done11, label %sc.rhs10
sc.rhs10:
  %t63 = load i32, ptr %t34
  %t64 = icmp ugt i32 %t63, 2147483647
  %t65 = zext i1 %t64 to i8
  %t66 = icmp ne i8 %t65, 0
  %t67 = zext i1 %t66 to i8
  store i8 %t67, ptr %t42
  br label %sc.done11
sc.done11:
  %t68 = load i8, ptr %t42
  %t69 = icmp ne i8 %t68, 0
  br i1 %t69, label %if.then8, label %if.done9
if.then8:
  call void @npk_chain_reset(i32 63)
  %t70 = insertvalue { %"npk.png_chunks.Ihdr", i32 } zeroinitializer, %"npk.png_chunks.Ihdr" zeroinitializer, 0
  %t71 = insertvalue { %"npk.png_chunks.Ihdr", i32 } %t70, i32 753037663, 1
  ret { %"npk.png_chunks.Ihdr", i32 } %t71
if.done9:
  %t73 = load { ptr, i64 }, ptr %t0
  %t74 = load i64, ptr %t26
  %t75 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t74, i64 8)
  %t76 = extractvalue { i64, i1 } %t75, 0
  %t77 = extractvalue { i64, i1 } %t75, 1
  br i1 %t77, label %ovf.trap16, label %ovf.ok17
ovf.trap16:
  call void @npk_chain_reset(i32 64)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok17:
  %t78 = extractvalue { ptr, i64 } %t73, 1
  %t79 = icmp ult i64 %t76, %t78
  br i1 %t79, label %idx.ok19, label %idx.oob18
idx.oob18:
  call void @npk_chain_reset(i32 64)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok19:
  %t80 = extractvalue { ptr, i64 } %t73, 0
  %t81 = getelementptr i8, ptr %t80, i64 %t76
  %t82 = load i8, ptr %t81
  %t83 = zext i8 %t82 to i32
  store i32 %t83, ptr %t72
  %t85 = load { ptr, i64 }, ptr %t0
  %t86 = load i64, ptr %t26
  %t87 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t86, i64 9)
  %t88 = extractvalue { i64, i1 } %t87, 0
  %t89 = extractvalue { i64, i1 } %t87, 1
  br i1 %t89, label %ovf.trap20, label %ovf.ok21
ovf.trap20:
  call void @npk_chain_reset(i32 65)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok21:
  %t90 = extractvalue { ptr, i64 } %t85, 1
  %t91 = icmp ult i64 %t88, %t90
  br i1 %t91, label %idx.ok23, label %idx.oob22
idx.oob22:
  call void @npk_chain_reset(i32 65)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok23:
  %t92 = extractvalue { ptr, i64 } %t85, 0
  %t93 = getelementptr i8, ptr %t92, i64 %t88
  %t94 = load i8, ptr %t93
  %t95 = zext i8 %t94 to i32
  store i32 %t95, ptr %t84
  %t100 = load i32, ptr %t72
  %t101 = icmp ne i32 %t100, 1
  %t102 = zext i1 %t101 to i8
  %t103 = icmp ne i8 %t102, 0
  store i8 0, ptr %t99
  br i1 %t103, label %sc.rhs32, label %sc.done33
sc.rhs32:
  %t104 = load i32, ptr %t72
  %t105 = icmp ne i32 %t104, 2
  %t106 = zext i1 %t105 to i8
  %t107 = icmp ne i8 %t106, 0
  %t108 = zext i1 %t107 to i8
  store i8 %t108, ptr %t99
  br label %sc.done33
sc.done33:
  %t109 = load i8, ptr %t99
  %t110 = icmp ne i8 %t109, 0
  store i8 0, ptr %t98
  br i1 %t110, label %sc.rhs30, label %sc.done31
sc.rhs30:
  %t111 = load i32, ptr %t72
  %t112 = icmp ne i32 %t111, 4
  %t113 = zext i1 %t112 to i8
  %t114 = icmp ne i8 %t113, 0
  %t115 = zext i1 %t114 to i8
  store i8 %t115, ptr %t98
  br label %sc.done31
sc.done31:
  %t116 = load i8, ptr %t98
  %t117 = icmp ne i8 %t116, 0
  store i8 0, ptr %t97
  br i1 %t117, label %sc.rhs28, label %sc.done29
sc.rhs28:
  %t118 = load i32, ptr %t72
  %t119 = icmp ne i32 %t118, 8
  %t120 = zext i1 %t119 to i8
  %t121 = icmp ne i8 %t120, 0
  %t122 = zext i1 %t121 to i8
  store i8 %t122, ptr %t97
  br label %sc.done29
sc.done29:
  %t123 = load i8, ptr %t97
  %t124 = icmp ne i8 %t123, 0
  store i8 0, ptr %t96
  br i1 %t124, label %sc.rhs26, label %sc.done27
sc.rhs26:
  %t125 = load i32, ptr %t72
  %t126 = icmp ne i32 %t125, 16
  %t127 = zext i1 %t126 to i8
  %t128 = icmp ne i8 %t127, 0
  %t129 = zext i1 %t128 to i8
  store i8 %t129, ptr %t96
  br label %sc.done27
sc.done27:
  %t130 = load i8, ptr %t96
  %t131 = icmp ne i8 %t130, 0
  br i1 %t131, label %if.then24, label %if.done25
if.then24:
  call void @npk_chain_reset(i32 66)
  %t132 = insertvalue { %"npk.png_chunks.Ihdr", i32 } zeroinitializer, %"npk.png_chunks.Ihdr" zeroinitializer, 0
  %t133 = insertvalue { %"npk.png_chunks.Ihdr", i32 } %t132, i32 753037663, 1
  ret { %"npk.png_chunks.Ihdr", i32 } %t133
if.done25:
  %t134 = load i32, ptr %t84
  %t135 = icmp eq i32 %t134, 3
  %t136 = zext i1 %t135 to i8
  %t137 = icmp ne i8 %t136, 0
  br i1 %t137, label %if.then34, label %if.else36
if.then34:
  %t138 = load i32, ptr %t72
  %t139 = icmp eq i32 %t138, 16
  %t140 = zext i1 %t139 to i8
  %t141 = icmp ne i8 %t140, 0
  br i1 %t141, label %if.then37, label %if.done38
if.then37:
  call void @npk_chain_reset(i32 67)
  %t142 = insertvalue { %"npk.png_chunks.Ihdr", i32 } zeroinitializer, %"npk.png_chunks.Ihdr" zeroinitializer, 0
  %t143 = insertvalue { %"npk.png_chunks.Ihdr", i32 } %t142, i32 753037663, 1
  ret { %"npk.png_chunks.Ihdr", i32 } %t143
if.done38:
  br label %if.done35
if.else36:
  %t144 = load i32, ptr %t84
  %t145 = icmp ne i32 %t144, 0
  %t146 = zext i1 %t145 to i8
  %t147 = icmp ne i8 %t146, 0
  br i1 %t147, label %if.then39, label %if.done40
if.then39:
  %t150 = load i32, ptr %t84
  %t151 = icmp ne i32 %t150, 2
  %t152 = zext i1 %t151 to i8
  %t153 = icmp ne i8 %t152, 0
  store i8 0, ptr %t149
  br i1 %t153, label %sc.rhs45, label %sc.done46
sc.rhs45:
  %t154 = load i32, ptr %t84
  %t155 = icmp ne i32 %t154, 4
  %t156 = zext i1 %t155 to i8
  %t157 = icmp ne i8 %t156, 0
  %t158 = zext i1 %t157 to i8
  store i8 %t158, ptr %t149
  br label %sc.done46
sc.done46:
  %t159 = load i8, ptr %t149
  %t160 = icmp ne i8 %t159, 0
  store i8 0, ptr %t148
  br i1 %t160, label %sc.rhs43, label %sc.done44
sc.rhs43:
  %t161 = load i32, ptr %t84
  %t162 = icmp ne i32 %t161, 6
  %t163 = zext i1 %t162 to i8
  %t164 = icmp ne i8 %t163, 0
  %t165 = zext i1 %t164 to i8
  store i8 %t165, ptr %t148
  br label %sc.done44
sc.done44:
  %t166 = load i8, ptr %t148
  %t167 = icmp ne i8 %t166, 0
  br i1 %t167, label %if.then41, label %if.done42
if.then41:
  call void @npk_chain_reset(i32 68)
  %t168 = insertvalue { %"npk.png_chunks.Ihdr", i32 } zeroinitializer, %"npk.png_chunks.Ihdr" zeroinitializer, 0
  %t169 = insertvalue { %"npk.png_chunks.Ihdr", i32 } %t168, i32 753037663, 1
  ret { %"npk.png_chunks.Ihdr", i32 } %t169
if.done42:
  %t170 = load i32, ptr %t72
  %t171 = icmp slt i32 %t170, 8
  %t172 = zext i1 %t171 to i8
  %t173 = icmp ne i8 %t172, 0
  br i1 %t173, label %if.then47, label %if.done48
if.then47:
  call void @npk_chain_reset(i32 69)
  %t174 = insertvalue { %"npk.png_chunks.Ihdr", i32 } zeroinitializer, %"npk.png_chunks.Ihdr" zeroinitializer, 0
  %t175 = insertvalue { %"npk.png_chunks.Ihdr", i32 } %t174, i32 753037663, 1
  ret { %"npk.png_chunks.Ihdr", i32 } %t175
if.done48:
  br label %if.done40
if.done40:
  br label %if.done35
if.done35:
  %t178 = load { ptr, i64 }, ptr %t0
  %t179 = load i64, ptr %t26
  %t180 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t179, i64 10)
  %t181 = extractvalue { i64, i1 } %t180, 0
  %t182 = extractvalue { i64, i1 } %t180, 1
  br i1 %t182, label %ovf.trap55, label %ovf.ok56
ovf.trap55:
  call void @npk_chain_reset(i32 70)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok56:
  %t183 = extractvalue { ptr, i64 } %t178, 1
  %t184 = icmp ult i64 %t181, %t183
  br i1 %t184, label %idx.ok58, label %idx.oob57
idx.oob57:
  call void @npk_chain_reset(i32 70)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok58:
  %t185 = extractvalue { ptr, i64 } %t178, 0
  %t186 = getelementptr i8, ptr %t185, i64 %t181
  %t187 = load i8, ptr %t186
  %t188 = icmp ne i8 %t187, 0
  %t189 = zext i1 %t188 to i8
  %t190 = icmp ne i8 %t189, 0
  store i8 1, ptr %t177
  br i1 %t190, label %sc.done54, label %sc.rhs53
sc.rhs53:
  %t191 = load { ptr, i64 }, ptr %t0
  %t192 = load i64, ptr %t26
  %t193 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t192, i64 11)
  %t194 = extractvalue { i64, i1 } %t193, 0
  %t195 = extractvalue { i64, i1 } %t193, 1
  br i1 %t195, label %ovf.trap59, label %ovf.ok60
ovf.trap59:
  call void @npk_chain_reset(i32 70)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok60:
  %t196 = extractvalue { ptr, i64 } %t191, 1
  %t197 = icmp ult i64 %t194, %t196
  br i1 %t197, label %idx.ok62, label %idx.oob61
idx.oob61:
  call void @npk_chain_reset(i32 70)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok62:
  %t198 = extractvalue { ptr, i64 } %t191, 0
  %t199 = getelementptr i8, ptr %t198, i64 %t194
  %t200 = load i8, ptr %t199
  %t201 = icmp ne i8 %t200, 0
  %t202 = zext i1 %t201 to i8
  %t203 = icmp ne i8 %t202, 0
  %t204 = zext i1 %t203 to i8
  store i8 %t204, ptr %t177
  br label %sc.done54
sc.done54:
  %t205 = load i8, ptr %t177
  %t206 = icmp ne i8 %t205, 0
  store i8 1, ptr %t176
  br i1 %t206, label %sc.done52, label %sc.rhs51
sc.rhs51:
  %t207 = load { ptr, i64 }, ptr %t0
  %t208 = load i64, ptr %t26
  %t209 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t208, i64 12)
  %t210 = extractvalue { i64, i1 } %t209, 0
  %t211 = extractvalue { i64, i1 } %t209, 1
  br i1 %t211, label %ovf.trap63, label %ovf.ok64
ovf.trap63:
  call void @npk_chain_reset(i32 70)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok64:
  %t212 = extractvalue { ptr, i64 } %t207, 1
  %t213 = icmp ult i64 %t210, %t212
  br i1 %t213, label %idx.ok66, label %idx.oob65
idx.oob65:
  call void @npk_chain_reset(i32 70)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok66:
  %t214 = extractvalue { ptr, i64 } %t207, 0
  %t215 = getelementptr i8, ptr %t214, i64 %t210
  %t216 = load i8, ptr %t215
  %t217 = icmp ugt i8 %t216, 1
  %t218 = zext i1 %t217 to i8
  %t219 = icmp ne i8 %t218, 0
  %t220 = zext i1 %t219 to i8
  store i8 %t220, ptr %t176
  br label %sc.done52
sc.done52:
  %t221 = load i8, ptr %t176
  %t222 = icmp ne i8 %t221, 0
  br i1 %t222, label %if.then49, label %if.done50
if.then49:
  call void @npk_chain_reset(i32 70)
  %t223 = insertvalue { %"npk.png_chunks.Ihdr", i32 } zeroinitializer, %"npk.png_chunks.Ihdr" zeroinitializer, 0
  %t224 = insertvalue { %"npk.png_chunks.Ihdr", i32 } %t223, i32 753037663, 1
  ret { %"npk.png_chunks.Ihdr", i32 } %t224
if.done50:
  %t226 = load i32, ptr %t29
  %t227 = zext i32 %t226 to i64
  %t228 = load i32, ptr %t34
  %t229 = zext i32 %t228 to i64
  %t230 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %t227, i64 %t229)
  %t231 = extractvalue { i64, i1 } %t230, 0
  %t232 = extractvalue { i64, i1 } %t230, 1
  br i1 %t232, label %ovf.trap67, label %ovf.ok68
ovf.trap67:
  call void @npk_chain_reset(i32 71)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok68:
  store i64 %t231, ptr %t225
  %t235 = load i32, ptr %t29
  %t236 = zext i32 %t235 to i64
  %t237 = load %"npk.png_common.Limits", ptr %t2
  %t238 = extractvalue %"npk.png_common.Limits" %t237, 0
  %t239 = sext i32 %t238 to i64
  %t240 = icmp sgt i64 %t236, %t239
  %t241 = zext i1 %t240 to i8
  %t242 = icmp ne i8 %t241, 0
  store i8 1, ptr %t234
  br i1 %t242, label %sc.done74, label %sc.rhs73
sc.rhs73:
  %t243 = load i32, ptr %t34
  %t244 = zext i32 %t243 to i64
  %t245 = load %"npk.png_common.Limits", ptr %t2
  %t246 = extractvalue %"npk.png_common.Limits" %t245, 0
  %t247 = sext i32 %t246 to i64
  %t248 = icmp sgt i64 %t244, %t247
  %t249 = zext i1 %t248 to i8
  %t250 = icmp ne i8 %t249, 0
  %t251 = zext i1 %t250 to i8
  store i8 %t251, ptr %t234
  br label %sc.done74
sc.done74:
  %t252 = load i8, ptr %t234
  %t253 = icmp ne i8 %t252, 0
  store i8 1, ptr %t233
  br i1 %t253, label %sc.done72, label %sc.rhs71
sc.rhs71:
  %t254 = load i64, ptr %t225
  %t255 = load %"npk.png_common.Limits", ptr %t2
  %t256 = extractvalue %"npk.png_common.Limits" %t255, 1
  %t257 = icmp sgt i64 %t254, %t256
  %t258 = zext i1 %t257 to i8
  %t259 = icmp ne i8 %t258, 0
  %t260 = zext i1 %t259 to i8
  store i8 %t260, ptr %t233
  br label %sc.done72
sc.done72:
  %t261 = load i8, ptr %t233
  %t262 = icmp ne i8 %t261, 0
  br i1 %t262, label %if.then69, label %if.done70
if.then69:
  call void @npk_chain_reset(i32 72)
  %t263 = insertvalue { %"npk.png_chunks.Ihdr", i32 } zeroinitializer, %"npk.png_chunks.Ihdr" zeroinitializer, 0
  %t264 = insertvalue { %"npk.png_chunks.Ihdr", i32 } %t263, i32 127198843, 1
  ret { %"npk.png_chunks.Ihdr", i32 } %t264
if.done70:
  %t265 = load i32, ptr %t29
  %t266 = insertvalue %"npk.png_chunks.Ihdr" zeroinitializer, i32 %t265, 0
  %t267 = load i32, ptr %t34
  %t268 = insertvalue %"npk.png_chunks.Ihdr" %t266, i32 %t267, 1
  %t269 = load i32, ptr %t72
  %t270 = insertvalue %"npk.png_chunks.Ihdr" %t268, i32 %t269, 2
  %t271 = load i32, ptr %t84
  %t272 = insertvalue %"npk.png_chunks.Ihdr" %t270, i32 %t271, 3
  %t273 = load { ptr, i64 }, ptr %t0
  %t274 = load i64, ptr %t26
  %t275 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t274, i64 12)
  %t276 = extractvalue { i64, i1 } %t275, 0
  %t277 = extractvalue { i64, i1 } %t275, 1
  br i1 %t277, label %ovf.trap75, label %ovf.ok76
ovf.trap75:
  call void @npk_chain_reset(i32 73)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok76:
  %t278 = extractvalue { ptr, i64 } %t273, 1
  %t279 = icmp ult i64 %t276, %t278
  br i1 %t279, label %idx.ok78, label %idx.oob77
idx.oob77:
  call void @npk_chain_reset(i32 73)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok78:
  %t280 = extractvalue { ptr, i64 } %t273, 0
  %t281 = getelementptr i8, ptr %t280, i64 %t276
  %t282 = load i8, ptr %t281
  %t283 = zext i8 %t282 to i32
  %t284 = insertvalue %"npk.png_chunks.Ihdr" %t272, i32 %t283, 4
  %t285 = insertvalue { %"npk.png_chunks.Ihdr", i32 } zeroinitializer, %"npk.png_chunks.Ihdr" %t284, 0
  %t286 = insertvalue { %"npk.png_chunks.Ihdr", i32 } %t285, i32 0, 1
  ret { %"npk.png_chunks.Ihdr", i32 } %t286
}

define { i32, i32 } @"npk.png_chunks.channels"(i32 %a0) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca i32
  store i32 %a0, ptr %t0
  %t1 = load i32, ptr %t0
  switch i32 %t1, label %pk4.arm3 [ i32 2, label %pk4.arm0 i32 4, label %pk4.arm1 i32 6, label %pk4.arm2 ]
pk4.arm0:
  %t2 = insertvalue { i32, i32 } zeroinitializer, i32 3, 0
  %t3 = insertvalue { i32, i32 } %t2, i32 0, 1
  ret { i32, i32 } %t3
pk4.arm1:
  %t4 = insertvalue { i32, i32 } zeroinitializer, i32 2, 0
  %t5 = insertvalue { i32, i32 } %t4, i32 0, 1
  ret { i32, i32 } %t5
pk4.arm2:
  %t6 = insertvalue { i32, i32 } zeroinitializer, i32 4, 0
  %t7 = insertvalue { i32, i32 } %t6, i32 0, 1
  ret { i32, i32 } %t7
pk4.arm3:
  %t8 = insertvalue { i32, i32 } zeroinitializer, i32 1, 0
  %t9 = insertvalue { i32, i32 } %t8, i32 0, 1
  ret { i32, i32 } %t9
pk4.done:
  ret { i32, i32 } zeroinitializer
}

@"npk.png_chunks.x0" = constant [8 x i32] [ i32 0, i32 0, i32 4, i32 0, i32 2, i32 0, i32 1, i32 0 ]
@"npk.png_chunks.y0" = constant [8 x i32] [ i32 0, i32 0, i32 0, i32 4, i32 0, i32 2, i32 0, i32 1 ]
@"npk.png_chunks.dx" = constant [8 x i32] [ i32 1, i32 8, i32 8, i32 4, i32 4, i32 2, i32 2, i32 1 ]
@"npk.png_chunks.dy" = constant [8 x i32] [ i32 1, i32 8, i32 8, i32 8, i32 4, i32 4, i32 2, i32 2 ]
define { i64, i32 } @"npk.png_chunks.measure"(%"npk.png_chunks.Ihdr" %a0) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca %"npk.png_chunks.Ihdr"
  %t1 = alloca i64
  %t12 = alloca i32
  %t13 = alloca i32
  %t19 = alloca i64
  %t34 = alloca i32
  %t35 = alloca i8
  %t37 = alloca i32
  %t40 = alloca i8
  %t64 = alloca i64
  %t95 = alloca i64
  %t126 = alloca i64
  store %"npk.png_chunks.Ihdr" %a0, ptr %t0
  %t2 = load %"npk.png_chunks.Ihdr", ptr %t0
  %t3 = extractvalue %"npk.png_chunks.Ihdr" %t2, 3
  %t4 = call { i32, i32 } @"npk.png_chunks.channels"(i32 %t3)
  %t5 = extractvalue { i32, i32 } %t4, 0
  %t6 = load %"npk.png_chunks.Ihdr", ptr %t0
  %t7 = extractvalue %"npk.png_chunks.Ihdr" %t6, 2
  %t8 = call { i32, i1 } @llvm.smul.with.overflow.i32(i32 %t5, i32 %t7)
  %t9 = extractvalue { i32, i1 } %t8, 0
  %t10 = extractvalue { i32, i1 } %t8, 1
  br i1 %t10, label %ovf.trap0, label %ovf.ok1
ovf.trap0:
  call void @npk_chain_reset(i32 74)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok1:
  %t11 = sext i32 %t9 to i64
  store i64 %t11, ptr %t1
  store i32 0, ptr %t12
  store i32 1, ptr %t13
  %t14 = load %"npk.png_chunks.Ihdr", ptr %t0
  %t15 = extractvalue %"npk.png_chunks.Ihdr" %t14, 4
  %t16 = icmp eq i32 %t15, 1
  %t17 = zext i1 %t16 to i8
  %t18 = icmp ne i8 %t17, 0
  br i1 %t18, label %if.then2, label %if.done3
if.then2:
  store i32 1, ptr %t12
  store i32 8, ptr %t13
  br label %if.done3
if.done3:
  store i64 0, ptr %t19
  %t20 = load i32, ptr %t12
  %t21 = load i32, ptr %t13
  %t22 = insertvalue { i32, i32, i8 } zeroinitializer, i32 %t20, 0
  %t23 = insertvalue { i32, i32, i8 } %t22, i32 %t21, 1
  %t24 = insertvalue { i32, i32, i8 } %t23, i8 0, 2
  %t25 = extractvalue { i32, i32, i8 } %t24, 0
  %t26 = extractvalue { i32, i32, i8 } %t24, 1
  %t27 = extractvalue { i32, i32, i8 } %t24, 2
  %t28 = icmp ne i8 %t27, 0
  %t29 = icmp sgt i32 %t25, %t26
  %t30 = icmp sge i32 %t25, %t26
  %t31 = select i1 %t28, i1 %t29, i1 %t30
  %t32 = sub i32 %t26, 1
  %t33 = select i1 %t28, i32 %t26, i32 %t32
  store i32 %t33, ptr %t34
  %t36 = zext i1 %t31 to i8
  store i8 %t36, ptr %t35
  store i32 %t25, ptr %t37
  br label %fr.head4
fr.head4:
  %t38 = load i8, ptr %t35
  %t39 = icmp ne i8 %t38, 0
  br i1 %t39, label %fr.done7, label %fr.body5
fr.body5:
  %t41 = load %"npk.png_chunks.Ihdr", ptr %t0
  %t42 = extractvalue %"npk.png_chunks.Ihdr" %t41, 0
  %t43 = load i32, ptr %t37
  %t44 = sext i32 %t43 to i64
  %t45 = icmp ult i64 %t44, 8
  br i1 %t45, label %idx.ok13, label %idx.oob12
idx.oob12:
  call void @npk_chain_reset(i32 75)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok13:
  %t46 = getelementptr [8 x i32], ptr @"npk.png_chunks.x0", i64 0, i64 %t44
  %t47 = load i32, ptr %t46
  %t48 = icmp sgt i32 %t42, %t47
  %t49 = zext i1 %t48 to i8
  %t50 = icmp ne i8 %t49, 0
  store i8 0, ptr %t40
  br i1 %t50, label %sc.rhs10, label %sc.done11
sc.rhs10:
  %t51 = load %"npk.png_chunks.Ihdr", ptr %t0
  %t52 = extractvalue %"npk.png_chunks.Ihdr" %t51, 1
  %t53 = load i32, ptr %t37
  %t54 = sext i32 %t53 to i64
  %t55 = icmp ult i64 %t54, 8
  br i1 %t55, label %idx.ok15, label %idx.oob14
idx.oob14:
  call void @npk_chain_reset(i32 75)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok15:
  %t56 = getelementptr [8 x i32], ptr @"npk.png_chunks.y0", i64 0, i64 %t54
  %t57 = load i32, ptr %t56
  %t58 = icmp sgt i32 %t52, %t57
  %t59 = zext i1 %t58 to i8
  %t60 = icmp ne i8 %t59, 0
  %t61 = zext i1 %t60 to i8
  store i8 %t61, ptr %t40
  br label %sc.done11
sc.done11:
  %t62 = load i8, ptr %t40
  %t63 = icmp ne i8 %t62, 0
  br i1 %t63, label %if.then8, label %if.done9
if.then8:
  %t65 = load %"npk.png_chunks.Ihdr", ptr %t0
  %t66 = extractvalue %"npk.png_chunks.Ihdr" %t65, 0
  %t67 = load i32, ptr %t37
  %t68 = sext i32 %t67 to i64
  %t69 = icmp ult i64 %t68, 8
  br i1 %t69, label %idx.ok17, label %idx.oob16
idx.oob16:
  call void @npk_chain_reset(i32 76)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok17:
  %t70 = getelementptr [8 x i32], ptr @"npk.png_chunks.x0", i64 0, i64 %t68
  %t71 = load i32, ptr %t70
  %t72 = call { i32, i1 } @llvm.ssub.with.overflow.i32(i32 %t66, i32 %t71)
  %t73 = extractvalue { i32, i1 } %t72, 0
  %t74 = extractvalue { i32, i1 } %t72, 1
  br i1 %t74, label %ovf.trap18, label %ovf.ok19
ovf.trap18:
  call void @npk_chain_reset(i32 76)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok19:
  %t75 = call { i32, i1 } @llvm.ssub.with.overflow.i32(i32 %t73, i32 1)
  %t76 = extractvalue { i32, i1 } %t75, 0
  %t77 = extractvalue { i32, i1 } %t75, 1
  br i1 %t77, label %ovf.trap20, label %ovf.ok21
ovf.trap20:
  call void @npk_chain_reset(i32 76)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok21:
  %t78 = load i32, ptr %t37
  %t79 = sext i32 %t78 to i64
  %t80 = icmp ult i64 %t79, 8
  br i1 %t80, label %idx.ok23, label %idx.oob22
idx.oob22:
  call void @npk_chain_reset(i32 76)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok23:
  %t81 = getelementptr [8 x i32], ptr @"npk.png_chunks.dx", i64 0, i64 %t79
  %t82 = load i32, ptr %t81
  %t83 = icmp eq i32 %t82, 0
  br i1 %t83, label %div.zero26, label %div.chk25
div.zero26:
  call void @npk_chain_reset(i32 76)
  call void @npk_trap(i32 -4097)
  unreachable
div.chk25:
  %t84 = sub i32 0, %t76
  %t85 = icmp eq i32 %t76, %t84
  %t86 = icmp ne i32 %t76, 0
  %t87 = and i1 %t85, %t86
  %t88 = icmp eq i32 %t82, -1
  %t89 = and i1 %t87, %t88
  br i1 %t89, label %div.min27, label %div.ok24
div.min27:
  call void @npk_chain_reset(i32 76)
  call void @npk_trap(i32 -4098)
  unreachable
div.ok24:
  %t90 = sdiv i32 %t76, %t82
  %t91 = call { i32, i1 } @llvm.sadd.with.overflow.i32(i32 %t90, i32 1)
  %t92 = extractvalue { i32, i1 } %t91, 0
  %t93 = extractvalue { i32, i1 } %t91, 1
  br i1 %t93, label %ovf.trap28, label %ovf.ok29
ovf.trap28:
  call void @npk_chain_reset(i32 76)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok29:
  %t94 = sext i32 %t92 to i64
  store i64 %t94, ptr %t64
  %t96 = load %"npk.png_chunks.Ihdr", ptr %t0
  %t97 = extractvalue %"npk.png_chunks.Ihdr" %t96, 1
  %t98 = load i32, ptr %t37
  %t99 = sext i32 %t98 to i64
  %t100 = icmp ult i64 %t99, 8
  br i1 %t100, label %idx.ok31, label %idx.oob30
idx.oob30:
  call void @npk_chain_reset(i32 77)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok31:
  %t101 = getelementptr [8 x i32], ptr @"npk.png_chunks.y0", i64 0, i64 %t99
  %t102 = load i32, ptr %t101
  %t103 = call { i32, i1 } @llvm.ssub.with.overflow.i32(i32 %t97, i32 %t102)
  %t104 = extractvalue { i32, i1 } %t103, 0
  %t105 = extractvalue { i32, i1 } %t103, 1
  br i1 %t105, label %ovf.trap32, label %ovf.ok33
ovf.trap32:
  call void @npk_chain_reset(i32 77)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok33:
  %t106 = call { i32, i1 } @llvm.ssub.with.overflow.i32(i32 %t104, i32 1)
  %t107 = extractvalue { i32, i1 } %t106, 0
  %t108 = extractvalue { i32, i1 } %t106, 1
  br i1 %t108, label %ovf.trap34, label %ovf.ok35
ovf.trap34:
  call void @npk_chain_reset(i32 77)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok35:
  %t109 = load i32, ptr %t37
  %t110 = sext i32 %t109 to i64
  %t111 = icmp ult i64 %t110, 8
  br i1 %t111, label %idx.ok37, label %idx.oob36
idx.oob36:
  call void @npk_chain_reset(i32 77)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok37:
  %t112 = getelementptr [8 x i32], ptr @"npk.png_chunks.dy", i64 0, i64 %t110
  %t113 = load i32, ptr %t112
  %t114 = icmp eq i32 %t113, 0
  br i1 %t114, label %div.zero40, label %div.chk39
div.zero40:
  call void @npk_chain_reset(i32 77)
  call void @npk_trap(i32 -4097)
  unreachable
div.chk39:
  %t115 = sub i32 0, %t107
  %t116 = icmp eq i32 %t107, %t115
  %t117 = icmp ne i32 %t107, 0
  %t118 = and i1 %t116, %t117
  %t119 = icmp eq i32 %t113, -1
  %t120 = and i1 %t118, %t119
  br i1 %t120, label %div.min41, label %div.ok38
div.min41:
  call void @npk_chain_reset(i32 77)
  call void @npk_trap(i32 -4098)
  unreachable
div.ok38:
  %t121 = sdiv i32 %t107, %t113
  %t122 = call { i32, i1 } @llvm.sadd.with.overflow.i32(i32 %t121, i32 1)
  %t123 = extractvalue { i32, i1 } %t122, 0
  %t124 = extractvalue { i32, i1 } %t122, 1
  br i1 %t124, label %ovf.trap42, label %ovf.ok43
ovf.trap42:
  call void @npk_chain_reset(i32 77)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok43:
  %t125 = sext i32 %t123 to i64
  store i64 %t125, ptr %t95
  %t127 = load i64, ptr %t64
  %t128 = load i64, ptr %t1
  %t129 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %t127, i64 %t128)
  %t130 = extractvalue { i64, i1 } %t129, 0
  %t131 = extractvalue { i64, i1 } %t129, 1
  br i1 %t131, label %ovf.trap44, label %ovf.ok45
ovf.trap44:
  call void @npk_chain_reset(i32 78)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok45:
  %t132 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t130, i64 7)
  %t133 = extractvalue { i64, i1 } %t132, 0
  %t134 = extractvalue { i64, i1 } %t132, 1
  br i1 %t134, label %ovf.trap46, label %ovf.ok47
ovf.trap46:
  call void @npk_chain_reset(i32 78)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok47:
  %t135 = icmp eq i64 8, 0
  br i1 %t135, label %div.zero50, label %div.chk49
div.zero50:
  call void @npk_chain_reset(i32 78)
  call void @npk_trap(i32 -4097)
  unreachable
div.chk49:
  %t136 = sub i64 0, %t133
  %t137 = icmp eq i64 %t133, %t136
  %t138 = icmp ne i64 %t133, 0
  %t139 = and i1 %t137, %t138
  %t140 = icmp eq i64 8, -1
  %t141 = and i1 %t139, %t140
  br i1 %t141, label %div.min51, label %div.ok48
div.min51:
  call void @npk_chain_reset(i32 78)
  call void @npk_trap(i32 -4098)
  unreachable
div.ok48:
  %t142 = sdiv i64 %t133, 8
  %t143 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 1, i64 %t142)
  %t144 = extractvalue { i64, i1 } %t143, 0
  %t145 = extractvalue { i64, i1 } %t143, 1
  br i1 %t145, label %ovf.trap52, label %ovf.ok53
ovf.trap52:
  call void @npk_chain_reset(i32 78)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok53:
  store i64 %t144, ptr %t126
  %t146 = load i64, ptr %t95
  %t147 = load i64, ptr %t19
  %t148 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 9223372036854775807, i64 %t147)
  %t149 = extractvalue { i64, i1 } %t148, 0
  %t150 = extractvalue { i64, i1 } %t148, 1
  br i1 %t150, label %ovf.trap56, label %ovf.ok57
ovf.trap56:
  call void @npk_chain_reset(i32 79)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok57:
  %t151 = load i64, ptr %t126
  %t152 = icmp eq i64 %t151, 0
  br i1 %t152, label %div.zero60, label %div.chk59
div.zero60:
  call void @npk_chain_reset(i32 79)
  call void @npk_trap(i32 -4097)
  unreachable
div.chk59:
  %t153 = sub i64 0, %t149
  %t154 = icmp eq i64 %t149, %t153
  %t155 = icmp ne i64 %t149, 0
  %t156 = and i1 %t154, %t155
  %t157 = icmp eq i64 %t151, -1
  %t158 = and i1 %t156, %t157
  br i1 %t158, label %div.min61, label %div.ok58
div.min61:
  call void @npk_chain_reset(i32 79)
  call void @npk_trap(i32 -4098)
  unreachable
div.ok58:
  %t159 = sdiv i64 %t149, %t151
  %t160 = icmp sgt i64 %t146, %t159
  %t161 = zext i1 %t160 to i8
  %t162 = icmp ne i8 %t161, 0
  br i1 %t162, label %if.then54, label %if.done55
if.then54:
  %t163 = insertvalue { i64, i32 } zeroinitializer, i64 -1, 0
  %t164 = insertvalue { i64, i32 } %t163, i32 0, 1
  ret { i64, i32 } %t164
if.done55:
  %t165 = load i64, ptr %t19
  %t166 = load i64, ptr %t126
  %t167 = load i64, ptr %t95
  %t168 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %t166, i64 %t167)
  %t169 = extractvalue { i64, i1 } %t168, 0
  %t170 = extractvalue { i64, i1 } %t168, 1
  br i1 %t170, label %ovf.trap62, label %ovf.ok63
ovf.trap62:
  call void @npk_chain_reset(i32 80)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok63:
  %t171 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t165, i64 %t169)
  %t172 = extractvalue { i64, i1 } %t171, 0
  %t173 = extractvalue { i64, i1 } %t171, 1
  br i1 %t173, label %ovf.trap64, label %ovf.ok65
ovf.trap64:
  call void @npk_chain_reset(i32 80)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok65:
  store i64 %t172, ptr %t19
  br label %if.done9
if.done9:
  br label %fr.incr6
fr.incr6:
  %t174 = load i32, ptr %t37
  %t175 = load i32, ptr %t34
  %t176 = icmp eq i32 %t174, %t175
  %t177 = zext i1 %t176 to i8
  store i8 %t177, ptr %t35
  %t178 = select i1 %t176, i32 0, i32 1
  %t179 = add i32 %t174, %t178
  store i32 %t179, ptr %t37
  br label %fr.head4
fr.done7:
  %t180 = load i64, ptr %t19
  %t181 = insertvalue { i64, i32 } zeroinitializer, i64 %t180, 0
  %t182 = insertvalue { i64, i32 } %t181, i32 0, 1
  ret { i64, i32 } %t182
}

define { i64, i32 } @"npk.png_chunks.filtered_size"(%"npk.png_chunks.Ihdr" %a0) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca %"npk.png_chunks.Ihdr"
  store %"npk.png_chunks.Ihdr" %a0, ptr %t0
  %t1 = load %"npk.png_chunks.Ihdr", ptr %t0
  %t2 = call { i64, i32 } @"npk.png_chunks.measure"(%"npk.png_chunks.Ihdr" %t1)
  %t3 = extractvalue { i64, i32 } %t2, 0
  %t4 = insertvalue { i64, i32 } zeroinitializer, i64 %t3, 0
  %t5 = insertvalue { i64, i32 } %t4, i32 0, 1
  ret { i64, i32 } %t5
}

define { %"npk.png_chunks.Ihdr", i32 } @"npk.png_chunks.head_ihdr"(ptr %a0) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca ptr
  store ptr %a0, ptr %t0
  %t1 = load ptr, ptr %t0
  %t2 = load %"npk.png_chunks.PngHead", ptr %t1
  %t3 = extractvalue %"npk.png_chunks.PngHead" %t2, 0
  %t4 = insertvalue { %"npk.png_chunks.Ihdr", i32 } zeroinitializer, %"npk.png_chunks.Ihdr" %t3, 0
  %t5 = insertvalue { %"npk.png_chunks.Ihdr", i32 } %t4, i32 0, 1
  ret { %"npk.png_chunks.Ihdr", i32 } %t5
}

define { %"npk.png_chunks.Plte", i32 } @"npk.png_chunks.head_plte"(ptr %a0) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca ptr
  store ptr %a0, ptr %t0
  %t1 = load ptr, ptr %t0
  %t2 = load %"npk.png_chunks.PngHead", ptr %t1
  %t3 = extractvalue %"npk.png_chunks.PngHead" %t2, 1
  %t4 = insertvalue { %"npk.png_chunks.Plte", i32 } zeroinitializer, %"npk.png_chunks.Plte" %t3, 0
  %t5 = insertvalue { %"npk.png_chunks.Plte", i32 } %t4, i32 0, 1
  ret { %"npk.png_chunks.Plte", i32 } %t5
}

define { %"npk.png_chunks.Trns", i32 } @"npk.png_chunks.head_trns"(ptr %a0) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca ptr
  store ptr %a0, ptr %t0
  %t1 = load ptr, ptr %t0
  %t2 = load %"npk.png_chunks.PngHead", ptr %t1
  %t3 = extractvalue %"npk.png_chunks.PngHead" %t2, 2
  %t4 = insertvalue { %"npk.png_chunks.Trns", i32 } zeroinitializer, %"npk.png_chunks.Trns" %t3, 0
  %t5 = insertvalue { %"npk.png_chunks.Trns", i32 } %t4, i32 0, 1
  ret { %"npk.png_chunks.Trns", i32 } %t5
}

define { i32 } @"npk.png_chunks.parse_plte"(ptr %a0, %"npk.png_chunks.Chunk" %a1) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca ptr
  %t1 = alloca %"npk.png_chunks.Chunk"
  %t2 = alloca i8
  %t21 = alloca i8
  %t22 = alloca i8
  %t53 = alloca i32
  %t65 = alloca i8
  %t105 = alloca i64
  %t106 = alloca i8
  %t108 = alloca i64
  store ptr %a0, ptr %t0
  store %"npk.png_chunks.Chunk" %a1, ptr %t1
  %t3 = load ptr, ptr %t0
  %t4 = load %"npk.png_chunks.PngHead", ptr %t3
  %t5 = extractvalue %"npk.png_chunks.PngHead" %t4, 0
  %t6 = extractvalue %"npk.png_chunks.Ihdr" %t5, 3
  %t7 = icmp eq i32 %t6, 0
  %t8 = zext i1 %t7 to i8
  %t9 = icmp ne i8 %t8, 0
  store i8 1, ptr %t2
  br i1 %t9, label %sc.done3, label %sc.rhs2
sc.rhs2:
  %t10 = load ptr, ptr %t0
  %t11 = load %"npk.png_chunks.PngHead", ptr %t10
  %t12 = extractvalue %"npk.png_chunks.PngHead" %t11, 0
  %t13 = extractvalue %"npk.png_chunks.Ihdr" %t12, 3
  %t14 = icmp eq i32 %t13, 4
  %t15 = zext i1 %t14 to i8
  %t16 = icmp ne i8 %t15, 0
  %t17 = zext i1 %t16 to i8
  store i8 %t17, ptr %t2
  br label %sc.done3
sc.done3:
  %t18 = load i8, ptr %t2
  %t19 = icmp ne i8 %t18, 0
  br i1 %t19, label %if.then0, label %if.done1
if.then0:
  call void @npk_chain_reset(i32 81)
  %t20 = insertvalue { i32 } zeroinitializer, i32 185484737, 0
  ret { i32 } %t20
if.done1:
  %t23 = load %"npk.png_chunks.Chunk", ptr %t1
  %t24 = extractvalue %"npk.png_chunks.Chunk" %t23, 2
  %t25 = icmp eq i64 %t24, 0
  %t26 = zext i1 %t25 to i8
  %t27 = icmp ne i8 %t26, 0
  store i8 1, ptr %t22
  br i1 %t27, label %sc.done9, label %sc.rhs8
sc.rhs8:
  %t28 = load %"npk.png_chunks.Chunk", ptr %t1
  %t29 = extractvalue %"npk.png_chunks.Chunk" %t28, 2
  %t30 = icmp sgt i64 %t29, 768
  %t31 = zext i1 %t30 to i8
  %t32 = icmp ne i8 %t31, 0
  %t33 = zext i1 %t32 to i8
  store i8 %t33, ptr %t22
  br label %sc.done9
sc.done9:
  %t34 = load i8, ptr %t22
  %t35 = icmp ne i8 %t34, 0
  store i8 1, ptr %t21
  br i1 %t35, label %sc.done7, label %sc.rhs6
sc.rhs6:
  %t36 = load %"npk.png_chunks.Chunk", ptr %t1
  %t37 = extractvalue %"npk.png_chunks.Chunk" %t36, 2
  %t38 = icmp eq i64 3, 0
  br i1 %t38, label %div.zero12, label %div.chk11
div.zero12:
  call void @npk_chain_reset(i32 82)
  call void @npk_trap(i32 -4097)
  unreachable
div.chk11:
  %t39 = sub i64 0, %t37
  %t40 = icmp eq i64 %t37, %t39
  %t41 = icmp ne i64 %t37, 0
  %t42 = and i1 %t40, %t41
  %t43 = icmp eq i64 3, -1
  %t44 = and i1 %t42, %t43
  br i1 %t44, label %div.min13, label %div.ok10
div.min13:
  call void @npk_chain_reset(i32 82)
  call void @npk_trap(i32 -4098)
  unreachable
div.ok10:
  %t45 = srem i64 %t37, 3
  %t46 = icmp ne i64 %t45, 0
  %t47 = zext i1 %t46 to i8
  %t48 = icmp ne i8 %t47, 0
  %t49 = zext i1 %t48 to i8
  store i8 %t49, ptr %t21
  br label %sc.done7
sc.done7:
  %t50 = load i8, ptr %t21
  %t51 = icmp ne i8 %t50, 0
  br i1 %t51, label %if.then4, label %if.done5
if.then4:
  call void @npk_chain_reset(i32 82)
  %t52 = insertvalue { i32 } zeroinitializer, i32 185484737, 0
  ret { i32 } %t52
if.done5:
  %t54 = load %"npk.png_chunks.Chunk", ptr %t1
  %t55 = extractvalue %"npk.png_chunks.Chunk" %t54, 2
  %t56 = icmp eq i64 3, 0
  br i1 %t56, label %div.zero16, label %div.chk15
div.zero16:
  call void @npk_chain_reset(i32 83)
  call void @npk_trap(i32 -4097)
  unreachable
div.chk15:
  %t57 = sub i64 0, %t55
  %t58 = icmp eq i64 %t55, %t57
  %t59 = icmp ne i64 %t55, 0
  %t60 = and i1 %t58, %t59
  %t61 = icmp eq i64 3, -1
  %t62 = and i1 %t60, %t61
  br i1 %t62, label %div.min17, label %div.ok14
div.min17:
  call void @npk_chain_reset(i32 83)
  call void @npk_trap(i32 -4098)
  unreachable
div.ok14:
  %t63 = sdiv i64 %t55, 3
  %t64 = trunc i64 %t63 to i32
  store i32 %t64, ptr %t53
  %t66 = load ptr, ptr %t0
  %t67 = load %"npk.png_chunks.PngHead", ptr %t66
  %t68 = extractvalue %"npk.png_chunks.PngHead" %t67, 0
  %t69 = extractvalue %"npk.png_chunks.Ihdr" %t68, 3
  %t70 = icmp eq i32 %t69, 3
  %t71 = zext i1 %t70 to i8
  %t72 = icmp ne i8 %t71, 0
  store i8 0, ptr %t65
  br i1 %t72, label %sc.rhs20, label %sc.done21
sc.rhs20:
  %t73 = load i32, ptr %t53
  %t74 = load ptr, ptr %t0
  %t75 = load %"npk.png_chunks.PngHead", ptr %t74
  %t76 = extractvalue %"npk.png_chunks.PngHead" %t75, 0
  %t77 = extractvalue %"npk.png_chunks.Ihdr" %t76, 2
  %t78 = icmp ult i32 %t77, 32
  br i1 %t78, label %sh.ok23, label %sh.range22
sh.range22:
  call void @npk_chain_reset(i32 84)
  call void @npk_trap(i32 -4115)
  unreachable
sh.ok23:
  %t79 = shl i32 1, %t77
  %t80 = icmp sgt i32 %t73, %t79
  %t81 = zext i1 %t80 to i8
  %t82 = icmp ne i8 %t81, 0
  %t83 = zext i1 %t82 to i8
  store i8 %t83, ptr %t65
  br label %sc.done21
sc.done21:
  %t84 = load i8, ptr %t65
  %t85 = icmp ne i8 %t84, 0
  br i1 %t85, label %if.then18, label %if.done19
if.then18:
  call void @npk_chain_reset(i32 84)
  %t86 = insertvalue { i32 } zeroinitializer, i32 185484737, 0
  ret { i32 } %t86
if.done19:
  %t87 = load ptr, ptr %t0
  %t88 = getelementptr %"npk.png_chunks.PngHead", ptr %t87, i32 0, i32 1
  %t89 = getelementptr %"npk.png_chunks.Plte", ptr %t88, i32 0, i32 0
  %t90 = load i32, ptr %t53
  store i32 %t90, ptr %t89
  %t91 = load %"npk.png_chunks.Chunk", ptr %t1
  %t92 = extractvalue %"npk.png_chunks.Chunk" %t91, 2
  %t93 = insertvalue { i64, i64, i8 } zeroinitializer, i64 0, 0
  %t94 = insertvalue { i64, i64, i8 } %t93, i64 %t92, 1
  %t95 = insertvalue { i64, i64, i8 } %t94, i8 0, 2
  %t96 = extractvalue { i64, i64, i8 } %t95, 0
  %t97 = extractvalue { i64, i64, i8 } %t95, 1
  %t98 = extractvalue { i64, i64, i8 } %t95, 2
  %t99 = icmp ne i8 %t98, 0
  %t100 = icmp sgt i64 %t96, %t97
  %t101 = icmp sge i64 %t96, %t97
  %t102 = select i1 %t99, i1 %t100, i1 %t101
  %t103 = sub i64 %t97, 1
  %t104 = select i1 %t99, i64 %t97, i64 %t103
  store i64 %t104, ptr %t105
  %t107 = zext i1 %t102 to i8
  store i8 %t107, ptr %t106
  store i64 %t96, ptr %t108
  br label %fr.head24
fr.head24:
  %t109 = load i8, ptr %t106
  %t110 = icmp ne i8 %t109, 0
  br i1 %t110, label %fr.done27, label %fr.body25
fr.body25:
  %t111 = load ptr, ptr %t0
  %t112 = getelementptr %"npk.png_chunks.PngHead", ptr %t111, i32 0, i32 1
  %t113 = getelementptr %"npk.png_chunks.Plte", ptr %t112, i32 0, i32 1
  %t114 = load i64, ptr %t108
  %t115 = icmp ult i64 %t114, 768
  br i1 %t115, label %idx.ok29, label %idx.oob28
idx.oob28:
  call void @npk_chain_reset(i32 85)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok29:
  %t116 = getelementptr [768 x i8], ptr %t113, i64 0, i64 %t114
  %t117 = load ptr, ptr %t0
  %t118 = load %"npk.png_chunks.PngHead", ptr %t117
  %t119 = extractvalue %"npk.png_chunks.PngHead" %t118, 4
  %t120 = load %"npk.png_chunks.Chunk", ptr %t1
  %t121 = extractvalue %"npk.png_chunks.Chunk" %t120, 1
  %t122 = load i64, ptr %t108
  %t123 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t121, i64 %t122)
  %t124 = extractvalue { i64, i1 } %t123, 0
  %t125 = extractvalue { i64, i1 } %t123, 1
  br i1 %t125, label %ovf.trap30, label %ovf.ok31
ovf.trap30:
  call void @npk_chain_reset(i32 85)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok31:
  %t126 = extractvalue { ptr, i64 } %t119, 1
  %t127 = icmp ult i64 %t124, %t126
  br i1 %t127, label %idx.ok33, label %idx.oob32
idx.oob32:
  call void @npk_chain_reset(i32 85)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok33:
  %t128 = extractvalue { ptr, i64 } %t119, 0
  %t129 = getelementptr i8, ptr %t128, i64 %t124
  %t130 = load i8, ptr %t129
  store i8 %t130, ptr %t116
  br label %fr.incr26
fr.incr26:
  %t131 = load i64, ptr %t108
  %t132 = load i64, ptr %t105
  %t133 = icmp eq i64 %t131, %t132
  %t134 = zext i1 %t133 to i8
  store i8 %t134, ptr %t106
  %t135 = select i1 %t133, i64 0, i64 1
  %t136 = add i64 %t131, %t135
  store i64 %t136, ptr %t108
  br label %fr.head24
fr.done27:
  ret { i32 } { i32 0 }
}

define { i16, i32 } @"npk.png_chunks.sample"({ ptr, i64 } %a0, i64 %a1, i32 %a2) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca { ptr, i64 }
  %t1 = alloca i64
  %t2 = alloca i32
  %t3 = alloca i32
  store { ptr, i64 } %a0, ptr %t0
  store i64 %a1, ptr %t1
  store i32 %a2, ptr %t2
  %t4 = load { ptr, i64 }, ptr %t0
  %t5 = load i64, ptr %t1
  %t6 = extractvalue { ptr, i64 } %t4, 1
  %t7 = icmp ult i64 %t5, %t6
  br i1 %t7, label %idx.ok1, label %idx.oob0
idx.oob0:
  call void @npk_chain_reset(i32 86)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok1:
  %t8 = extractvalue { ptr, i64 } %t4, 0
  %t9 = getelementptr i8, ptr %t8, i64 %t5
  %t10 = load i8, ptr %t9
  %t11 = zext i8 %t10 to i32
  %t12 = shl i32 %t11, 8
  %t13 = load { ptr, i64 }, ptr %t0
  %t14 = load i64, ptr %t1
  %t15 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t14, i64 1)
  %t16 = extractvalue { i64, i1 } %t15, 0
  %t17 = extractvalue { i64, i1 } %t15, 1
  br i1 %t17, label %ovf.trap2, label %ovf.ok3
ovf.trap2:
  call void @npk_chain_reset(i32 86)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok3:
  %t18 = extractvalue { ptr, i64 } %t13, 1
  %t19 = icmp ult i64 %t16, %t18
  br i1 %t19, label %idx.ok5, label %idx.oob4
idx.oob4:
  call void @npk_chain_reset(i32 86)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok5:
  %t20 = extractvalue { ptr, i64 } %t13, 0
  %t21 = getelementptr i8, ptr %t20, i64 %t16
  %t22 = load i8, ptr %t21
  %t23 = zext i8 %t22 to i32
  %t24 = or i32 %t12, %t23
  store i32 %t24, ptr %t3
  %t25 = load i32, ptr %t3
  %t26 = load i32, ptr %t2
  %t27 = icmp ult i32 %t26, 32
  br i1 %t27, label %sh.ok7, label %sh.range6
sh.range6:
  call void @npk_chain_reset(i32 87)
  call void @npk_trap(i32 -4115)
  unreachable
sh.ok7:
  %t28 = shl i32 1, %t26
  %t29 = call { i32, i1 } @llvm.ssub.with.overflow.i32(i32 %t28, i32 1)
  %t30 = extractvalue { i32, i1 } %t29, 0
  %t31 = extractvalue { i32, i1 } %t29, 1
  br i1 %t31, label %ovf.trap8, label %ovf.ok9
ovf.trap8:
  call void @npk_chain_reset(i32 87)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok9:
  %t32 = and i32 %t25, %t30
  %t33 = trunc i32 %t32 to i16
  %t34 = insertvalue { i16, i32 } zeroinitializer, i16 %t33, 0
  %t35 = insertvalue { i16, i32 } %t34, i32 0, 1
  ret { i16, i32 } %t35
}

define { i32 } @"npk.png_chunks.parse_trns"(ptr %a0, %"npk.png_chunks.Chunk" %a1) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca ptr
  %t1 = alloca %"npk.png_chunks.Chunk"
  %t2 = alloca i32
  %t73 = alloca i8
  %t74 = alloca i8
  %t124 = alloca i64
  %t125 = alloca i8
  %t127 = alloca i64
  store ptr %a0, ptr %t0
  store %"npk.png_chunks.Chunk" %a1, ptr %t1
  %t3 = load ptr, ptr %t0
  %t4 = load %"npk.png_chunks.PngHead", ptr %t3
  %t5 = extractvalue %"npk.png_chunks.PngHead" %t4, 0
  %t6 = extractvalue %"npk.png_chunks.Ihdr" %t5, 2
  store i32 %t6, ptr %t2
  %t7 = load ptr, ptr %t0
  %t8 = load %"npk.png_chunks.PngHead", ptr %t7
  %t9 = extractvalue %"npk.png_chunks.PngHead" %t8, 0
  %t10 = extractvalue %"npk.png_chunks.Ihdr" %t9, 3
  switch i32 %t10, label %pk5.arm3 [ i32 0, label %pk5.arm0 i32 2, label %pk5.arm1 i32 3, label %pk5.arm2 ]
pk5.arm0:
  %t11 = load %"npk.png_chunks.Chunk", ptr %t1
  %t12 = extractvalue %"npk.png_chunks.Chunk" %t11, 2
  %t13 = icmp ne i64 %t12, 2
  %t14 = zext i1 %t13 to i8
  %t15 = icmp ne i8 %t14, 0
  br i1 %t15, label %if.then0, label %if.done1
if.then0:
  call void @npk_chain_reset(i32 88)
  %t16 = insertvalue { i32 } zeroinitializer, i32 185484737, 0
  ret { i32 } %t16
if.done1:
  %t17 = load ptr, ptr %t0
  %t18 = getelementptr %"npk.png_chunks.PngHead", ptr %t17, i32 0, i32 2
  %t19 = getelementptr %"npk.png_chunks.Trns", ptr %t18, i32 0, i32 1
  %t20 = load ptr, ptr %t0
  %t21 = load %"npk.png_chunks.PngHead", ptr %t20
  %t22 = extractvalue %"npk.png_chunks.PngHead" %t21, 4
  %t23 = load %"npk.png_chunks.Chunk", ptr %t1
  %t24 = extractvalue %"npk.png_chunks.Chunk" %t23, 1
  %t25 = load i32, ptr %t2
  %t26 = call { i16, i32 } @"npk.png_chunks.sample"({ ptr, i64 } %t22, i64 %t24, i32 %t25)
  %t27 = extractvalue { i16, i32 } %t26, 0
  store i16 %t27, ptr %t19
  br label %pk5.done
pk5.arm1:
  %t28 = load %"npk.png_chunks.Chunk", ptr %t1
  %t29 = extractvalue %"npk.png_chunks.Chunk" %t28, 2
  %t30 = icmp ne i64 %t29, 6
  %t31 = zext i1 %t30 to i8
  %t32 = icmp ne i8 %t31, 0
  br i1 %t32, label %if.then2, label %if.done3
if.then2:
  call void @npk_chain_reset(i32 89)
  %t33 = insertvalue { i32 } zeroinitializer, i32 185484737, 0
  ret { i32 } %t33
if.done3:
  %t34 = load ptr, ptr %t0
  %t35 = getelementptr %"npk.png_chunks.PngHead", ptr %t34, i32 0, i32 2
  %t36 = getelementptr %"npk.png_chunks.Trns", ptr %t35, i32 0, i32 2
  %t37 = load ptr, ptr %t0
  %t38 = load %"npk.png_chunks.PngHead", ptr %t37
  %t39 = extractvalue %"npk.png_chunks.PngHead" %t38, 4
  %t40 = load %"npk.png_chunks.Chunk", ptr %t1
  %t41 = extractvalue %"npk.png_chunks.Chunk" %t40, 1
  %t42 = load i32, ptr %t2
  %t43 = call { i16, i32 } @"npk.png_chunks.sample"({ ptr, i64 } %t39, i64 %t41, i32 %t42)
  %t44 = extractvalue { i16, i32 } %t43, 0
  store i16 %t44, ptr %t36
  %t45 = load ptr, ptr %t0
  %t46 = getelementptr %"npk.png_chunks.PngHead", ptr %t45, i32 0, i32 2
  %t47 = getelementptr %"npk.png_chunks.Trns", ptr %t46, i32 0, i32 3
  %t48 = load ptr, ptr %t0
  %t49 = load %"npk.png_chunks.PngHead", ptr %t48
  %t50 = extractvalue %"npk.png_chunks.PngHead" %t49, 4
  %t51 = load %"npk.png_chunks.Chunk", ptr %t1
  %t52 = extractvalue %"npk.png_chunks.Chunk" %t51, 1
  %t53 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t52, i64 2)
  %t54 = extractvalue { i64, i1 } %t53, 0
  %t55 = extractvalue { i64, i1 } %t53, 1
  br i1 %t55, label %ovf.trap4, label %ovf.ok5
ovf.trap4:
  call void @npk_chain_reset(i32 90)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok5:
  %t56 = load i32, ptr %t2
  %t57 = call { i16, i32 } @"npk.png_chunks.sample"({ ptr, i64 } %t50, i64 %t54, i32 %t56)
  %t58 = extractvalue { i16, i32 } %t57, 0
  store i16 %t58, ptr %t47
  %t59 = load ptr, ptr %t0
  %t60 = getelementptr %"npk.png_chunks.PngHead", ptr %t59, i32 0, i32 2
  %t61 = getelementptr %"npk.png_chunks.Trns", ptr %t60, i32 0, i32 4
  %t62 = load ptr, ptr %t0
  %t63 = load %"npk.png_chunks.PngHead", ptr %t62
  %t64 = extractvalue %"npk.png_chunks.PngHead" %t63, 4
  %t65 = load %"npk.png_chunks.Chunk", ptr %t1
  %t66 = extractvalue %"npk.png_chunks.Chunk" %t65, 1
  %t67 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t66, i64 4)
  %t68 = extractvalue { i64, i1 } %t67, 0
  %t69 = extractvalue { i64, i1 } %t67, 1
  br i1 %t69, label %ovf.trap6, label %ovf.ok7
ovf.trap6:
  call void @npk_chain_reset(i32 91)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok7:
  %t70 = load i32, ptr %t2
  %t71 = call { i16, i32 } @"npk.png_chunks.sample"({ ptr, i64 } %t64, i64 %t68, i32 %t70)
  %t72 = extractvalue { i16, i32 } %t71, 0
  store i16 %t72, ptr %t61
  br label %pk5.done
pk5.arm2:
  %t75 = load ptr, ptr %t0
  %t76 = load %"npk.png_chunks.PngHead", ptr %t75
  %t77 = extractvalue %"npk.png_chunks.PngHead" %t76, 1
  %t78 = extractvalue %"npk.png_chunks.Plte" %t77, 0
  %t79 = icmp eq i32 %t78, 0
  %t80 = zext i1 %t79 to i8
  %t81 = icmp ne i8 %t80, 0
  store i8 1, ptr %t74
  br i1 %t81, label %sc.done13, label %sc.rhs12
sc.rhs12:
  %t82 = load %"npk.png_chunks.Chunk", ptr %t1
  %t83 = extractvalue %"npk.png_chunks.Chunk" %t82, 2
  %t84 = load ptr, ptr %t0
  %t85 = load %"npk.png_chunks.PngHead", ptr %t84
  %t86 = extractvalue %"npk.png_chunks.PngHead" %t85, 1
  %t87 = extractvalue %"npk.png_chunks.Plte" %t86, 0
  %t88 = sext i32 %t87 to i64
  %t89 = icmp sgt i64 %t83, %t88
  %t90 = zext i1 %t89 to i8
  %t91 = icmp ne i8 %t90, 0
  %t92 = zext i1 %t91 to i8
  store i8 %t92, ptr %t74
  br label %sc.done13
sc.done13:
  %t93 = load i8, ptr %t74
  %t94 = icmp ne i8 %t93, 0
  store i8 1, ptr %t73
  br i1 %t94, label %sc.done11, label %sc.rhs10
sc.rhs10:
  %t95 = load %"npk.png_chunks.Chunk", ptr %t1
  %t96 = extractvalue %"npk.png_chunks.Chunk" %t95, 2
  %t97 = icmp eq i64 %t96, 0
  %t98 = zext i1 %t97 to i8
  %t99 = icmp ne i8 %t98, 0
  %t100 = zext i1 %t99 to i8
  store i8 %t100, ptr %t73
  br label %sc.done11
sc.done11:
  %t101 = load i8, ptr %t73
  %t102 = icmp ne i8 %t101, 0
  br i1 %t102, label %if.then8, label %if.done9
if.then8:
  call void @npk_chain_reset(i32 92)
  %t103 = insertvalue { i32 } zeroinitializer, i32 185484737, 0
  ret { i32 } %t103
if.done9:
  %t104 = load ptr, ptr %t0
  %t105 = getelementptr %"npk.png_chunks.PngHead", ptr %t104, i32 0, i32 2
  %t106 = getelementptr %"npk.png_chunks.Trns", ptr %t105, i32 0, i32 5
  %t107 = load %"npk.png_chunks.Chunk", ptr %t1
  %t108 = extractvalue %"npk.png_chunks.Chunk" %t107, 2
  %t109 = trunc i64 %t108 to i32
  store i32 %t109, ptr %t106
  %t110 = load %"npk.png_chunks.Chunk", ptr %t1
  %t111 = extractvalue %"npk.png_chunks.Chunk" %t110, 2
  %t112 = insertvalue { i64, i64, i8 } zeroinitializer, i64 0, 0
  %t113 = insertvalue { i64, i64, i8 } %t112, i64 %t111, 1
  %t114 = insertvalue { i64, i64, i8 } %t113, i8 0, 2
  %t115 = extractvalue { i64, i64, i8 } %t114, 0
  %t116 = extractvalue { i64, i64, i8 } %t114, 1
  %t117 = extractvalue { i64, i64, i8 } %t114, 2
  %t118 = icmp ne i8 %t117, 0
  %t119 = icmp sgt i64 %t115, %t116
  %t120 = icmp sge i64 %t115, %t116
  %t121 = select i1 %t118, i1 %t119, i1 %t120
  %t122 = sub i64 %t116, 1
  %t123 = select i1 %t118, i64 %t116, i64 %t122
  store i64 %t123, ptr %t124
  %t126 = zext i1 %t121 to i8
  store i8 %t126, ptr %t125
  store i64 %t115, ptr %t127
  br label %fr.head14
fr.head14:
  %t128 = load i8, ptr %t125
  %t129 = icmp ne i8 %t128, 0
  br i1 %t129, label %fr.done17, label %fr.body15
fr.body15:
  %t130 = load ptr, ptr %t0
  %t131 = getelementptr %"npk.png_chunks.PngHead", ptr %t130, i32 0, i32 2
  %t132 = getelementptr %"npk.png_chunks.Trns", ptr %t131, i32 0, i32 6
  %t133 = load i64, ptr %t127
  %t134 = icmp ult i64 %t133, 256
  br i1 %t134, label %idx.ok19, label %idx.oob18
idx.oob18:
  call void @npk_chain_reset(i32 93)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok19:
  %t135 = getelementptr [256 x i8], ptr %t132, i64 0, i64 %t133
  %t136 = load ptr, ptr %t0
  %t137 = load %"npk.png_chunks.PngHead", ptr %t136
  %t138 = extractvalue %"npk.png_chunks.PngHead" %t137, 4
  %t139 = load %"npk.png_chunks.Chunk", ptr %t1
  %t140 = extractvalue %"npk.png_chunks.Chunk" %t139, 1
  %t141 = load i64, ptr %t127
  %t142 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t140, i64 %t141)
  %t143 = extractvalue { i64, i1 } %t142, 0
  %t144 = extractvalue { i64, i1 } %t142, 1
  br i1 %t144, label %ovf.trap20, label %ovf.ok21
ovf.trap20:
  call void @npk_chain_reset(i32 93)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok21:
  %t145 = extractvalue { ptr, i64 } %t138, 1
  %t146 = icmp ult i64 %t143, %t145
  br i1 %t146, label %idx.ok23, label %idx.oob22
idx.oob22:
  call void @npk_chain_reset(i32 93)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok23:
  %t147 = extractvalue { ptr, i64 } %t138, 0
  %t148 = getelementptr i8, ptr %t147, i64 %t143
  %t149 = load i8, ptr %t148
  store i8 %t149, ptr %t135
  br label %fr.incr16
fr.incr16:
  %t150 = load i64, ptr %t127
  %t151 = load i64, ptr %t124
  %t152 = icmp eq i64 %t150, %t151
  %t153 = zext i1 %t152 to i8
  store i8 %t153, ptr %t125
  %t154 = select i1 %t152, i64 0, i64 1
  %t155 = add i64 %t150, %t154
  store i64 %t155, ptr %t127
  br label %fr.head14
fr.done17:
  br label %pk5.done
pk5.arm3:
  call void @npk_chain_reset(i32 94)
  %t156 = insertvalue { i32 } zeroinitializer, i32 185484737, 0
  ret { i32 } %t156
pk5.done:
  %t157 = load ptr, ptr %t0
  %t158 = getelementptr %"npk.png_chunks.PngHead", ptr %t157, i32 0, i32 2
  %t159 = getelementptr %"npk.png_chunks.Trns", ptr %t158, i32 0, i32 0
  store i8 1, ptr %t159
  ret { i32 } { i32 0 }
}

@"npk.png_chunks.singletons" = constant [16 x i32] [ i32 1665684045, i32 1732332865, i32 1766015824, i32 1933723988, i32 1934772034, i32 1665745744, i32 1833190230, i32 1665944649, i32 1347179589, i32 1951551059, i32 1649100612, i32 1749635924, i32 1883789683, i32 1700284774, i32 1866876531, i32 1950960965 ]
define { i32, i32 } @"npk.png_chunks.slot"(i32 %a0) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca i32
  %t13 = alloca i32
  %t14 = alloca i8
  %t16 = alloca i32
  store i32 %a0, ptr %t0
  %t1 = insertvalue { i32, i32, i8 } zeroinitializer, i32 0, 0
  %t2 = insertvalue { i32, i32, i8 } %t1, i32 16, 1
  %t3 = insertvalue { i32, i32, i8 } %t2, i8 0, 2
  %t4 = extractvalue { i32, i32, i8 } %t3, 0
  %t5 = extractvalue { i32, i32, i8 } %t3, 1
  %t6 = extractvalue { i32, i32, i8 } %t3, 2
  %t7 = icmp ne i8 %t6, 0
  %t8 = icmp sgt i32 %t4, %t5
  %t9 = icmp sge i32 %t4, %t5
  %t10 = select i1 %t7, i1 %t8, i1 %t9
  %t11 = sub i32 %t5, 1
  %t12 = select i1 %t7, i32 %t5, i32 %t11
  store i32 %t12, ptr %t13
  %t15 = zext i1 %t10 to i8
  store i8 %t15, ptr %t14
  store i32 %t4, ptr %t16
  br label %fr.head0
fr.head0:
  %t17 = load i8, ptr %t14
  %t18 = icmp ne i8 %t17, 0
  br i1 %t18, label %fr.done3, label %fr.body1
fr.body1:
  %t19 = load i32, ptr %t16
  %t20 = sext i32 %t19 to i64
  %t21 = icmp ult i64 %t20, 16
  br i1 %t21, label %idx.ok7, label %idx.oob6
idx.oob6:
  call void @npk_chain_reset(i32 95)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok7:
  %t22 = getelementptr [16 x i32], ptr @"npk.png_chunks.singletons", i64 0, i64 %t20
  %t23 = load i32, ptr %t22
  %t24 = load i32, ptr %t0
  %t25 = icmp eq i32 %t23, %t24
  %t26 = zext i1 %t25 to i8
  %t27 = icmp ne i8 %t26, 0
  br i1 %t27, label %if.then4, label %if.done5
if.then4:
  %t28 = load i32, ptr %t16
  %t29 = insertvalue { i32, i32 } zeroinitializer, i32 %t28, 0
  %t30 = insertvalue { i32, i32 } %t29, i32 0, 1
  ret { i32, i32 } %t30
if.done5:
  br label %fr.incr2
fr.incr2:
  %t31 = load i32, ptr %t16
  %t32 = load i32, ptr %t13
  %t33 = icmp eq i32 %t31, %t32
  %t34 = zext i1 %t33 to i8
  store i8 %t34, ptr %t14
  %t35 = select i1 %t33, i32 0, i32 1
  %t36 = add i32 %t31, %t35
  store i32 %t36, ptr %t16
  br label %fr.head0
fr.done3:
  %t37 = insertvalue { i32, i32 } zeroinitializer, i32 -1, 0
  %t38 = insertvalue { i32, i32 } %t37, i32 0, 1
  ret { i32, i32 } %t38
}

define { i64, i32 } @"npk.png_chunks.nul_at"({ ptr, i64 } %a0, i64 %a1) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca { ptr, i64 }
  %t1 = alloca i64
  %t17 = alloca i64
  %t18 = alloca i8
  %t20 = alloca i64
  store { ptr, i64 } %a0, ptr %t0
  store i64 %a1, ptr %t1
  %t2 = load i64, ptr %t1
  %t3 = load { ptr, i64 }, ptr %t0
  %t4 = extractvalue { ptr, i64 } %t3, 1
  %t5 = insertvalue { i64, i64, i8 } zeroinitializer, i64 %t2, 0
  %t6 = insertvalue { i64, i64, i8 } %t5, i64 %t4, 1
  %t7 = insertvalue { i64, i64, i8 } %t6, i8 0, 2
  %t8 = extractvalue { i64, i64, i8 } %t7, 0
  %t9 = extractvalue { i64, i64, i8 } %t7, 1
  %t10 = extractvalue { i64, i64, i8 } %t7, 2
  %t11 = icmp ne i8 %t10, 0
  %t12 = icmp sgt i64 %t8, %t9
  %t13 = icmp sge i64 %t8, %t9
  %t14 = select i1 %t11, i1 %t12, i1 %t13
  %t15 = sub i64 %t9, 1
  %t16 = select i1 %t11, i64 %t9, i64 %t15
  store i64 %t16, ptr %t17
  %t19 = zext i1 %t14 to i8
  store i8 %t19, ptr %t18
  store i64 %t8, ptr %t20
  br label %fr.head0
fr.head0:
  %t21 = load i8, ptr %t18
  %t22 = icmp ne i8 %t21, 0
  br i1 %t22, label %fr.done3, label %fr.body1
fr.body1:
  %t23 = load { ptr, i64 }, ptr %t0
  %t24 = load i64, ptr %t20
  %t25 = extractvalue { ptr, i64 } %t23, 1
  %t26 = icmp ult i64 %t24, %t25
  br i1 %t26, label %idx.ok7, label %idx.oob6
idx.oob6:
  call void @npk_chain_reset(i32 96)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok7:
  %t27 = extractvalue { ptr, i64 } %t23, 0
  %t28 = getelementptr i8, ptr %t27, i64 %t24
  %t29 = load i8, ptr %t28
  %t30 = icmp eq i8 %t29, 0
  %t31 = zext i1 %t30 to i8
  %t32 = icmp ne i8 %t31, 0
  br i1 %t32, label %if.then4, label %if.done5
if.then4:
  %t33 = load i64, ptr %t20
  %t34 = insertvalue { i64, i32 } zeroinitializer, i64 %t33, 0
  %t35 = insertvalue { i64, i32 } %t34, i32 0, 1
  ret { i64, i32 } %t35
if.done5:
  br label %fr.incr2
fr.incr2:
  %t36 = load i64, ptr %t20
  %t37 = load i64, ptr %t17
  %t38 = icmp eq i64 %t36, %t37
  %t39 = zext i1 %t38 to i8
  store i8 %t39, ptr %t18
  %t40 = select i1 %t38, i64 0, i64 1
  %t41 = add i64 %t36, %t40
  store i64 %t41, ptr %t20
  br label %fr.head0
fr.done3:
  call void @npk_chain_reset(i32 97)
  %t42 = insertvalue { i64, i32 } zeroinitializer, i64 0, 0
  %t43 = insertvalue { i64, i32 } %t42, i32 185484737, 1
  ret { i64, i32 } %t43
}

define { i64, i32 } @"npk.png_chunks.keyword_end"({ ptr, i64 } %a0) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca { ptr, i64 }
  %t1 = alloca i64
  %t8 = alloca i64
  store { ptr, i64 } %a0, ptr %t0
  %t2 = load { ptr, i64 }, ptr %t0
  %t3 = extractvalue { ptr, i64 } %t2, 1
  store i64 %t3, ptr %t1
  %t4 = load i64, ptr %t1
  %t5 = icmp sgt i64 %t4, 80
  %t6 = zext i1 %t5 to i8
  %t7 = icmp ne i8 %t6, 0
  br i1 %t7, label %if.then0, label %if.done1
if.then0:
  store i64 80, ptr %t1
  br label %if.done1
if.done1:
  %t9 = load { ptr, i64 }, ptr %t0
  %t10 = extractvalue { ptr, i64 } %t9, 0
  %t11 = extractvalue { ptr, i64 } %t9, 1
  %t12 = load i64, ptr %t1
  %t13 = icmp ule i64 0, %t12
  %t14 = icmp ule i64 %t12, %t11
  %t15 = and i1 %t13, %t14
  br i1 %t15, label %rng.ok3, label %rng.oob2
rng.oob2:
  call void @npk_chain_reset(i32 98)
  call void @npk_trap(i32 -4099)
  unreachable
rng.ok3:
  %t16 = getelementptr i8, ptr %t10, i64 0
  %t17 = sub i64 %t12, 0
  %t18 = insertvalue { ptr, i64 } zeroinitializer, ptr %t16, 0
  %t19 = insertvalue { ptr, i64 } %t18, i64 %t17, 1
  %t20 = call { i64, i32 } @"npk.png_chunks.nul_at"({ ptr, i64 } %t19, i64 0)
  %t21 = extractvalue { i64, i32 } %t20, 0
  %t22 = extractvalue { i64, i32 } %t20, 1
  %t23 = icmp ne i32 %t22, 0
  br i1 %t23, label %relay.err4, label %relay.ok5
relay.err4:
  call void @npk_chain_push(i32 98)
  %t24 = insertvalue { i64, i32 } zeroinitializer, i64 0, 0
  %t25 = insertvalue { i64, i32 } %t24, i32 %t22, 1
  ret { i64, i32 } %t25
relay.ok5:
  store i64 %t21, ptr %t8
  %t26 = load i64, ptr %t8
  %t27 = icmp eq i64 %t26, 0
  %t28 = zext i1 %t27 to i8
  %t29 = icmp ne i8 %t28, 0
  br i1 %t29, label %if.then6, label %if.done7
if.then6:
  call void @npk_chain_reset(i32 99)
  %t30 = insertvalue { i64, i32 } zeroinitializer, i64 0, 0
  %t31 = insertvalue { i64, i32 } %t30, i32 185484737, 1
  ret { i64, i32 } %t31
if.done7:
  %t32 = load i64, ptr %t8
  %t33 = insertvalue { i64, i32 } zeroinitializer, i64 %t32, 0
  %t34 = insertvalue { i64, i32 } %t33, i32 0, 1
  ret { i64, i32 } %t34
}

define { i32 } @"npk.png_chunks.variable_shape"(i32 %a0, { ptr, i64 } %a1) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca i32
  %t1 = alloca { ptr, i64 }
  %t2 = alloca i64
  %t9 = alloca i64
  %t29 = alloca i64
  %t30 = alloca i8
  %t77 = alloca i64
  %t88 = alloca i64
  %t99 = alloca i8
  %t126 = alloca i8
  store i32 %a0, ptr %t0
  store { ptr, i64 } %a1, ptr %t1
  %t3 = load { ptr, i64 }, ptr %t1
  %t4 = call { i64, i32 } @"npk.png_chunks.keyword_end"({ ptr, i64 } %t3)
  %t5 = extractvalue { i64, i32 } %t4, 0
  %t6 = extractvalue { i64, i32 } %t4, 1
  %t7 = icmp ne i32 %t6, 0
  br i1 %t7, label %relay.err0, label %relay.ok1
relay.err0:
  call void @npk_chain_push(i32 100)
  %t8 = insertvalue { i32 } zeroinitializer, i32 %t6, 0
  ret { i32 } %t8
relay.ok1:
  store i64 %t5, ptr %t2
  %t10 = load { ptr, i64 }, ptr %t1
  %t11 = extractvalue { ptr, i64 } %t10, 1
  %t12 = load i64, ptr %t2
  %t13 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t11, i64 %t12)
  %t14 = extractvalue { i64, i1 } %t13, 0
  %t15 = extractvalue { i64, i1 } %t13, 1
  br i1 %t15, label %ovf.trap2, label %ovf.ok3
ovf.trap2:
  call void @npk_chain_reset(i32 101)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok3:
  %t16 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t14, i64 1)
  %t17 = extractvalue { i64, i1 } %t16, 0
  %t18 = extractvalue { i64, i1 } %t16, 1
  br i1 %t18, label %ovf.trap4, label %ovf.ok5
ovf.trap4:
  call void @npk_chain_reset(i32 101)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok5:
  store i64 %t17, ptr %t9
  %t19 = load i32, ptr %t0
  %t20 = load i32, ptr @"npk.png_chunks.sPLT"
  %t21 = icmp eq i32 %t19, %t20
  %t22 = zext i1 %t21 to i8
  %t23 = icmp ne i8 %t22, 0
  br i1 %t23, label %if.then6, label %if.else8
if.then6:
  %t24 = load i64, ptr %t9
  %t25 = icmp sle i64 %t24, 1
  %t26 = zext i1 %t25 to i8
  %t27 = icmp ne i8 %t26, 0
  br i1 %t27, label %if.then9, label %if.done10
if.then9:
  call void @npk_chain_reset(i32 102)
  %t28 = insertvalue { i32 } zeroinitializer, i32 185484737, 0
  ret { i32 } %t28
if.done10:
  store i64 6, ptr %t29
  %t31 = load { ptr, i64 }, ptr %t1
  %t32 = load i64, ptr %t2
  %t33 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t32, i64 1)
  %t34 = extractvalue { i64, i1 } %t33, 0
  %t35 = extractvalue { i64, i1 } %t33, 1
  br i1 %t35, label %ovf.trap11, label %ovf.ok12
ovf.trap11:
  call void @npk_chain_reset(i32 103)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok12:
  %t36 = extractvalue { ptr, i64 } %t31, 1
  %t37 = icmp ult i64 %t34, %t36
  br i1 %t37, label %idx.ok14, label %idx.oob13
idx.oob13:
  call void @npk_chain_reset(i32 103)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok14:
  %t38 = extractvalue { ptr, i64 } %t31, 0
  %t39 = getelementptr i8, ptr %t38, i64 %t34
  %t40 = load i8, ptr %t39
  store i8 %t40, ptr %t30
  %t41 = load i8, ptr %t30
  %t42 = icmp eq i8 %t41, 16
  %t43 = zext i1 %t42 to i8
  %t44 = icmp ne i8 %t43, 0
  br i1 %t44, label %if.then15, label %if.else17
if.then15:
  store i64 10, ptr %t29
  br label %if.done16
if.else17:
  %t45 = load i8, ptr %t30
  %t46 = icmp ne i8 %t45, 8
  %t47 = zext i1 %t46 to i8
  %t48 = icmp ne i8 %t47, 0
  br i1 %t48, label %if.then18, label %if.done19
if.then18:
  call void @npk_chain_reset(i32 104)
  %t49 = insertvalue { i32 } zeroinitializer, i32 185484737, 0
  ret { i32 } %t49
if.done19:
  br label %if.done16
if.done16:
  %t50 = load i64, ptr %t9
  %t51 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t50, i64 1)
  %t52 = extractvalue { i64, i1 } %t51, 0
  %t53 = extractvalue { i64, i1 } %t51, 1
  br i1 %t53, label %ovf.trap22, label %ovf.ok23
ovf.trap22:
  call void @npk_chain_reset(i32 105)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok23:
  %t54 = load i64, ptr %t29
  %t55 = icmp eq i64 %t54, 0
  br i1 %t55, label %div.zero26, label %div.chk25
div.zero26:
  call void @npk_chain_reset(i32 105)
  call void @npk_trap(i32 -4097)
  unreachable
div.chk25:
  %t56 = sub i64 0, %t52
  %t57 = icmp eq i64 %t52, %t56
  %t58 = icmp ne i64 %t52, 0
  %t59 = and i1 %t57, %t58
  %t60 = icmp eq i64 %t54, -1
  %t61 = and i1 %t59, %t60
  br i1 %t61, label %div.min27, label %div.ok24
div.min27:
  call void @npk_chain_reset(i32 105)
  call void @npk_trap(i32 -4098)
  unreachable
div.ok24:
  %t62 = srem i64 %t52, %t54
  %t63 = icmp ne i64 %t62, 0
  %t64 = zext i1 %t63 to i8
  %t65 = icmp ne i8 %t64, 0
  br i1 %t65, label %if.then20, label %if.done21
if.then20:
  call void @npk_chain_reset(i32 105)
  %t66 = insertvalue { i32 } zeroinitializer, i32 185484737, 0
  ret { i32 } %t66
if.done21:
  br label %if.done7
if.else8:
  %t67 = load i32, ptr %t0
  %t68 = load i32, ptr @"npk.png_chunks.iTXt"
  %t69 = icmp eq i32 %t67, %t68
  %t70 = zext i1 %t69 to i8
  %t71 = icmp ne i8 %t70, 0
  br i1 %t71, label %if.then28, label %if.else30
if.then28:
  %t72 = load i64, ptr %t9
  %t73 = icmp slt i64 %t72, 4
  %t74 = zext i1 %t73 to i8
  %t75 = icmp ne i8 %t74, 0
  br i1 %t75, label %if.then31, label %if.done32
if.then31:
  call void @npk_chain_reset(i32 106)
  %t76 = insertvalue { i32 } zeroinitializer, i32 185484737, 0
  ret { i32 } %t76
if.done32:
  %t78 = load { ptr, i64 }, ptr %t1
  %t79 = load i64, ptr %t2
  %t80 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t79, i64 3)
  %t81 = extractvalue { i64, i1 } %t80, 0
  %t82 = extractvalue { i64, i1 } %t80, 1
  br i1 %t82, label %ovf.trap33, label %ovf.ok34
ovf.trap33:
  call void @npk_chain_reset(i32 107)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok34:
  %t83 = call { i64, i32 } @"npk.png_chunks.nul_at"({ ptr, i64 } %t78, i64 %t81)
  %t84 = extractvalue { i64, i32 } %t83, 0
  %t85 = extractvalue { i64, i32 } %t83, 1
  %t86 = icmp ne i32 %t85, 0
  br i1 %t86, label %relay.err35, label %relay.ok36
relay.err35:
  call void @npk_chain_push(i32 107)
  %t87 = insertvalue { i32 } zeroinitializer, i32 %t85, 0
  ret { i32 } %t87
relay.ok36:
  store i64 %t84, ptr %t77
  %t89 = load { ptr, i64 }, ptr %t1
  %t90 = load i64, ptr %t77
  %t91 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t90, i64 1)
  %t92 = extractvalue { i64, i1 } %t91, 0
  %t93 = extractvalue { i64, i1 } %t91, 1
  br i1 %t93, label %ovf.trap37, label %ovf.ok38
ovf.trap37:
  call void @npk_chain_reset(i32 108)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok38:
  %t94 = call { i64, i32 } @"npk.png_chunks.nul_at"({ ptr, i64 } %t89, i64 %t92)
  %t95 = extractvalue { i64, i32 } %t94, 0
  %t96 = extractvalue { i64, i32 } %t94, 1
  %t97 = icmp ne i32 %t96, 0
  br i1 %t97, label %relay.err39, label %relay.ok40
relay.err39:
  call void @npk_chain_push(i32 108)
  %t98 = insertvalue { i32 } zeroinitializer, i32 %t96, 0
  ret { i32 } %t98
relay.ok40:
  store i64 %t95, ptr %t88
  %t100 = load { ptr, i64 }, ptr %t1
  %t101 = load i64, ptr %t2
  %t102 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t101, i64 1)
  %t103 = extractvalue { i64, i1 } %t102, 0
  %t104 = extractvalue { i64, i1 } %t102, 1
  br i1 %t104, label %ovf.trap45, label %ovf.ok46
ovf.trap45:
  call void @npk_chain_reset(i32 109)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok46:
  %t105 = extractvalue { ptr, i64 } %t100, 1
  %t106 = icmp ult i64 %t103, %t105
  br i1 %t106, label %idx.ok48, label %idx.oob47
idx.oob47:
  call void @npk_chain_reset(i32 109)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok48:
  %t107 = extractvalue { ptr, i64 } %t100, 0
  %t108 = getelementptr i8, ptr %t107, i64 %t103
  %t109 = load i8, ptr %t108
  %t110 = icmp eq i8 %t109, 1
  %t111 = zext i1 %t110 to i8
  %t112 = icmp ne i8 %t111, 0
  store i8 0, ptr %t99
  br i1 %t112, label %sc.rhs43, label %sc.done44
sc.rhs43:
  %t113 = load i64, ptr %t88
  %t114 = load { ptr, i64 }, ptr %t1
  %t115 = extractvalue { ptr, i64 } %t114, 1
  %t116 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t115, i64 1)
  %t117 = extractvalue { i64, i1 } %t116, 0
  %t118 = extractvalue { i64, i1 } %t116, 1
  br i1 %t118, label %ovf.trap49, label %ovf.ok50
ovf.trap49:
  call void @npk_chain_reset(i32 109)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok50:
  %t119 = icmp eq i64 %t113, %t117
  %t120 = zext i1 %t119 to i8
  %t121 = icmp ne i8 %t120, 0
  %t122 = zext i1 %t121 to i8
  store i8 %t122, ptr %t99
  br label %sc.done44
sc.done44:
  %t123 = load i8, ptr %t99
  %t124 = icmp ne i8 %t123, 0
  br i1 %t124, label %if.then41, label %if.done42
if.then41:
  call void @npk_chain_reset(i32 109)
  %t125 = insertvalue { i32 } zeroinitializer, i32 185484737, 0
  ret { i32 } %t125
if.done42:
  br label %if.done29
if.else30:
  %t127 = load i32, ptr %t0
  %t128 = load i32, ptr @"npk.png_chunks.tEXt"
  %t129 = icmp ne i32 %t127, %t128
  %t130 = zext i1 %t129 to i8
  %t131 = icmp ne i8 %t130, 0
  store i8 0, ptr %t126
  br i1 %t131, label %sc.rhs53, label %sc.done54
sc.rhs53:
  %t132 = load i64, ptr %t9
  %t133 = icmp slt i64 %t132, 2
  %t134 = zext i1 %t133 to i8
  %t135 = icmp ne i8 %t134, 0
  %t136 = zext i1 %t135 to i8
  store i8 %t136, ptr %t126
  br label %sc.done54
sc.done54:
  %t137 = load i8, ptr %t126
  %t138 = icmp ne i8 %t137, 0
  br i1 %t138, label %if.then51, label %if.done52
if.then51:
  call void @npk_chain_reset(i32 110)
  %t139 = insertvalue { i32 } zeroinitializer, i32 185484737, 0
  ret { i32 } %t139
if.done52:
  br label %if.done29
if.done29:
  br label %if.done7
if.done7:
  ret { i32 } { i32 0 }
}

define { i32 } @"npk.png_chunks.skipped_shape"(ptr %a0, %"npk.png_chunks.Chunk" %a1) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca ptr
  %t1 = alloca %"npk.png_chunks.Chunk"
  %t2 = alloca i32
  %t7 = alloca i64
  %t10 = alloca i64
  %t42 = alloca i8
  %t72 = alloca i8
  %t87 = alloca i8
  %t88 = alloca i8
  %t124 = alloca i8
  %t140 = alloca i8
  %t141 = alloca i8
  %t142 = alloca i8
  %t143 = alloca i8
  store ptr %a0, ptr %t0
  store %"npk.png_chunks.Chunk" %a1, ptr %t1
  %t3 = load ptr, ptr %t0
  %t4 = load %"npk.png_chunks.PngHead", ptr %t3
  %t5 = extractvalue %"npk.png_chunks.PngHead" %t4, 0
  %t6 = extractvalue %"npk.png_chunks.Ihdr" %t5, 3
  store i32 %t6, ptr %t2
  %t8 = load %"npk.png_chunks.Chunk", ptr %t1
  %t9 = extractvalue %"npk.png_chunks.Chunk" %t8, 0
  br label %pk6.t0
pk6.t0:
  %t11 = icmp eq i32 %t9, 1665684045
  br i1 %t11, label %pk6.arm0, label %pk6.t1
pk6.arm0:
  store i64 32, ptr %t10
  br label %pk6.done
pk6.t1:
  %t12 = icmp eq i32 %t9, 1732332865
  br i1 %t12, label %pk6.arm1, label %pk6.t2
pk6.arm1:
  store i64 4, ptr %t10
  br label %pk6.done
pk6.t2:
  %t13 = icmp eq i32 %t9, 1934772034
  br i1 %t13, label %pk6.arm2, label %pk6.t3
pk6.arm2:
  store i64 1, ptr %t10
  br label %pk6.done
pk6.t3:
  %t14 = icmp eq i32 %t9, 1665745744
  br i1 %t14, label %pk6.arm3, label %pk6.t4
pk6.arm3:
  store i64 4, ptr %t10
  br label %pk6.done
pk6.t4:
  %t15 = icmp eq i32 %t9, 1833190230
  br i1 %t15, label %pk6.arm4, label %pk6.t5
pk6.arm4:
  store i64 24, ptr %t10
  br label %pk6.done
pk6.t5:
  %t16 = icmp eq i32 %t9, 1665944649
  br i1 %t16, label %pk6.arm5, label %pk6.t6
pk6.arm5:
  store i64 8, ptr %t10
  br label %pk6.done
pk6.t6:
  %t17 = icmp eq i32 %t9, 1883789683
  br i1 %t17, label %pk6.arm6, label %pk6.t7
pk6.arm6:
  store i64 9, ptr %t10
  br label %pk6.done
pk6.t7:
  %t18 = icmp eq i32 %t9, 1866876531
  br i1 %t18, label %pk6.arm7, label %pk6.t8
pk6.arm7:
  store i64 9, ptr %t10
  br label %pk6.done
pk6.t8:
  %t19 = icmp eq i32 %t9, 1950960965
  br i1 %t19, label %pk6.arm8, label %pk6.t9
pk6.arm8:
  store i64 7, ptr %t10
  br label %pk6.done
pk6.t9:
  %t20 = icmp eq i32 %t9, 1933723988
  br i1 %t20, label %pk6.arm9, label %pk6.t10
pk6.arm9:
  %t21 = load i32, ptr %t2
  %t22 = icmp eq i32 %t21, 3
  %t23 = zext i1 %t22 to i8
  %t24 = icmp ne i8 %t23, 0
  br i1 %t24, label %if.then0, label %if.done1
if.then0:
  store i64 3, ptr %t10
  br label %pk6.done
if.done1:
  %t25 = load i32, ptr %t2
  %t26 = call { i32, i32 } @"npk.png_chunks.channels"(i32 %t25)
  %t27 = extractvalue { i32, i32 } %t26, 0
  %t28 = sext i32 %t27 to i64
  store i64 %t28, ptr %t10
  br label %pk6.done
pk6.t10:
  %t29 = icmp eq i32 %t9, 1649100612
  br i1 %t29, label %pk6.arm10, label %pk6.t11
pk6.arm10:
  %t30 = load i32, ptr %t2
  %t31 = icmp eq i32 %t30, 3
  %t32 = zext i1 %t31 to i8
  %t33 = icmp ne i8 %t32, 0
  br i1 %t33, label %if.then2, label %if.done3
if.then2:
  %t34 = load ptr, ptr %t0
  %t35 = load %"npk.png_chunks.PngHead", ptr %t34
  %t36 = extractvalue %"npk.png_chunks.PngHead" %t35, 1
  %t37 = extractvalue %"npk.png_chunks.Plte" %t36, 0
  %t38 = icmp eq i32 %t37, 0
  %t39 = zext i1 %t38 to i8
  %t40 = icmp ne i8 %t39, 0
  br i1 %t40, label %if.then4, label %if.done5
if.then4:
  call void @npk_chain_reset(i32 111)
  %t41 = insertvalue { i32 } zeroinitializer, i32 185484737, 0
  ret { i32 } %t41
if.done5:
  store i64 1, ptr %t10
  br label %pk6.done
if.done3:
  %t43 = load i32, ptr %t2
  %t44 = icmp eq i32 %t43, 0
  %t45 = zext i1 %t44 to i8
  %t46 = icmp ne i8 %t45, 0
  store i8 1, ptr %t42
  br i1 %t46, label %sc.done9, label %sc.rhs8
sc.rhs8:
  %t47 = load i32, ptr %t2
  %t48 = icmp eq i32 %t47, 4
  %t49 = zext i1 %t48 to i8
  %t50 = icmp ne i8 %t49, 0
  %t51 = zext i1 %t50 to i8
  store i8 %t51, ptr %t42
  br label %sc.done9
sc.done9:
  %t52 = load i8, ptr %t42
  %t53 = icmp ne i8 %t52, 0
  br i1 %t53, label %if.then6, label %if.done7
if.then6:
  store i64 2, ptr %t10
  br label %pk6.done
if.done7:
  store i64 6, ptr %t10
  br label %pk6.done
pk6.t11:
  %t54 = icmp eq i32 %t9, 1749635924
  br i1 %t54, label %pk6.arm11, label %pk6.t12
pk6.arm11:
  %t55 = load ptr, ptr %t0
  %t56 = load %"npk.png_chunks.PngHead", ptr %t55
  %t57 = extractvalue %"npk.png_chunks.PngHead" %t56, 1
  %t58 = extractvalue %"npk.png_chunks.Plte" %t57, 0
  %t59 = icmp eq i32 %t58, 0
  %t60 = zext i1 %t59 to i8
  %t61 = icmp ne i8 %t60, 0
  br i1 %t61, label %if.then10, label %if.done11
if.then10:
  call void @npk_chain_reset(i32 112)
  %t62 = insertvalue { i32 } zeroinitializer, i32 185484737, 0
  ret { i32 } %t62
if.done11:
  %t63 = load ptr, ptr %t0
  %t64 = load %"npk.png_chunks.PngHead", ptr %t63
  %t65 = extractvalue %"npk.png_chunks.PngHead" %t64, 1
  %t66 = extractvalue %"npk.png_chunks.Plte" %t65, 0
  %t67 = sext i32 %t66 to i64
  %t68 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %t67, i64 2)
  %t69 = extractvalue { i64, i1 } %t68, 0
  %t70 = extractvalue { i64, i1 } %t68, 1
  br i1 %t70, label %ovf.trap12, label %ovf.ok13
ovf.trap12:
  call void @npk_chain_reset(i32 113)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok13:
  store i64 %t69, ptr %t10
  br label %pk6.done
pk6.t12:
  br label %pk6.arm12
pk6.arm12:
  store i64 -1, ptr %t10
  br label %pk6.done
pk6.none:
  unreachable
pk6.done:
  %t71 = load i64, ptr %t10
  store i64 %t71, ptr %t7
  %t73 = load i64, ptr %t7
  %t74 = icmp sge i64 %t73, 0
  %t75 = zext i1 %t74 to i8
  %t76 = icmp ne i8 %t75, 0
  store i8 0, ptr %t72
  br i1 %t76, label %sc.rhs16, label %sc.done17
sc.rhs16:
  %t77 = load i64, ptr %t7
  %t78 = load %"npk.png_chunks.Chunk", ptr %t1
  %t79 = extractvalue %"npk.png_chunks.Chunk" %t78, 2
  %t80 = icmp ne i64 %t77, %t79
  %t81 = zext i1 %t80 to i8
  %t82 = icmp ne i8 %t81, 0
  %t83 = zext i1 %t82 to i8
  store i8 %t83, ptr %t72
  br label %sc.done17
sc.done17:
  %t84 = load i8, ptr %t72
  %t85 = icmp ne i8 %t84, 0
  br i1 %t85, label %if.then14, label %if.done15
if.then14:
  call void @npk_chain_reset(i32 114)
  %t86 = insertvalue { i32 } zeroinitializer, i32 185484737, 0
  ret { i32 } %t86
if.done15:
  %t89 = load %"npk.png_chunks.Chunk", ptr %t1
  %t90 = extractvalue %"npk.png_chunks.Chunk" %t89, 0
  %t91 = load i32, ptr @"npk.png_chunks.bKGD"
  %t92 = icmp eq i32 %t90, %t91
  %t93 = zext i1 %t92 to i8
  %t94 = icmp ne i8 %t93, 0
  store i8 0, ptr %t88
  br i1 %t94, label %sc.rhs22, label %sc.done23
sc.rhs22:
  %t95 = load i32, ptr %t2
  %t96 = icmp eq i32 %t95, 3
  %t97 = zext i1 %t96 to i8
  %t98 = icmp ne i8 %t97, 0
  %t99 = zext i1 %t98 to i8
  store i8 %t99, ptr %t88
  br label %sc.done23
sc.done23:
  %t100 = load i8, ptr %t88
  %t101 = icmp ne i8 %t100, 0
  store i8 0, ptr %t87
  br i1 %t101, label %sc.rhs20, label %sc.done21
sc.rhs20:
  %t102 = load ptr, ptr %t0
  %t103 = load %"npk.png_chunks.PngHead", ptr %t102
  %t104 = extractvalue %"npk.png_chunks.PngHead" %t103, 4
  %t105 = load %"npk.png_chunks.Chunk", ptr %t1
  %t106 = extractvalue %"npk.png_chunks.Chunk" %t105, 1
  %t107 = extractvalue { ptr, i64 } %t104, 1
  %t108 = icmp ult i64 %t106, %t107
  br i1 %t108, label %idx.ok25, label %idx.oob24
idx.oob24:
  call void @npk_chain_reset(i32 115)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok25:
  %t109 = extractvalue { ptr, i64 } %t104, 0
  %t110 = getelementptr i8, ptr %t109, i64 %t106
  %t111 = load i8, ptr %t110
  %t112 = zext i8 %t111 to i32
  %t113 = load ptr, ptr %t0
  %t114 = load %"npk.png_chunks.PngHead", ptr %t113
  %t115 = extractvalue %"npk.png_chunks.PngHead" %t114, 1
  %t116 = extractvalue %"npk.png_chunks.Plte" %t115, 0
  %t117 = icmp sge i32 %t112, %t116
  %t118 = zext i1 %t117 to i8
  %t119 = icmp ne i8 %t118, 0
  %t120 = zext i1 %t119 to i8
  store i8 %t120, ptr %t87
  br label %sc.done21
sc.done21:
  %t121 = load i8, ptr %t87
  %t122 = icmp ne i8 %t121, 0
  br i1 %t122, label %if.then18, label %if.done19
if.then18:
  call void @npk_chain_reset(i32 115)
  %t123 = insertvalue { i32 } zeroinitializer, i32 185484737, 0
  ret { i32 } %t123
if.done19:
  %t125 = load %"npk.png_chunks.Chunk", ptr %t1
  %t126 = extractvalue %"npk.png_chunks.Chunk" %t125, 0
  %t127 = load i32, ptr @"npk.png_chunks.eXIf"
  %t128 = icmp eq i32 %t126, %t127
  %t129 = zext i1 %t128 to i8
  %t130 = icmp ne i8 %t129, 0
  store i8 0, ptr %t124
  br i1 %t130, label %sc.rhs28, label %sc.done29
sc.rhs28:
  %t131 = load %"npk.png_chunks.Chunk", ptr %t1
  %t132 = extractvalue %"npk.png_chunks.Chunk" %t131, 2
  %t133 = icmp slt i64 %t132, 4
  %t134 = zext i1 %t133 to i8
  %t135 = icmp ne i8 %t134, 0
  %t136 = zext i1 %t135 to i8
  store i8 %t136, ptr %t124
  br label %sc.done29
sc.done29:
  %t137 = load i8, ptr %t124
  %t138 = icmp ne i8 %t137, 0
  br i1 %t138, label %if.then26, label %if.done27
if.then26:
  call void @npk_chain_reset(i32 116)
  %t139 = insertvalue { i32 } zeroinitializer, i32 185484737, 0
  ret { i32 } %t139
if.done27:
  %t144 = load %"npk.png_chunks.Chunk", ptr %t1
  %t145 = extractvalue %"npk.png_chunks.Chunk" %t144, 0
  %t146 = load i32, ptr @"npk.png_chunks.sPLT"
  %t147 = icmp eq i32 %t145, %t146
  %t148 = zext i1 %t147 to i8
  %t149 = icmp ne i8 %t148, 0
  store i8 1, ptr %t143
  br i1 %t149, label %sc.done39, label %sc.rhs38
sc.rhs38:
  %t150 = load %"npk.png_chunks.Chunk", ptr %t1
  %t151 = extractvalue %"npk.png_chunks.Chunk" %t150, 0
  %t152 = load i32, ptr @"npk.png_chunks.iCCP"
  %t153 = icmp eq i32 %t151, %t152
  %t154 = zext i1 %t153 to i8
  %t155 = icmp ne i8 %t154, 0
  %t156 = zext i1 %t155 to i8
  store i8 %t156, ptr %t143
  br label %sc.done39
sc.done39:
  %t157 = load i8, ptr %t143
  %t158 = icmp ne i8 %t157, 0
  store i8 1, ptr %t142
  br i1 %t158, label %sc.done37, label %sc.rhs36
sc.rhs36:
  %t159 = load %"npk.png_chunks.Chunk", ptr %t1
  %t160 = extractvalue %"npk.png_chunks.Chunk" %t159, 0
  %t161 = load i32, ptr @"npk.png_chunks.tEXt"
  %t162 = icmp eq i32 %t160, %t161
  %t163 = zext i1 %t162 to i8
  %t164 = icmp ne i8 %t163, 0
  %t165 = zext i1 %t164 to i8
  store i8 %t165, ptr %t142
  br label %sc.done37
sc.done37:
  %t166 = load i8, ptr %t142
  %t167 = icmp ne i8 %t166, 0
  store i8 1, ptr %t141
  br i1 %t167, label %sc.done35, label %sc.rhs34
sc.rhs34:
  %t168 = load %"npk.png_chunks.Chunk", ptr %t1
  %t169 = extractvalue %"npk.png_chunks.Chunk" %t168, 0
  %t170 = load i32, ptr @"npk.png_chunks.zTXt"
  %t171 = icmp eq i32 %t169, %t170
  %t172 = zext i1 %t171 to i8
  %t173 = icmp ne i8 %t172, 0
  %t174 = zext i1 %t173 to i8
  store i8 %t174, ptr %t141
  br label %sc.done35
sc.done35:
  %t175 = load i8, ptr %t141
  %t176 = icmp ne i8 %t175, 0
  store i8 1, ptr %t140
  br i1 %t176, label %sc.done33, label %sc.rhs32
sc.rhs32:
  %t177 = load %"npk.png_chunks.Chunk", ptr %t1
  %t178 = extractvalue %"npk.png_chunks.Chunk" %t177, 0
  %t179 = load i32, ptr @"npk.png_chunks.iTXt"
  %t180 = icmp eq i32 %t178, %t179
  %t181 = zext i1 %t180 to i8
  %t182 = icmp ne i8 %t181, 0
  %t183 = zext i1 %t182 to i8
  store i8 %t183, ptr %t140
  br label %sc.done33
sc.done33:
  %t184 = load i8, ptr %t140
  %t185 = icmp ne i8 %t184, 0
  br i1 %t185, label %if.then30, label %if.done31
if.then30:
  %t186 = load %"npk.png_chunks.Chunk", ptr %t1
  %t187 = extractvalue %"npk.png_chunks.Chunk" %t186, 0
  %t188 = load ptr, ptr %t0
  %t189 = load %"npk.png_chunks.PngHead", ptr %t188
  %t190 = extractvalue %"npk.png_chunks.PngHead" %t189, 4
  %t191 = extractvalue { ptr, i64 } %t190, 0
  %t192 = extractvalue { ptr, i64 } %t190, 1
  %t193 = load %"npk.png_chunks.Chunk", ptr %t1
  %t194 = extractvalue %"npk.png_chunks.Chunk" %t193, 1
  %t195 = load %"npk.png_chunks.Chunk", ptr %t1
  %t196 = extractvalue %"npk.png_chunks.Chunk" %t195, 1
  %t197 = load %"npk.png_chunks.Chunk", ptr %t1
  %t198 = extractvalue %"npk.png_chunks.Chunk" %t197, 2
  %t199 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t196, i64 %t198)
  %t200 = extractvalue { i64, i1 } %t199, 0
  %t201 = extractvalue { i64, i1 } %t199, 1
  br i1 %t201, label %ovf.trap40, label %ovf.ok41
ovf.trap40:
  call void @npk_chain_reset(i32 117)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok41:
  %t202 = icmp ule i64 %t194, %t200
  %t203 = icmp ule i64 %t200, %t192
  %t204 = and i1 %t202, %t203
  br i1 %t204, label %rng.ok43, label %rng.oob42
rng.oob42:
  call void @npk_chain_reset(i32 117)
  call void @npk_trap(i32 -4099)
  unreachable
rng.ok43:
  %t205 = getelementptr i8, ptr %t191, i64 %t194
  %t206 = sub i64 %t200, %t194
  %t207 = insertvalue { ptr, i64 } zeroinitializer, ptr %t205, 0
  %t208 = insertvalue { ptr, i64 } %t207, i64 %t206, 1
  %t209 = call { i32 } @"npk.png_chunks.variable_shape"(i32 %t187, { ptr, i64 } %t208)
  %t210 = extractvalue { i32 } %t209, 0
  %t211 = icmp ne i32 %t210, 0
  br i1 %t211, label %relay.err44, label %relay.ok45
relay.err44:
  call void @npk_chain_push(i32 117)
  %t212 = insertvalue { i32 } zeroinitializer, i32 %t210, 0
  ret { i32 } %t212
relay.ok45:
  br label %if.done31
if.done31:
  ret { i32 } { i32 0 }
}

define { i32, i32 } @"npk.png_chunks.name_bit"({ ptr, i64 } %a0, i64 %a1) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca { ptr, i64 }
  %t1 = alloca i64
  %t2 = alloca i64
  store { ptr, i64 } %a0, ptr %t0
  store i64 %a1, ptr %t1
  %t3 = load i64, ptr %t1
  %t4 = icmp eq i64 8, 0
  br i1 %t4, label %div.zero2, label %div.chk1
div.zero2:
  call void @npk_chain_reset(i32 118)
  call void @npk_trap(i32 -4097)
  unreachable
div.chk1:
  %t5 = sub i64 0, %t3
  %t6 = icmp eq i64 %t3, %t5
  %t7 = icmp ne i64 %t3, 0
  %t8 = and i1 %t6, %t7
  %t9 = icmp eq i64 8, -1
  %t10 = and i1 %t8, %t9
  br i1 %t10, label %div.min3, label %div.ok0
div.min3:
  call void @npk_chain_reset(i32 118)
  call void @npk_trap(i32 -4098)
  unreachable
div.ok0:
  %t11 = sdiv i64 %t3, 8
  store i64 %t11, ptr %t2
  %t12 = load i64, ptr %t2
  %t13 = load { ptr, i64 }, ptr %t0
  %t14 = extractvalue { ptr, i64 } %t13, 1
  %t15 = icmp sge i64 %t12, %t14
  %t16 = zext i1 %t15 to i8
  %t17 = icmp ne i8 %t16, 0
  br i1 %t17, label %if.then4, label %if.done5
if.then4:
  %t18 = insertvalue { i32, i32 } zeroinitializer, i32 0, 0
  %t19 = insertvalue { i32, i32 } %t18, i32 0, 1
  ret { i32, i32 } %t19
if.done5:
  %t20 = load { ptr, i64 }, ptr %t0
  %t21 = load i64, ptr %t2
  %t22 = extractvalue { ptr, i64 } %t20, 1
  %t23 = icmp ult i64 %t21, %t22
  br i1 %t23, label %idx.ok7, label %idx.oob6
idx.oob6:
  call void @npk_chain_reset(i32 119)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok7:
  %t24 = extractvalue { ptr, i64 } %t20, 0
  %t25 = getelementptr i8, ptr %t24, i64 %t21
  %t26 = load i8, ptr %t25
  %t27 = zext i8 %t26 to i32
  %t28 = load i64, ptr %t1
  %t29 = icmp eq i64 8, 0
  br i1 %t29, label %div.zero10, label %div.chk9
div.zero10:
  call void @npk_chain_reset(i32 119)
  call void @npk_trap(i32 -4097)
  unreachable
div.chk9:
  %t30 = sub i64 0, %t28
  %t31 = icmp eq i64 %t28, %t30
  %t32 = icmp ne i64 %t28, 0
  %t33 = and i1 %t31, %t32
  %t34 = icmp eq i64 8, -1
  %t35 = and i1 %t33, %t34
  br i1 %t35, label %div.min11, label %div.ok8
div.min11:
  call void @npk_chain_reset(i32 119)
  call void @npk_trap(i32 -4098)
  unreachable
div.ok8:
  %t36 = srem i64 %t28, 8
  %t37 = trunc i64 %t36 to i32
  %t38 = call { i32, i1 } @llvm.ssub.with.overflow.i32(i32 7, i32 %t37)
  %t39 = extractvalue { i32, i1 } %t38, 0
  %t40 = extractvalue { i32, i1 } %t38, 1
  br i1 %t40, label %ovf.trap12, label %ovf.ok13
ovf.trap12:
  call void @npk_chain_reset(i32 119)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok13:
  %t41 = icmp ult i32 %t39, 32
  br i1 %t41, label %sh.ok15, label %sh.range14
sh.range14:
  call void @npk_chain_reset(i32 119)
  call void @npk_trap(i32 -4115)
  unreachable
sh.ok15:
  %t42 = ashr i32 %t27, %t39
  %t43 = and i32 %t42, 1
  %t44 = insertvalue { i32, i32 } zeroinitializer, i32 %t43, 0
  %t45 = insertvalue { i32, i32 } %t44, i32 0, 1
  ret { i32, i32 } %t45
}

define { i32 } @"npk.png_chunks.add_name"(ptr %a0, ptr %a1, { ptr, i64 } %a2, %"npk.png_chunks.Chunk" %a3) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca ptr
  %t1 = alloca ptr
  %t2 = alloca { ptr, i64 }
  %t3 = alloca %"npk.png_chunks.Chunk"
  %t4 = alloca i64
  %t29 = alloca { ptr, i64 }
  %t48 = alloca i64
  %t59 = alloca i64
  %t60 = alloca i64
  %t61 = alloca i8
  %t72 = alloca %"npk.png_chunks.Fork"
  %t97 = alloca i64
  %t100 = alloca i64
  %t101 = alloca i64
  %t102 = alloca i8
  %t103 = alloca i8
  %t161 = alloca i8
  %t186 = alloca i64
  %t191 = alloca i64
  %t192 = alloca i8
  %t221 = alloca i64
  %t224 = alloca i64
  %t225 = alloca i32
  %t226 = alloca i64
  %t227 = alloca i8
  %t238 = alloca %"npk.png_chunks.Fork"
  %t271 = alloca %"npk.png_chunks.Fork"
  %t290 = alloca i64
  store ptr %a0, ptr %t0
  store ptr %a1, ptr %t1
  store { ptr, i64 } %a2, ptr %t2
  store %"npk.png_chunks.Chunk" %a3, ptr %t3
  %t5 = load { ptr, i64 }, ptr %t2
  %t6 = extractvalue { ptr, i64 } %t5, 0
  %t7 = extractvalue { ptr, i64 } %t5, 1
  %t8 = load %"npk.png_chunks.Chunk", ptr %t3
  %t9 = extractvalue %"npk.png_chunks.Chunk" %t8, 1
  %t10 = load %"npk.png_chunks.Chunk", ptr %t3
  %t11 = extractvalue %"npk.png_chunks.Chunk" %t10, 1
  %t12 = load %"npk.png_chunks.Chunk", ptr %t3
  %t13 = extractvalue %"npk.png_chunks.Chunk" %t12, 2
  %t14 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t11, i64 %t13)
  %t15 = extractvalue { i64, i1 } %t14, 0
  %t16 = extractvalue { i64, i1 } %t14, 1
  br i1 %t16, label %ovf.trap0, label %ovf.ok1
ovf.trap0:
  call void @npk_chain_reset(i32 120)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok1:
  %t17 = icmp ule i64 %t9, %t15
  %t18 = icmp ule i64 %t15, %t7
  %t19 = and i1 %t17, %t18
  br i1 %t19, label %rng.ok3, label %rng.oob2
rng.oob2:
  call void @npk_chain_reset(i32 120)
  call void @npk_trap(i32 -4099)
  unreachable
rng.ok3:
  %t20 = getelementptr i8, ptr %t6, i64 %t9
  %t21 = sub i64 %t15, %t9
  %t22 = insertvalue { ptr, i64 } zeroinitializer, ptr %t20, 0
  %t23 = insertvalue { ptr, i64 } %t22, i64 %t21, 1
  %t24 = call { i64, i32 } @"npk.png_chunks.keyword_end"({ ptr, i64 } %t23)
  %t25 = extractvalue { i64, i32 } %t24, 0
  %t26 = extractvalue { i64, i32 } %t24, 1
  %t27 = icmp ne i32 %t26, 0
  br i1 %t27, label %relay.err4, label %relay.ok5
relay.err4:
  call void @npk_chain_push(i32 120)
  %t28 = insertvalue { i32 } zeroinitializer, i32 %t26, 0
  ret { i32 } %t28
relay.ok5:
  store i64 %t25, ptr %t4
  %t30 = load { ptr, i64 }, ptr %t2
  %t31 = extractvalue { ptr, i64 } %t30, 0
  %t32 = extractvalue { ptr, i64 } %t30, 1
  %t33 = load %"npk.png_chunks.Chunk", ptr %t3
  %t34 = extractvalue %"npk.png_chunks.Chunk" %t33, 1
  %t35 = load %"npk.png_chunks.Chunk", ptr %t3
  %t36 = extractvalue %"npk.png_chunks.Chunk" %t35, 1
  %t37 = load i64, ptr %t4
  %t38 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t36, i64 %t37)
  %t39 = extractvalue { i64, i1 } %t38, 0
  %t40 = extractvalue { i64, i1 } %t38, 1
  br i1 %t40, label %ovf.trap6, label %ovf.ok7
ovf.trap6:
  call void @npk_chain_reset(i32 121)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok7:
  %t41 = icmp ule i64 %t34, %t39
  %t42 = icmp ule i64 %t39, %t32
  %t43 = and i1 %t41, %t42
  br i1 %t43, label %rng.ok9, label %rng.oob8
rng.oob8:
  call void @npk_chain_reset(i32 121)
  call void @npk_trap(i32 -4099)
  unreachable
rng.ok9:
  %t44 = getelementptr i8, ptr %t31, i64 %t34
  %t45 = sub i64 %t39, %t34
  %t46 = insertvalue { ptr, i64 } zeroinitializer, ptr %t44, 0
  %t47 = insertvalue { ptr, i64 } %t46, i64 %t45, 1
  store { ptr, i64 } %t47, ptr %t29
  %t49 = load ptr, ptr %t1
  %t50 = load i64, ptr %t49
  store i64 %t50, ptr %t48
  %t51 = load i64, ptr %t48
  %t52 = icmp eq i64 %t51, -1
  %t53 = zext i1 %t52 to i8
  %t54 = icmp ne i8 %t53, 0
  br i1 %t54, label %if.then10, label %if.done11
if.then10:
  %t55 = load ptr, ptr %t1
  %t56 = load %"npk.png_chunks.Chunk", ptr %t3
  %t57 = extractvalue %"npk.png_chunks.Chunk" %t56, 1
  %t58 = xor i64 %t57, -1
  store i64 %t58, ptr %t55
  ret { i32 } { i32 0 }
if.done11:
  store i64 640, ptr %t59
  store i8 0, ptr %t61
  br label %wh.head12
wh.head12:
  %t62 = load i64, ptr %t48
  %t63 = icmp sge i64 %t62, 0
  %t64 = zext i1 %t63 to i8
  %t65 = icmp ne i8 %t64, 0
  br i1 %t65, label %wh.body13, label %wh.done14
wh.body13:
  %t66 = load i64, ptr %t59
  %t67 = icmp sge i64 %t66, 0
  br i1 %t67, label %dec.nonneg.ok15, label %dec.nonneg.bad16
dec.nonneg.bad16:
  call void @npk_chain_reset(i32 122)
  call void @npk_trap(i32 -4119)
  unreachable
dec.nonneg.ok15:
  %t68 = load i8, ptr %t61
  %t69 = icmp ne i8 %t68, 0
  br i1 %t69, label %dec.cmp17, label %dec.keep18
dec.cmp17:
  %t70 = load i64, ptr %t60
  %t71 = icmp slt i64 %t66, %t70
  br i1 %t71, label %dec.keep18, label %dec.bad19
dec.bad19:
  call void @npk_chain_reset(i32 122)
  call void @npk_trap(i32 -4119)
  unreachable
dec.keep18:
  store i64 %t66, ptr %t60
  store i8 1, ptr %t61
  %t73 = load ptr, ptr %t0
  %t74 = load i64, ptr %t48
  %t75 = getelementptr %"npk.prelude.List<Fork>", ptr %t73, i32 0, i32 1
  %t76 = load i64, ptr %t75
  %t77 = icmp ult i64 %t74, %t76
  br i1 %t77, label %idx.ok21, label %idx.oob20
idx.oob20:
  call void @npk_chain_reset(i32 123)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok21:
  %t78 = getelementptr %"npk.prelude.List<Fork>", ptr %t73, i32 0, i32 0
  %t79 = load ptr, ptr %t78
  %t80 = getelementptr %"npk.png_chunks.Fork", ptr %t79, i64 %t74
  %t81 = load %"npk.png_chunks.Fork", ptr %t80
  store %"npk.png_chunks.Fork" %t81, ptr %t72
  %t82 = getelementptr %"npk.png_chunks.Fork", ptr %t72, i32 0, i32 1
  %t83 = load { ptr, i64 }, ptr %t29
  %t84 = load %"npk.png_chunks.Fork", ptr %t72
  %t85 = extractvalue %"npk.png_chunks.Fork" %t84, 0
  %t86 = call { i32, i32 } @"npk.png_chunks.name_bit"({ ptr, i64 } %t83, i64 %t85)
  %t87 = extractvalue { i32, i32 } %t86, 0
  %t88 = sext i32 %t87 to i64
  %t89 = icmp ult i64 %t88, 2
  br i1 %t89, label %idx.ok23, label %idx.oob22
idx.oob22:
  call void @npk_chain_reset(i32 124)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok23:
  %t90 = getelementptr [2 x i64], ptr %t82, i64 0, i64 %t88
  %t91 = load i64, ptr %t90
  store i64 %t91, ptr %t48
  %t92 = load %"npk.png_chunks.Fork", ptr %t72
  %t93 = extractvalue %"npk.png_chunks.Fork" %t92, 0
  %t94 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 639, i64 %t93)
  %t95 = extractvalue { i64, i1 } %t94, 0
  %t96 = extractvalue { i64, i1 } %t94, 1
  br i1 %t96, label %ovf.trap24, label %ovf.ok25
ovf.trap24:
  call void @npk_chain_reset(i32 125)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok25:
  store i64 %t95, ptr %t59
  br label %wh.head12
wh.done14:
  %t98 = load i64, ptr %t48
  %t99 = xor i64 %t98, -1
  store i64 %t99, ptr %t97
  store i64 0, ptr %t100
  store i8 0, ptr %t102
  br label %wh.head26
wh.head26:
  %t104 = load i64, ptr %t100
  %t105 = load i64, ptr %t4
  %t106 = icmp sle i64 %t104, %t105
  %t107 = zext i1 %t106 to i8
  %t108 = icmp ne i8 %t107, 0
  store i8 0, ptr %t103
  br i1 %t108, label %sc.rhs29, label %sc.done30
sc.rhs29:
  %t109 = load { ptr, i64 }, ptr %t2
  %t110 = load i64, ptr %t97
  %t111 = load i64, ptr %t100
  %t112 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t110, i64 %t111)
  %t113 = extractvalue { i64, i1 } %t112, 0
  %t114 = extractvalue { i64, i1 } %t112, 1
  br i1 %t114, label %ovf.trap31, label %ovf.ok32
ovf.trap31:
  call void @npk_chain_reset(i32 126)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok32:
  %t115 = extractvalue { ptr, i64 } %t109, 1
  %t116 = icmp ult i64 %t113, %t115
  br i1 %t116, label %idx.ok34, label %idx.oob33
idx.oob33:
  call void @npk_chain_reset(i32 126)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok34:
  %t117 = extractvalue { ptr, i64 } %t109, 0
  %t118 = getelementptr i8, ptr %t117, i64 %t113
  %t119 = load i8, ptr %t118
  %t120 = load { ptr, i64 }, ptr %t2
  %t121 = load %"npk.png_chunks.Chunk", ptr %t3
  %t122 = extractvalue %"npk.png_chunks.Chunk" %t121, 1
  %t123 = load i64, ptr %t100
  %t124 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t122, i64 %t123)
  %t125 = extractvalue { i64, i1 } %t124, 0
  %t126 = extractvalue { i64, i1 } %t124, 1
  br i1 %t126, label %ovf.trap35, label %ovf.ok36
ovf.trap35:
  call void @npk_chain_reset(i32 126)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok36:
  %t127 = extractvalue { ptr, i64 } %t120, 1
  %t128 = icmp ult i64 %t125, %t127
  br i1 %t128, label %idx.ok38, label %idx.oob37
idx.oob37:
  call void @npk_chain_reset(i32 126)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok38:
  %t129 = extractvalue { ptr, i64 } %t120, 0
  %t130 = getelementptr i8, ptr %t129, i64 %t125
  %t131 = load i8, ptr %t130
  %t132 = icmp eq i8 %t119, %t131
  %t133 = zext i1 %t132 to i8
  %t134 = icmp ne i8 %t133, 0
  %t135 = zext i1 %t134 to i8
  store i8 %t135, ptr %t103
  br label %sc.done30
sc.done30:
  %t136 = load i8, ptr %t103
  %t137 = icmp ne i8 %t136, 0
  br i1 %t137, label %wh.body27, label %wh.done28
wh.body27:
  %t138 = load i64, ptr %t4
  %t139 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t138, i64 1)
  %t140 = extractvalue { i64, i1 } %t139, 0
  %t141 = extractvalue { i64, i1 } %t139, 1
  br i1 %t141, label %ovf.trap39, label %ovf.ok40
ovf.trap39:
  call void @npk_chain_reset(i32 126)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok40:
  %t142 = load i64, ptr %t100
  %t143 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t140, i64 %t142)
  %t144 = extractvalue { i64, i1 } %t143, 0
  %t145 = extractvalue { i64, i1 } %t143, 1
  br i1 %t145, label %ovf.trap41, label %ovf.ok42
ovf.trap41:
  call void @npk_chain_reset(i32 126)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok42:
  %t146 = icmp sge i64 %t144, 0
  br i1 %t146, label %dec.nonneg.ok43, label %dec.nonneg.bad44
dec.nonneg.bad44:
  call void @npk_chain_reset(i32 126)
  call void @npk_trap(i32 -4119)
  unreachable
dec.nonneg.ok43:
  %t147 = load i8, ptr %t102
  %t148 = icmp ne i8 %t147, 0
  br i1 %t148, label %dec.cmp45, label %dec.keep46
dec.cmp45:
  %t149 = load i64, ptr %t101
  %t150 = icmp slt i64 %t144, %t149
  br i1 %t150, label %dec.keep46, label %dec.bad47
dec.bad47:
  call void @npk_chain_reset(i32 126)
  call void @npk_trap(i32 -4119)
  unreachable
dec.keep46:
  store i64 %t144, ptr %t101
  store i8 1, ptr %t102
  %t151 = load i64, ptr %t100
  %t152 = load i64, ptr %t4
  %t153 = icmp eq i64 %t151, %t152
  %t154 = zext i1 %t153 to i8
  %t155 = icmp ne i8 %t154, 0
  br i1 %t155, label %if.then48, label %if.done49
if.then48:
  call void @npk_chain_reset(i32 127)
  %t156 = insertvalue { i32 } zeroinitializer, i32 453023225, 0
  ret { i32 } %t156
if.done49:
  %t157 = load i64, ptr %t100
  %t158 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t157, i64 1)
  %t159 = extractvalue { i64, i1 } %t158, 0
  %t160 = extractvalue { i64, i1 } %t158, 1
  br i1 %t160, label %ovf.trap50, label %ovf.ok51
ovf.trap50:
  call void @npk_chain_reset(i32 128)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok51:
  store i64 %t159, ptr %t100
  br label %wh.head26
wh.done28:
  %t162 = load { ptr, i64 }, ptr %t2
  %t163 = load i64, ptr %t97
  %t164 = load i64, ptr %t100
  %t165 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t163, i64 %t164)
  %t166 = extractvalue { i64, i1 } %t165, 0
  %t167 = extractvalue { i64, i1 } %t165, 1
  br i1 %t167, label %ovf.trap52, label %ovf.ok53
ovf.trap52:
  call void @npk_chain_reset(i32 129)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok53:
  %t168 = extractvalue { ptr, i64 } %t162, 1
  %t169 = icmp ult i64 %t166, %t168
  br i1 %t169, label %idx.ok55, label %idx.oob54
idx.oob54:
  call void @npk_chain_reset(i32 129)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok55:
  %t170 = extractvalue { ptr, i64 } %t162, 0
  %t171 = getelementptr i8, ptr %t170, i64 %t166
  %t172 = load i8, ptr %t171
  %t173 = load { ptr, i64 }, ptr %t2
  %t174 = load %"npk.png_chunks.Chunk", ptr %t3
  %t175 = extractvalue %"npk.png_chunks.Chunk" %t174, 1
  %t176 = load i64, ptr %t100
  %t177 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t175, i64 %t176)
  %t178 = extractvalue { i64, i1 } %t177, 0
  %t179 = extractvalue { i64, i1 } %t177, 1
  br i1 %t179, label %ovf.trap56, label %ovf.ok57
ovf.trap56:
  call void @npk_chain_reset(i32 129)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok57:
  %t180 = extractvalue { ptr, i64 } %t173, 1
  %t181 = icmp ult i64 %t178, %t180
  br i1 %t181, label %idx.ok59, label %idx.oob58
idx.oob58:
  call void @npk_chain_reset(i32 129)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok59:
  %t182 = extractvalue { ptr, i64 } %t173, 0
  %t183 = getelementptr i8, ptr %t182, i64 %t178
  %t184 = load i8, ptr %t183
  %t185 = xor i8 %t172, %t184
  store i8 %t185, ptr %t161
  %t187 = load i64, ptr %t100
  %t188 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %t187, i64 8)
  %t189 = extractvalue { i64, i1 } %t188, 0
  %t190 = extractvalue { i64, i1 } %t188, 1
  br i1 %t190, label %ovf.trap60, label %ovf.ok61
ovf.trap60:
  call void @npk_chain_reset(i32 130)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok61:
  store i64 %t189, ptr %t186
  store i8 0, ptr %t192
  br label %wh.head62
wh.head62:
  %t193 = load i8, ptr %t161
  %t194 = and i8 %t193, 128
  %t195 = icmp eq i8 %t194, 0
  %t196 = zext i1 %t195 to i8
  %t197 = icmp ne i8 %t196, 0
  br i1 %t197, label %wh.body63, label %wh.done64
wh.body63:
  %t198 = load i64, ptr %t186
  %t199 = icmp eq i64 8, 0
  br i1 %t199, label %div.zero67, label %div.chk66
div.zero67:
  call void @npk_chain_reset(i32 131)
  call void @npk_trap(i32 -4097)
  unreachable
div.chk66:
  %t200 = sub i64 0, %t198
  %t201 = icmp eq i64 %t198, %t200
  %t202 = icmp ne i64 %t198, 0
  %t203 = and i1 %t201, %t202
  %t204 = icmp eq i64 8, -1
  %t205 = and i1 %t203, %t204
  br i1 %t205, label %div.min68, label %div.ok65
div.min68:
  call void @npk_chain_reset(i32 131)
  call void @npk_trap(i32 -4098)
  unreachable
div.ok65:
  %t206 = srem i64 %t198, 8
  %t207 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 8, i64 %t206)
  %t208 = extractvalue { i64, i1 } %t207, 0
  %t209 = extractvalue { i64, i1 } %t207, 1
  br i1 %t209, label %ovf.trap69, label %ovf.ok70
ovf.trap69:
  call void @npk_chain_reset(i32 131)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok70:
  %t210 = icmp sge i64 %t208, 0
  br i1 %t210, label %dec.nonneg.ok71, label %dec.nonneg.bad72
dec.nonneg.bad72:
  call void @npk_chain_reset(i32 131)
  call void @npk_trap(i32 -4119)
  unreachable
dec.nonneg.ok71:
  %t211 = load i8, ptr %t192
  %t212 = icmp ne i8 %t211, 0
  br i1 %t212, label %dec.cmp73, label %dec.keep74
dec.cmp73:
  %t213 = load i64, ptr %t191
  %t214 = icmp slt i64 %t208, %t213
  br i1 %t214, label %dec.keep74, label %dec.bad75
dec.bad75:
  call void @npk_chain_reset(i32 131)
  call void @npk_trap(i32 -4119)
  unreachable
dec.keep74:
  store i64 %t208, ptr %t191
  store i8 1, ptr %t192
  %t215 = load i8, ptr %t161
  %t216 = shl i8 %t215, 1
  store i8 %t216, ptr %t161
  %t217 = load i64, ptr %t186
  %t218 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t217, i64 1)
  %t219 = extractvalue { i64, i1 } %t218, 0
  %t220 = extractvalue { i64, i1 } %t218, 1
  br i1 %t220, label %ovf.trap76, label %ovf.ok77
ovf.trap76:
  call void @npk_chain_reset(i32 132)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok77:
  store i64 %t219, ptr %t186
  br label %wh.head62
wh.done64:
  %t222 = load ptr, ptr %t1
  %t223 = load i64, ptr %t222
  store i64 %t223, ptr %t221
  store i64 -1, ptr %t224
  store i32 0, ptr %t225
  store i64 640, ptr %t59
  store i8 0, ptr %t227
  br label %wh.head78
wh.head78:
  %t228 = load i64, ptr %t221
  %t229 = icmp sge i64 %t228, 0
  %t230 = zext i1 %t229 to i8
  %t231 = icmp ne i8 %t230, 0
  br i1 %t231, label %wh.body79, label %wh.done80
wh.body79:
  %t232 = load i64, ptr %t59
  %t233 = icmp sge i64 %t232, 0
  br i1 %t233, label %dec.nonneg.ok81, label %dec.nonneg.bad82
dec.nonneg.bad82:
  call void @npk_chain_reset(i32 133)
  call void @npk_trap(i32 -4119)
  unreachable
dec.nonneg.ok81:
  %t234 = load i8, ptr %t227
  %t235 = icmp ne i8 %t234, 0
  br i1 %t235, label %dec.cmp83, label %dec.keep84
dec.cmp83:
  %t236 = load i64, ptr %t226
  %t237 = icmp slt i64 %t232, %t236
  br i1 %t237, label %dec.keep84, label %dec.bad85
dec.bad85:
  call void @npk_chain_reset(i32 133)
  call void @npk_trap(i32 -4119)
  unreachable
dec.keep84:
  store i64 %t232, ptr %t226
  store i8 1, ptr %t227
  %t239 = load ptr, ptr %t0
  %t240 = load i64, ptr %t221
  %t241 = getelementptr %"npk.prelude.List<Fork>", ptr %t239, i32 0, i32 1
  %t242 = load i64, ptr %t241
  %t243 = icmp ult i64 %t240, %t242
  br i1 %t243, label %idx.ok87, label %idx.oob86
idx.oob86:
  call void @npk_chain_reset(i32 134)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok87:
  %t244 = getelementptr %"npk.prelude.List<Fork>", ptr %t239, i32 0, i32 0
  %t245 = load ptr, ptr %t244
  %t246 = getelementptr %"npk.png_chunks.Fork", ptr %t245, i64 %t240
  %t247 = load %"npk.png_chunks.Fork", ptr %t246
  store %"npk.png_chunks.Fork" %t247, ptr %t238
  %t248 = load %"npk.png_chunks.Fork", ptr %t238
  %t249 = extractvalue %"npk.png_chunks.Fork" %t248, 0
  %t250 = load i64, ptr %t186
  %t251 = icmp sge i64 %t249, %t250
  %t252 = zext i1 %t251 to i8
  %t253 = icmp ne i8 %t252, 0
  br i1 %t253, label %if.then88, label %if.done89
if.then88:
  br label %wh.done80
if.done89:
  %t254 = load i64, ptr %t221
  store i64 %t254, ptr %t224
  %t255 = load { ptr, i64 }, ptr %t29
  %t256 = load %"npk.png_chunks.Fork", ptr %t238
  %t257 = extractvalue %"npk.png_chunks.Fork" %t256, 0
  %t258 = call { i32, i32 } @"npk.png_chunks.name_bit"({ ptr, i64 } %t255, i64 %t257)
  %t259 = extractvalue { i32, i32 } %t258, 0
  store i32 %t259, ptr %t225
  %t260 = getelementptr %"npk.png_chunks.Fork", ptr %t238, i32 0, i32 1
  %t261 = load i32, ptr %t225
  %t262 = sext i32 %t261 to i64
  %t263 = icmp ult i64 %t262, 2
  br i1 %t263, label %idx.ok91, label %idx.oob90
idx.oob90:
  call void @npk_chain_reset(i32 135)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok91:
  %t264 = getelementptr [2 x i64], ptr %t260, i64 0, i64 %t262
  %t265 = load i64, ptr %t264
  store i64 %t265, ptr %t221
  %t266 = load %"npk.png_chunks.Fork", ptr %t238
  %t267 = extractvalue %"npk.png_chunks.Fork" %t266, 0
  %t268 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 639, i64 %t267)
  %t269 = extractvalue { i64, i1 } %t268, 0
  %t270 = extractvalue { i64, i1 } %t268, 1
  br i1 %t270, label %ovf.trap92, label %ovf.ok93
ovf.trap92:
  call void @npk_chain_reset(i32 136)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok93:
  store i64 %t269, ptr %t59
  br label %wh.head78
wh.done80:
  %t272 = load i64, ptr %t186
  %t273 = insertvalue %"npk.png_chunks.Fork" zeroinitializer, i64 %t272, 0
  %t274 = load i64, ptr %t221
  %t275 = insertvalue [2 x i64] zeroinitializer, i64 %t274, 0
  %t276 = load i64, ptr %t221
  %t277 = insertvalue [2 x i64] %t275, i64 %t276, 1
  %t278 = insertvalue %"npk.png_chunks.Fork" %t273, [2 x i64] %t277, 1
  store %"npk.png_chunks.Fork" %t278, ptr %t271
  %t279 = getelementptr %"npk.png_chunks.Fork", ptr %t271, i32 0, i32 1
  %t280 = load { ptr, i64 }, ptr %t29
  %t281 = load i64, ptr %t186
  %t282 = call { i32, i32 } @"npk.png_chunks.name_bit"({ ptr, i64 } %t280, i64 %t281)
  %t283 = extractvalue { i32, i32 } %t282, 0
  %t284 = sext i32 %t283 to i64
  %t285 = icmp ult i64 %t284, 2
  br i1 %t285, label %idx.ok95, label %idx.oob94
idx.oob94:
  call void @npk_chain_reset(i32 137)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok95:
  %t286 = getelementptr [2 x i64], ptr %t279, i64 0, i64 %t284
  %t287 = load %"npk.png_chunks.Chunk", ptr %t3
  %t288 = extractvalue %"npk.png_chunks.Chunk" %t287, 1
  %t289 = xor i64 %t288, -1
  store i64 %t289, ptr %t286
  %t291 = load ptr, ptr %t0
  %t292 = load %"npk.prelude.List<Fork>", ptr %t291
  %t293 = extractvalue %"npk.prelude.List<Fork>" %t292, 1
  store i64 %t293, ptr %t290
  %t294 = load ptr, ptr %t0
  %t295 = load %"npk.png_chunks.Fork", ptr %t271
  %t296 = call { i32 } @"npk.prelude.list_push<Fork>"(ptr %t294, %"npk.png_chunks.Fork" %t295)
  %t297 = load i64, ptr %t224
  %t298 = icmp slt i64 %t297, 0
  %t299 = zext i1 %t298 to i8
  %t300 = icmp ne i8 %t299, 0
  br i1 %t300, label %if.then96, label %if.else98
if.then96:
  %t301 = load ptr, ptr %t1
  %t302 = load i64, ptr %t290
  store i64 %t302, ptr %t301
  br label %if.done97
if.else98:
  %t303 = load ptr, ptr %t0
  %t304 = load i64, ptr %t224
  %t305 = getelementptr %"npk.prelude.List<Fork>", ptr %t303, i32 0, i32 1
  %t306 = load i64, ptr %t305
  %t307 = icmp ult i64 %t304, %t306
  br i1 %t307, label %idx.ok100, label %idx.oob99
idx.oob99:
  call void @npk_chain_reset(i32 138)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok100:
  %t308 = getelementptr %"npk.prelude.List<Fork>", ptr %t303, i32 0, i32 0
  %t309 = load ptr, ptr %t308
  %t310 = getelementptr %"npk.png_chunks.Fork", ptr %t309, i64 %t304
  %t311 = getelementptr %"npk.png_chunks.Fork", ptr %t310, i32 0, i32 1
  %t312 = load i32, ptr %t225
  %t313 = sext i32 %t312 to i64
  %t314 = icmp ult i64 %t313, 2
  br i1 %t314, label %idx.ok102, label %idx.oob101
idx.oob101:
  call void @npk_chain_reset(i32 138)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok102:
  %t315 = getelementptr [2 x i64], ptr %t311, i64 0, i64 %t313
  %t316 = load i64, ptr %t290
  store i64 %t316, ptr %t315
  br label %if.done97
if.done97:
  ret { i32 } { i32 0 }
}

define { i32 } @"npk.png_chunks.check_kind"({ ptr, i64 } %a0, %"npk.png_chunks.Chunk" %a1) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca { ptr, i64 }
  %t1 = alloca %"npk.png_chunks.Chunk"
  %t21 = alloca i64
  %t22 = alloca i8
  %t24 = alloca i64
  %t27 = alloca i8
  %t36 = alloca i8
  %t62 = alloca i8
  store { ptr, i64 } %a0, ptr %t0
  store %"npk.png_chunks.Chunk" %a1, ptr %t1
  %t2 = load %"npk.png_chunks.Chunk", ptr %t1
  %t3 = extractvalue %"npk.png_chunks.Chunk" %t2, 1
  %t4 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t3, i64 4)
  %t5 = extractvalue { i64, i1 } %t4, 0
  %t6 = extractvalue { i64, i1 } %t4, 1
  br i1 %t6, label %ovf.trap0, label %ovf.ok1
ovf.trap0:
  call void @npk_chain_reset(i32 139)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok1:
  %t7 = load %"npk.png_chunks.Chunk", ptr %t1
  %t8 = extractvalue %"npk.png_chunks.Chunk" %t7, 1
  %t9 = insertvalue { i64, i64, i8 } zeroinitializer, i64 %t5, 0
  %t10 = insertvalue { i64, i64, i8 } %t9, i64 %t8, 1
  %t11 = insertvalue { i64, i64, i8 } %t10, i8 0, 2
  %t12 = extractvalue { i64, i64, i8 } %t11, 0
  %t13 = extractvalue { i64, i64, i8 } %t11, 1
  %t14 = extractvalue { i64, i64, i8 } %t11, 2
  %t15 = icmp ne i8 %t14, 0
  %t16 = icmp sgt i64 %t12, %t13
  %t17 = icmp sge i64 %t12, %t13
  %t18 = select i1 %t15, i1 %t16, i1 %t17
  %t19 = sub i64 %t13, 1
  %t20 = select i1 %t15, i64 %t13, i64 %t19
  store i64 %t20, ptr %t21
  %t23 = zext i1 %t18 to i8
  store i8 %t23, ptr %t22
  store i64 %t12, ptr %t24
  br label %fr.head2
fr.head2:
  %t25 = load i8, ptr %t22
  %t26 = icmp ne i8 %t25, 0
  br i1 %t26, label %fr.done5, label %fr.body3
fr.body3:
  %t28 = load { ptr, i64 }, ptr %t0
  %t29 = load i64, ptr %t24
  %t30 = extractvalue { ptr, i64 } %t28, 1
  %t31 = icmp ult i64 %t29, %t30
  br i1 %t31, label %idx.ok7, label %idx.oob6
idx.oob6:
  call void @npk_chain_reset(i32 140)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok7:
  %t32 = extractvalue { ptr, i64 } %t28, 0
  %t33 = getelementptr i8, ptr %t32, i64 %t29
  %t34 = load i8, ptr %t33
  %t35 = and i8 %t34, 223
  store i8 %t35, ptr %t27
  %t37 = load i8, ptr %t27
  %t38 = icmp ult i8 %t37, 65
  %t39 = zext i1 %t38 to i8
  %t40 = icmp ne i8 %t39, 0
  store i8 1, ptr %t36
  br i1 %t40, label %sc.done11, label %sc.rhs10
sc.rhs10:
  %t41 = load i8, ptr %t27
  %t42 = icmp ugt i8 %t41, 90
  %t43 = zext i1 %t42 to i8
  %t44 = icmp ne i8 %t43, 0
  %t45 = zext i1 %t44 to i8
  store i8 %t45, ptr %t36
  br label %sc.done11
sc.done11:
  %t46 = load i8, ptr %t36
  %t47 = icmp ne i8 %t46, 0
  br i1 %t47, label %if.then8, label %if.done9
if.then8:
  call void @npk_chain_reset(i32 141)
  %t48 = insertvalue { i32 } zeroinitializer, i32 185484737, 0
  ret { i32 } %t48
if.done9:
  br label %fr.incr4
fr.incr4:
  %t49 = load i64, ptr %t24
  %t50 = load i64, ptr %t21
  %t51 = icmp eq i64 %t49, %t50
  %t52 = zext i1 %t51 to i8
  store i8 %t52, ptr %t22
  %t53 = select i1 %t51, i64 0, i64 1
  %t54 = add i64 %t49, %t53
  store i64 %t54, ptr %t24
  br label %fr.head2
fr.done5:
  %t55 = load %"npk.png_chunks.Chunk", ptr %t1
  %t56 = extractvalue %"npk.png_chunks.Chunk" %t55, 0
  %t57 = and i32 %t56, 8192
  %t58 = icmp ne i32 %t57, 0
  %t59 = zext i1 %t58 to i8
  %t60 = icmp ne i8 %t59, 0
  br i1 %t60, label %if.then12, label %if.done13
if.then12:
  call void @npk_chain_reset(i32 142)
  %t61 = insertvalue { i32 } zeroinitializer, i32 185484737, 0
  ret { i32 } %t61
if.done13:
  %t63 = load %"npk.png_chunks.Chunk", ptr %t1
  %t64 = extractvalue %"npk.png_chunks.Chunk" %t63, 0
  %t65 = and i32 %t64, 536870912
  %t66 = icmp eq i32 %t65, 0
  %t67 = zext i1 %t66 to i8
  %t68 = icmp ne i8 %t67, 0
  store i8 0, ptr %t62
  br i1 %t68, label %sc.rhs16, label %sc.done17
sc.rhs16:
  %t69 = load %"npk.png_chunks.Chunk", ptr %t1
  %t70 = extractvalue %"npk.png_chunks.Chunk" %t69, 0
  %t71 = load i32, ptr @"npk.png_chunks.PLTE"
  %t72 = icmp ne i32 %t70, %t71
  %t73 = zext i1 %t72 to i8
  %t74 = icmp ne i8 %t73, 0
  %t75 = zext i1 %t74 to i8
  store i8 %t75, ptr %t62
  br label %sc.done17
sc.done17:
  %t76 = load i8, ptr %t62
  %t77 = icmp ne i8 %t76, 0
  br i1 %t77, label %if.then14, label %if.done15
if.then14:
  call void @npk_chain_reset(i32 143)
  %t78 = insertvalue { i32 } zeroinitializer, i32 567623289, 0
  ret { i32 } %t78
if.done15:
  ret { i32 } { i32 0 }
}

define { %"npk.png_chunks.PngHead", i32 } @"npk.png_chunks.chunks_open"({ ptr, i64 } %a0, %"npk.png_common.Limits" %a1) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca { ptr, i64 }
  %t1 = alloca %"npk.png_common.Limits"
  %t21 = alloca i64
  %t22 = alloca i8
  %t24 = alloca i64
  %t49 = alloca %"npk.png_chunks.Chunk"
  %t57 = alloca %"npk.png_chunks.Ihdr"
  %t67 = alloca i8
  %t99 = alloca %"npk.png_chunks.PngHead"
  %t123 = alloca [16 x i8]
  %t124 = alloca i64
  %t125 = alloca %"npk.prelude.List<Fork>"
  %t127 = alloca { %"npk.prelude.List<Fork>", i32 }
  %t128 = alloca i8
  store i8 0, ptr %t128
  %t130 = alloca %"npk.prelude.List<Fork>"
  %t131 = alloca i8
  store i8 0, ptr %t131
  %t132 = alloca i8
  %t133 = alloca i64
  %t134 = alloca i64
  %t135 = alloca i8
  %t153 = alloca %"npk.png_chunks.Chunk"
  %t170 = alloca i8
  %t189 = alloca i8
  %t281 = alloca i32
  %t304 = alloca i8
  %t338 = alloca i8
  store { ptr, i64 } %a0, ptr %t0
  store %"npk.png_common.Limits" %a1, ptr %t1
  %t2 = load { ptr, i64 }, ptr %t0
  %t3 = extractvalue { ptr, i64 } %t2, 1
  %t4 = icmp slt i64 %t3, 8
  %t5 = zext i1 %t4 to i8
  %t6 = icmp ne i8 %t5, 0
  br i1 %t6, label %if.then0, label %if.done1
if.then0:
  call void @npk_chain_reset(i32 144)
  %t7 = insertvalue { %"npk.png_chunks.PngHead", i32 } zeroinitializer, %"npk.png_chunks.PngHead" zeroinitializer, 0
  %t8 = insertvalue { %"npk.png_chunks.PngHead", i32 } %t7, i32 663207493, 1
  ret { %"npk.png_chunks.PngHead", i32 } %t8
if.done1:
  %t9 = insertvalue { i64, i64, i8 } zeroinitializer, i64 0, 0
  %t10 = insertvalue { i64, i64, i8 } %t9, i64 8, 1
  %t11 = insertvalue { i64, i64, i8 } %t10, i8 0, 2
  %t12 = extractvalue { i64, i64, i8 } %t11, 0
  %t13 = extractvalue { i64, i64, i8 } %t11, 1
  %t14 = extractvalue { i64, i64, i8 } %t11, 2
  %t15 = icmp ne i8 %t14, 0
  %t16 = icmp sgt i64 %t12, %t13
  %t17 = icmp sge i64 %t12, %t13
  %t18 = select i1 %t15, i1 %t16, i1 %t17
  %t19 = sub i64 %t13, 1
  %t20 = select i1 %t15, i64 %t13, i64 %t19
  store i64 %t20, ptr %t21
  %t23 = zext i1 %t18 to i8
  store i8 %t23, ptr %t22
  store i64 %t12, ptr %t24
  br label %fr.head2
fr.head2:
  %t25 = load i8, ptr %t22
  %t26 = icmp ne i8 %t25, 0
  br i1 %t26, label %fr.done5, label %fr.body3
fr.body3:
  %t27 = load { ptr, i64 }, ptr %t0
  %t28 = load i64, ptr %t24
  %t29 = extractvalue { ptr, i64 } %t27, 1
  %t30 = icmp ult i64 %t28, %t29
  br i1 %t30, label %idx.ok9, label %idx.oob8
idx.oob8:
  call void @npk_chain_reset(i32 145)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok9:
  %t31 = extractvalue { ptr, i64 } %t27, 0
  %t32 = getelementptr i8, ptr %t31, i64 %t28
  %t33 = load i8, ptr %t32
  %t34 = load i64, ptr %t24
  %t35 = icmp ult i64 %t34, 8
  br i1 %t35, label %idx.ok11, label %idx.oob10
idx.oob10:
  call void @npk_chain_reset(i32 145)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok11:
  %t36 = getelementptr [8 x i8], ptr @"npk.png_chunks.signature", i64 0, i64 %t34
  %t37 = load i8, ptr %t36
  %t38 = icmp ne i8 %t33, %t37
  %t39 = zext i1 %t38 to i8
  %t40 = icmp ne i8 %t39, 0
  br i1 %t40, label %if.then6, label %if.done7
if.then6:
  call void @npk_chain_reset(i32 145)
  %t41 = insertvalue { %"npk.png_chunks.PngHead", i32 } zeroinitializer, %"npk.png_chunks.PngHead" zeroinitializer, 0
  %t42 = insertvalue { %"npk.png_chunks.PngHead", i32 } %t41, i32 663207493, 1
  ret { %"npk.png_chunks.PngHead", i32 } %t42
if.done7:
  br label %fr.incr4
fr.incr4:
  %t43 = load i64, ptr %t24
  %t44 = load i64, ptr %t21
  %t45 = icmp eq i64 %t43, %t44
  %t46 = zext i1 %t45 to i8
  store i8 %t46, ptr %t22
  %t47 = select i1 %t45, i64 0, i64 1
  %t48 = add i64 %t43, %t47
  store i64 %t48, ptr %t24
  br label %fr.head2
fr.done5:
  %t50 = load { ptr, i64 }, ptr %t0
  %t51 = call { %"npk.png_chunks.Chunk", i32 } @"npk.png_chunks.header"({ ptr, i64 } %t50, i64 8)
  %t52 = extractvalue { %"npk.png_chunks.Chunk", i32 } %t51, 0
  %t53 = extractvalue { %"npk.png_chunks.Chunk", i32 } %t51, 1
  %t54 = icmp ne i32 %t53, 0
  br i1 %t54, label %relay.err12, label %relay.ok13
relay.err12:
  call void @npk_chain_push(i32 146)
  %t55 = insertvalue { %"npk.png_chunks.PngHead", i32 } zeroinitializer, %"npk.png_chunks.PngHead" zeroinitializer, 0
  %t56 = insertvalue { %"npk.png_chunks.PngHead", i32 } %t55, i32 %t53, 1
  ret { %"npk.png_chunks.PngHead", i32 } %t56
relay.ok13:
  store %"npk.png_chunks.Chunk" %t52, ptr %t49
  %t58 = load { ptr, i64 }, ptr %t0
  %t59 = load %"npk.png_chunks.Chunk", ptr %t49
  %t60 = load %"npk.png_common.Limits", ptr %t1
  %t61 = call { %"npk.png_chunks.Ihdr", i32 } @"npk.png_chunks.parse_ihdr"({ ptr, i64 } %t58, %"npk.png_chunks.Chunk" %t59, %"npk.png_common.Limits" %t60)
  %t62 = extractvalue { %"npk.png_chunks.Ihdr", i32 } %t61, 0
  %t63 = extractvalue { %"npk.png_chunks.Ihdr", i32 } %t61, 1
  %t64 = icmp ne i32 %t63, 0
  br i1 %t64, label %relay.err14, label %relay.ok15
relay.err14:
  call void @npk_chain_push(i32 147)
  %t65 = insertvalue { %"npk.png_chunks.PngHead", i32 } zeroinitializer, %"npk.png_chunks.PngHead" zeroinitializer, 0
  %t66 = insertvalue { %"npk.png_chunks.PngHead", i32 } %t65, i32 %t63, 1
  ret { %"npk.png_chunks.PngHead", i32 } %t66
relay.ok15:
  store %"npk.png_chunks.Ihdr" %t62, ptr %t57
  %t68 = load %"npk.png_chunks.Ihdr", ptr %t57
  %t69 = extractvalue %"npk.png_chunks.Ihdr" %t68, 0
  %t70 = sext i32 %t69 to i64
  %t71 = load %"npk.png_chunks.Ihdr", ptr %t57
  %t72 = extractvalue %"npk.png_chunks.Ihdr" %t71, 1
  %t73 = sext i32 %t72 to i64
  %t74 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %t70, i64 %t73)
  %t75 = extractvalue { i64, i1 } %t74, 0
  %t76 = extractvalue { i64, i1 } %t74, 1
  br i1 %t76, label %ovf.trap20, label %ovf.ok21
ovf.trap20:
  call void @npk_chain_reset(i32 148)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok21:
  %t77 = icmp eq i64 4, 0
  br i1 %t77, label %div.zero24, label %div.chk23
div.zero24:
  call void @npk_chain_reset(i32 148)
  call void @npk_trap(i32 -4097)
  unreachable
div.chk23:
  %t78 = sub i64 0, 9223372036854775807
  %t79 = icmp eq i64 9223372036854775807, %t78
  %t80 = icmp ne i64 9223372036854775807, 0
  %t81 = and i1 %t79, %t80
  %t82 = icmp eq i64 4, -1
  %t83 = and i1 %t81, %t82
  br i1 %t83, label %div.min25, label %div.ok22
div.min25:
  call void @npk_chain_reset(i32 148)
  call void @npk_trap(i32 -4098)
  unreachable
div.ok22:
  %t84 = sdiv i64 9223372036854775807, 4
  %t85 = icmp sgt i64 %t75, %t84
  %t86 = zext i1 %t85 to i8
  %t87 = icmp ne i8 %t86, 0
  store i8 1, ptr %t67
  br i1 %t87, label %sc.done19, label %sc.rhs18
sc.rhs18:
  %t88 = load %"npk.png_chunks.Ihdr", ptr %t57
  %t89 = call { i64, i32 } @"npk.png_chunks.measure"(%"npk.png_chunks.Ihdr" %t88)
  %t90 = extractvalue { i64, i32 } %t89, 0
  %t91 = icmp slt i64 %t90, 0
  %t92 = zext i1 %t91 to i8
  %t93 = icmp ne i8 %t92, 0
  %t94 = zext i1 %t93 to i8
  store i8 %t94, ptr %t67
  br label %sc.done19
sc.done19:
  %t95 = load i8, ptr %t67
  %t96 = icmp ne i8 %t95, 0
  br i1 %t96, label %if.then16, label %if.done17
if.then16:
  call void @npk_chain_reset(i32 149)
  %t97 = insertvalue { %"npk.png_chunks.PngHead", i32 } zeroinitializer, %"npk.png_chunks.PngHead" zeroinitializer, 0
  %t98 = insertvalue { %"npk.png_chunks.PngHead", i32 } %t97, i32 127198843, 1
  ret { %"npk.png_chunks.PngHead", i32 } %t98
if.done17:
  %t100 = load %"npk.png_chunks.Ihdr", ptr %t57
  %t101 = insertvalue %"npk.png_chunks.PngHead" zeroinitializer, %"npk.png_chunks.Ihdr" %t100, 0
  %t102 = insertvalue %"npk.png_chunks.Plte" zeroinitializer, i32 0, 0
  %t103 = insertvalue %"npk.png_chunks.Plte" %t102, [768 x i8] zeroinitializer, 1
  %t104 = insertvalue %"npk.png_chunks.PngHead" %t101, %"npk.png_chunks.Plte" %t103, 1
  %t105 = insertvalue %"npk.png_chunks.Trns" zeroinitializer, i8 0, 0
  %t106 = insertvalue %"npk.png_chunks.Trns" %t105, i16 0, 1
  %t107 = insertvalue %"npk.png_chunks.Trns" %t106, i16 0, 2
  %t108 = insertvalue %"npk.png_chunks.Trns" %t107, i16 0, 3
  %t109 = insertvalue %"npk.png_chunks.Trns" %t108, i16 0, 4
  %t110 = insertvalue %"npk.png_chunks.Trns" %t109, i32 0, 5
  %t111 = insertvalue %"npk.png_chunks.Trns" %t110, [256 x i8] zeroinitializer, 6
  %t112 = insertvalue %"npk.png_chunks.PngHead" %t104, %"npk.png_chunks.Trns" %t111, 2
  %t113 = load { ptr, i64 }, ptr %t0
  %t114 = insertvalue %"npk.png_chunks.IdatSrc" zeroinitializer, { ptr, i64 } %t113, 0
  %t115 = insertvalue %"npk.png_chunks.IdatSrc" %t114, i64 0, 1
  %t116 = insertvalue %"npk.png_chunks.IdatSrc" %t115, i64 0, 2
  %t117 = insertvalue %"npk.png_chunks.IdatSrc" %t116, i32 0, 3
  %t118 = insertvalue %"npk.png_chunks.IdatSrc" %t117, i8 0, 4
  %t119 = insertvalue %"npk.png_chunks.PngHead" %t112, %"npk.png_chunks.IdatSrc" %t118, 3
  %t120 = load { ptr, i64 }, ptr %t0
  %t121 = insertvalue %"npk.png_chunks.PngHead" %t119, { ptr, i64 } %t120, 4
  %t122 = insertvalue %"npk.png_chunks.PngHead" %t121, i64 0, 5
  store %"npk.png_chunks.PngHead" %t122, ptr %t99
  store [16 x i8] zeroinitializer, ptr %t123
  store i64 -1, ptr %t124
  %t126 = call { %"npk.prelude.List<Fork>", i32 } @"npk.prelude.list_init<Fork>"(i64 0)
  store { %"npk.prelude.List<Fork>", i32 } %t126, ptr %t127
  store i8 1, ptr %t128
  %t129 = extractvalue { %"npk.prelude.List<Fork>", i32 } %t126, 0
  store %"npk.prelude.List<Fork>" %t129, ptr %t130
  store i8 1, ptr %t131
  store %"npk.prelude.List<Fork>" %t129, ptr %t125
  store i8 1, ptr %t132
  store i64 33, ptr %t133
  store i8 0, ptr %t135
  br label %wh.head26
wh.head26:
  %t136 = load i64, ptr %t133
  %t137 = load { ptr, i64 }, ptr %t0
  %t138 = extractvalue { ptr, i64 } %t137, 1
  %t139 = icmp slt i64 %t136, %t138
  %t140 = zext i1 %t139 to i8
  %t141 = icmp ne i8 %t140, 0
  br i1 %t141, label %wh.body27, label %wh.done28
wh.body27:
  %t142 = load { ptr, i64 }, ptr %t0
  %t143 = extractvalue { ptr, i64 } %t142, 1
  %t144 = load i64, ptr %t133
  %t145 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t143, i64 %t144)
  %t146 = extractvalue { i64, i1 } %t145, 0
  %t147 = extractvalue { i64, i1 } %t145, 1
  br i1 %t147, label %ovf.trap29, label %ovf.ok30
ovf.trap29:
  call void @npk_chain_reset(i32 150)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok30:
  %t148 = icmp sge i64 %t146, 0
  br i1 %t148, label %dec.nonneg.ok31, label %dec.nonneg.bad32
dec.nonneg.bad32:
  call void @npk_chain_reset(i32 150)
  call void @npk_trap(i32 -4119)
  unreachable
dec.nonneg.ok31:
  %t149 = load i8, ptr %t135
  %t150 = icmp ne i8 %t149, 0
  br i1 %t150, label %dec.cmp33, label %dec.keep34
dec.cmp33:
  %t151 = load i64, ptr %t134
  %t152 = icmp slt i64 %t146, %t151
  br i1 %t152, label %dec.keep34, label %dec.bad35
dec.bad35:
  call void @npk_chain_reset(i32 150)
  call void @npk_trap(i32 -4119)
  unreachable
dec.keep34:
  store i64 %t146, ptr %t134
  store i8 1, ptr %t135
  %t154 = load { ptr, i64 }, ptr %t0
  %t155 = load i64, ptr %t133
  %t156 = call { %"npk.png_chunks.Chunk", i32 } @"npk.png_chunks.header"({ ptr, i64 } %t154, i64 %t155)
  %t157 = extractvalue { %"npk.png_chunks.Chunk", i32 } %t156, 0
  %t158 = extractvalue { %"npk.png_chunks.Chunk", i32 } %t156, 1
  %t159 = icmp ne i32 %t158, 0
  br i1 %t159, label %relay.err36, label %relay.ok37
relay.err36:
  call void @npk_chain_push(i32 151)
  %t160 = insertvalue { %"npk.png_chunks.PngHead", i32 } zeroinitializer, %"npk.png_chunks.PngHead" zeroinitializer, 0
  %t161 = insertvalue { %"npk.png_chunks.PngHead", i32 } %t160, i32 %t158, 1
  %t162 = load i8, ptr %t132
  %t163 = icmp ne i8 %t162, 0
  br i1 %t163, label %drop.go38, label %drop.done39
drop.go38:
  call void @"npk.drop.2068"(ptr %t125)
  br label %drop.done39
drop.done39:
  ret { %"npk.png_chunks.PngHead", i32 } %t161
relay.ok37:
  store %"npk.png_chunks.Chunk" %t157, ptr %t153
  %t164 = load %"npk.png_chunks.Chunk", ptr %t153
  %t165 = extractvalue %"npk.png_chunks.Chunk" %t164, 0
  %t166 = load i32, ptr @"npk.png_chunks.IDAT"
  %t167 = icmp eq i32 %t165, %t166
  %t168 = zext i1 %t167 to i8
  %t169 = icmp ne i8 %t168, 0
  br i1 %t169, label %if.then40, label %if.done41
if.then40:
  %t171 = load %"npk.png_chunks.Ihdr", ptr %t57
  %t172 = extractvalue %"npk.png_chunks.Ihdr" %t171, 3
  %t173 = icmp eq i32 %t172, 3
  %t174 = zext i1 %t173 to i8
  %t175 = icmp ne i8 %t174, 0
  store i8 0, ptr %t170
  br i1 %t175, label %sc.rhs44, label %sc.done45
sc.rhs44:
  %t176 = load %"npk.png_chunks.PngHead", ptr %t99
  %t177 = extractvalue %"npk.png_chunks.PngHead" %t176, 1
  %t178 = extractvalue %"npk.png_chunks.Plte" %t177, 0
  %t179 = icmp eq i32 %t178, 0
  %t180 = zext i1 %t179 to i8
  %t181 = icmp ne i8 %t180, 0
  %t182 = zext i1 %t181 to i8
  store i8 %t182, ptr %t170
  br label %sc.done45
sc.done45:
  %t183 = load i8, ptr %t170
  %t184 = icmp ne i8 %t183, 0
  br i1 %t184, label %if.then42, label %if.done43
if.then42:
  call void @npk_chain_reset(i32 152)
  %t185 = insertvalue { %"npk.png_chunks.PngHead", i32 } zeroinitializer, %"npk.png_chunks.PngHead" zeroinitializer, 0
  %t186 = insertvalue { %"npk.png_chunks.PngHead", i32 } %t185, i32 439265189, 1
  %t187 = load i8, ptr %t132
  %t188 = icmp ne i8 %t187, 0
  br i1 %t188, label %drop.go46, label %drop.done47
drop.go46:
  call void @"npk.drop.2068"(ptr %t125)
  br label %drop.done47
drop.done47:
  ret { %"npk.png_chunks.PngHead", i32 } %t186
if.done43:
  %t190 = load i32, ptr @"npk.png_chunks.mDCV"
  %t191 = call { i32, i32 } @"npk.png_chunks.slot"(i32 %t190)
  %t192 = extractvalue { i32, i32 } %t191, 0
  %t193 = sext i32 %t192 to i64
  %t194 = icmp ult i64 %t193, 16
  br i1 %t194, label %idx.ok53, label %idx.oob52
idx.oob52:
  call void @npk_chain_reset(i32 153)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok53:
  %t195 = getelementptr [16 x i8], ptr %t123, i64 0, i64 %t193
  %t196 = load i8, ptr %t195
  %t197 = icmp ne i8 %t196, 0
  store i8 0, ptr %t189
  br i1 %t197, label %sc.rhs50, label %sc.done51
sc.rhs50:
  %t198 = load i32, ptr @"npk.png_chunks.cICP"
  %t199 = call { i32, i32 } @"npk.png_chunks.slot"(i32 %t198)
  %t200 = extractvalue { i32, i32 } %t199, 0
  %t201 = sext i32 %t200 to i64
  %t202 = icmp ult i64 %t201, 16
  br i1 %t202, label %idx.ok55, label %idx.oob54
idx.oob54:
  call void @npk_chain_reset(i32 153)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok55:
  %t203 = getelementptr [16 x i8], ptr %t123, i64 0, i64 %t201
  %t204 = load i8, ptr %t203
  %t205 = icmp ne i8 %t204, 0
  %t206 = xor i1 %t205, true
  %t207 = zext i1 %t206 to i8
  %t208 = icmp ne i8 %t207, 0
  %t209 = zext i1 %t208 to i8
  store i8 %t209, ptr %t189
  br label %sc.done51
sc.done51:
  %t210 = load i8, ptr %t189
  %t211 = icmp ne i8 %t210, 0
  br i1 %t211, label %if.then48, label %if.done49
if.then48:
  call void @npk_chain_reset(i32 153)
  %t212 = insertvalue { %"npk.png_chunks.PngHead", i32 } zeroinitializer, %"npk.png_chunks.PngHead" zeroinitializer, 0
  %t213 = insertvalue { %"npk.png_chunks.PngHead", i32 } %t212, i32 185484737, 1
  %t214 = load i8, ptr %t132
  %t215 = icmp ne i8 %t214, 0
  br i1 %t215, label %drop.go56, label %drop.done57
drop.go56:
  call void @"npk.drop.2068"(ptr %t125)
  br label %drop.done57
drop.done57:
  ret { %"npk.png_chunks.PngHead", i32 } %t213
if.done49:
  %t216 = getelementptr %"npk.png_chunks.PngHead", ptr %t99, i32 0, i32 3
  %t217 = getelementptr %"npk.png_chunks.IdatSrc", ptr %t216, i32 0, i32 1
  %t218 = load %"npk.png_chunks.Chunk", ptr %t153
  %t219 = extractvalue %"npk.png_chunks.Chunk" %t218, 1
  store i64 %t219, ptr %t217
  %t220 = getelementptr %"npk.png_chunks.PngHead", ptr %t99, i32 0, i32 3
  %t221 = getelementptr %"npk.png_chunks.IdatSrc", ptr %t220, i32 0, i32 2
  %t222 = load %"npk.png_chunks.Chunk", ptr %t153
  %t223 = extractvalue %"npk.png_chunks.Chunk" %t222, 2
  store i64 %t223, ptr %t221
  %t224 = getelementptr %"npk.png_chunks.PngHead", ptr %t99, i32 0, i32 3
  %t225 = getelementptr %"npk.png_chunks.IdatSrc", ptr %t224, i32 0, i32 3
  %t226 = load { ptr, i64 }, ptr %t0
  %t227 = extractvalue { ptr, i64 } %t226, 0
  %t228 = extractvalue { ptr, i64 } %t226, 1
  %t229 = load i64, ptr %t133
  %t230 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t229, i64 4)
  %t231 = extractvalue { i64, i1 } %t230, 0
  %t232 = extractvalue { i64, i1 } %t230, 1
  br i1 %t232, label %ovf.trap58, label %ovf.ok59
ovf.trap58:
  call void @npk_chain_reset(i32 154)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok59:
  %t233 = load %"npk.png_chunks.Chunk", ptr %t153
  %t234 = extractvalue %"npk.png_chunks.Chunk" %t233, 1
  %t235 = icmp ule i64 %t231, %t234
  %t236 = icmp ule i64 %t234, %t228
  %t237 = and i1 %t235, %t236
  br i1 %t237, label %rng.ok61, label %rng.oob60
rng.oob60:
  call void @npk_chain_reset(i32 154)
  call void @npk_trap(i32 -4099)
  unreachable
rng.ok61:
  %t238 = getelementptr i8, ptr %t227, i64 %t231
  %t239 = sub i64 %t234, %t231
  %t240 = insertvalue { ptr, i64 } zeroinitializer, ptr %t238, 0
  %t241 = insertvalue { ptr, i64 } %t240, i64 %t239, 1
  %t242 = call { i32, i32 } @"npk.png_chunks.crc32"(i32 4294967295, { ptr, i64 } %t241)
  %t243 = extractvalue { i32, i32 } %t242, 0
  store i32 %t243, ptr %t225
  %t244 = getelementptr %"npk.png_chunks.PngHead", ptr %t99, i32 0, i32 5
  %t245 = load %"npk.png_chunks.Chunk", ptr %t153
  %t246 = extractvalue %"npk.png_chunks.Chunk" %t245, 1
  store i64 %t246, ptr %t244
  %t247 = load %"npk.png_chunks.PngHead", ptr %t99
  %t248 = insertvalue { %"npk.png_chunks.PngHead", i32 } zeroinitializer, %"npk.png_chunks.PngHead" %t247, 0
  %t249 = insertvalue { %"npk.png_chunks.PngHead", i32 } %t248, i32 0, 1
  %t250 = load i8, ptr %t132
  %t251 = icmp ne i8 %t250, 0
  br i1 %t251, label %drop.go62, label %drop.done63
drop.go62:
  call void @"npk.drop.2068"(ptr %t125)
  br label %drop.done63
drop.done63:
  ret { %"npk.png_chunks.PngHead", i32 } %t249
if.done41:
  %t252 = load %"npk.png_chunks.Chunk", ptr %t153
  %t253 = extractvalue %"npk.png_chunks.Chunk" %t252, 0
  %t254 = load i32, ptr @"npk.png_chunks.IHDR"
  %t255 = icmp eq i32 %t253, %t254
  %t256 = zext i1 %t255 to i8
  %t257 = icmp ne i8 %t256, 0
  br i1 %t257, label %if.then64, label %if.done65
if.then64:
  call void @npk_chain_reset(i32 155)
  %t258 = insertvalue { %"npk.png_chunks.PngHead", i32 } zeroinitializer, %"npk.png_chunks.PngHead" zeroinitializer, 0
  %t259 = insertvalue { %"npk.png_chunks.PngHead", i32 } %t258, i32 453023225, 1
  %t260 = load i8, ptr %t132
  %t261 = icmp ne i8 %t260, 0
  br i1 %t261, label %drop.go66, label %drop.done67
drop.go66:
  call void @"npk.drop.2068"(ptr %t125)
  br label %drop.done67
drop.done67:
  ret { %"npk.png_chunks.PngHead", i32 } %t259
if.done65:
  %t262 = load %"npk.png_chunks.Chunk", ptr %t153
  %t263 = extractvalue %"npk.png_chunks.Chunk" %t262, 0
  %t264 = load i32, ptr @"npk.png_chunks.IEND"
  %t265 = icmp eq i32 %t263, %t264
  %t266 = zext i1 %t265 to i8
  %t267 = icmp ne i8 %t266, 0
  br i1 %t267, label %if.then68, label %if.done69
if.then68:
  call void @npk_chain_reset(i32 156)
  %t268 = insertvalue { %"npk.png_chunks.PngHead", i32 } zeroinitializer, %"npk.png_chunks.PngHead" zeroinitializer, 0
  %t269 = insertvalue { %"npk.png_chunks.PngHead", i32 } %t268, i32 185484737, 1
  %t270 = load i8, ptr %t132
  %t271 = icmp ne i8 %t270, 0
  br i1 %t271, label %drop.go70, label %drop.done71
drop.go70:
  call void @"npk.drop.2068"(ptr %t125)
  br label %drop.done71
drop.done71:
  ret { %"npk.png_chunks.PngHead", i32 } %t269
if.done69:
  %t272 = load { ptr, i64 }, ptr %t0
  %t273 = load %"npk.png_chunks.Chunk", ptr %t153
  %t274 = call { i32 } @"npk.png_chunks.check_kind"({ ptr, i64 } %t272, %"npk.png_chunks.Chunk" %t273)
  %t275 = extractvalue { i32 } %t274, 0
  %t276 = icmp ne i32 %t275, 0
  br i1 %t276, label %relay.err72, label %relay.ok73
relay.err72:
  call void @npk_chain_push(i32 157)
  %t277 = insertvalue { %"npk.png_chunks.PngHead", i32 } zeroinitializer, %"npk.png_chunks.PngHead" zeroinitializer, 0
  %t278 = insertvalue { %"npk.png_chunks.PngHead", i32 } %t277, i32 %t275, 1
  %t279 = load i8, ptr %t132
  %t280 = icmp ne i8 %t279, 0
  br i1 %t280, label %drop.go74, label %drop.done75
drop.go74:
  call void @"npk.drop.2068"(ptr %t125)
  br label %drop.done75
drop.done75:
  ret { %"npk.png_chunks.PngHead", i32 } %t278
relay.ok73:
  %t282 = load %"npk.png_chunks.Chunk", ptr %t153
  %t283 = extractvalue %"npk.png_chunks.Chunk" %t282, 0
  %t284 = call { i32, i32 } @"npk.png_chunks.slot"(i32 %t283)
  %t285 = extractvalue { i32, i32 } %t284, 0
  store i32 %t285, ptr %t281
  %t286 = load i32, ptr %t281
  %t287 = icmp sge i32 %t286, 0
  %t288 = zext i1 %t287 to i8
  %t289 = icmp ne i8 %t288, 0
  br i1 %t289, label %if.then76, label %if.done77
if.then76:
  %t290 = load i32, ptr %t281
  %t291 = sext i32 %t290 to i64
  %t292 = icmp ult i64 %t291, 16
  br i1 %t292, label %idx.ok81, label %idx.oob80
idx.oob80:
  call void @npk_chain_reset(i32 158)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok81:
  %t293 = getelementptr [16 x i8], ptr %t123, i64 0, i64 %t291
  %t294 = load i8, ptr %t293
  %t295 = icmp ne i8 %t294, 0
  br i1 %t295, label %if.then78, label %if.done79
if.then78:
  call void @npk_chain_reset(i32 158)
  %t296 = insertvalue { %"npk.png_chunks.PngHead", i32 } zeroinitializer, %"npk.png_chunks.PngHead" zeroinitializer, 0
  %t297 = insertvalue { %"npk.png_chunks.PngHead", i32 } %t296, i32 453023225, 1
  %t298 = load i8, ptr %t132
  %t299 = icmp ne i8 %t298, 0
  br i1 %t299, label %drop.go82, label %drop.done83
drop.go82:
  call void @"npk.drop.2068"(ptr %t125)
  br label %drop.done83
drop.done83:
  ret { %"npk.png_chunks.PngHead", i32 } %t297
if.done79:
  %t300 = load i32, ptr %t281
  %t301 = sext i32 %t300 to i64
  %t302 = icmp ult i64 %t301, 16
  br i1 %t302, label %idx.ok85, label %idx.oob84
idx.oob84:
  call void @npk_chain_reset(i32 159)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok85:
  %t303 = getelementptr [16 x i8], ptr %t123, i64 0, i64 %t301
  store i8 1, ptr %t303
  %t305 = load i32, ptr %t281
  %t306 = icmp slt i32 %t305, 8
  %t307 = zext i1 %t306 to i8
  %t308 = icmp ne i8 %t307, 0
  store i8 0, ptr %t304
  br i1 %t308, label %sc.rhs88, label %sc.done89
sc.rhs88:
  %t309 = load %"npk.png_chunks.PngHead", ptr %t99
  %t310 = extractvalue %"npk.png_chunks.PngHead" %t309, 1
  %t311 = extractvalue %"npk.png_chunks.Plte" %t310, 0
  %t312 = icmp ne i32 %t311, 0
  %t313 = zext i1 %t312 to i8
  %t314 = icmp ne i8 %t313, 0
  %t315 = zext i1 %t314 to i8
  store i8 %t315, ptr %t304
  br label %sc.done89
sc.done89:
  %t316 = load i8, ptr %t304
  %t317 = icmp ne i8 %t316, 0
  br i1 %t317, label %if.then86, label %if.done87
if.then86:
  call void @npk_chain_reset(i32 160)
  %t318 = insertvalue { %"npk.png_chunks.PngHead", i32 } zeroinitializer, %"npk.png_chunks.PngHead" zeroinitializer, 0
  %t319 = insertvalue { %"npk.png_chunks.PngHead", i32 } %t318, i32 185484737, 1
  %t320 = load i8, ptr %t132
  %t321 = icmp ne i8 %t320, 0
  br i1 %t321, label %drop.go90, label %drop.done91
drop.go90:
  call void @"npk.drop.2068"(ptr %t125)
  br label %drop.done91
drop.done91:
  ret { %"npk.png_chunks.PngHead", i32 } %t319
if.done87:
  br label %if.done77
if.done77:
  %t322 = load { ptr, i64 }, ptr %t0
  %t323 = load %"npk.png_chunks.Chunk", ptr %t153
  %t324 = call { i64, i32 } @"npk.png_chunks.checked_end"({ ptr, i64 } %t322, %"npk.png_chunks.Chunk" %t323)
  %t325 = extractvalue { i64, i32 } %t324, 0
  %t326 = extractvalue { i64, i32 } %t324, 1
  %t327 = icmp ne i32 %t326, 0
  br i1 %t327, label %relay.err92, label %relay.ok93
relay.err92:
  call void @npk_chain_push(i32 161)
  %t328 = insertvalue { %"npk.png_chunks.PngHead", i32 } zeroinitializer, %"npk.png_chunks.PngHead" zeroinitializer, 0
  %t329 = insertvalue { %"npk.png_chunks.PngHead", i32 } %t328, i32 %t326, 1
  %t330 = load i8, ptr %t132
  %t331 = icmp ne i8 %t330, 0
  br i1 %t331, label %drop.go94, label %drop.done95
drop.go94:
  call void @"npk.drop.2068"(ptr %t125)
  br label %drop.done95
drop.done95:
  ret { %"npk.png_chunks.PngHead", i32 } %t329
relay.ok93:
  store i64 %t325, ptr %t133
  %t332 = load %"npk.png_chunks.Chunk", ptr %t153
  %t333 = extractvalue %"npk.png_chunks.Chunk" %t332, 0
  %t334 = load i32, ptr @"npk.png_chunks.PLTE"
  %t335 = icmp eq i32 %t333, %t334
  %t336 = zext i1 %t335 to i8
  %t337 = icmp ne i8 %t336, 0
  br i1 %t337, label %if.then96, label %if.else98
if.then96:
  %t339 = load %"npk.png_chunks.PngHead", ptr %t99
  %t340 = extractvalue %"npk.png_chunks.PngHead" %t339, 2
  %t341 = extractvalue %"npk.png_chunks.Trns" %t340, 0
  %t342 = icmp ne i8 %t341, 0
  store i8 1, ptr %t338
  br i1 %t342, label %sc.done102, label %sc.rhs101
sc.rhs101:
  %t343 = load i32, ptr @"npk.png_chunks.bKGD"
  %t344 = call { i32, i32 } @"npk.png_chunks.slot"(i32 %t343)
  %t345 = extractvalue { i32, i32 } %t344, 0
  %t346 = sext i32 %t345 to i64
  %t347 = icmp ult i64 %t346, 16
  br i1 %t347, label %idx.ok104, label %idx.oob103
idx.oob103:
  call void @npk_chain_reset(i32 162)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok104:
  %t348 = getelementptr [16 x i8], ptr %t123, i64 0, i64 %t346
  %t349 = load i8, ptr %t348
  %t350 = icmp ne i8 %t349, 0
  %t351 = zext i1 %t350 to i8
  store i8 %t351, ptr %t338
  br label %sc.done102
sc.done102:
  %t352 = load i8, ptr %t338
  %t353 = icmp ne i8 %t352, 0
  br i1 %t353, label %if.then99, label %if.done100
if.then99:
  call void @npk_chain_reset(i32 162)
  %t354 = insertvalue { %"npk.png_chunks.PngHead", i32 } zeroinitializer, %"npk.png_chunks.PngHead" zeroinitializer, 0
  %t355 = insertvalue { %"npk.png_chunks.PngHead", i32 } %t354, i32 185484737, 1
  %t356 = load i8, ptr %t132
  %t357 = icmp ne i8 %t356, 0
  br i1 %t357, label %drop.go105, label %drop.done106
drop.go105:
  call void @"npk.drop.2068"(ptr %t125)
  br label %drop.done106
drop.done106:
  ret { %"npk.png_chunks.PngHead", i32 } %t355
if.done100:
  %t358 = load %"npk.png_chunks.Chunk", ptr %t153
  %t359 = call { i32 } @"npk.png_chunks.parse_plte"(ptr %t99, %"npk.png_chunks.Chunk" %t358)
  %t360 = extractvalue { i32 } %t359, 0
  %t361 = icmp ne i32 %t360, 0
  br i1 %t361, label %relay.err107, label %relay.ok108
relay.err107:
  call void @npk_chain_push(i32 163)
  %t362 = insertvalue { %"npk.png_chunks.PngHead", i32 } zeroinitializer, %"npk.png_chunks.PngHead" zeroinitializer, 0
  %t363 = insertvalue { %"npk.png_chunks.PngHead", i32 } %t362, i32 %t360, 1
  %t364 = load i8, ptr %t132
  %t365 = icmp ne i8 %t364, 0
  br i1 %t365, label %drop.go109, label %drop.done110
drop.go109:
  call void @"npk.drop.2068"(ptr %t125)
  br label %drop.done110
drop.done110:
  ret { %"npk.png_chunks.PngHead", i32 } %t363
relay.ok108:
  br label %if.done97
if.else98:
  %t366 = load %"npk.png_chunks.Chunk", ptr %t153
  %t367 = extractvalue %"npk.png_chunks.Chunk" %t366, 0
  %t368 = load i32, ptr @"npk.png_chunks.tRNS"
  %t369 = icmp eq i32 %t367, %t368
  %t370 = zext i1 %t369 to i8
  %t371 = icmp ne i8 %t370, 0
  br i1 %t371, label %if.then111, label %if.else113
if.then111:
  %t372 = load %"npk.png_chunks.Chunk", ptr %t153
  %t373 = call { i32 } @"npk.png_chunks.parse_trns"(ptr %t99, %"npk.png_chunks.Chunk" %t372)
  %t374 = extractvalue { i32 } %t373, 0
  %t375 = icmp ne i32 %t374, 0
  br i1 %t375, label %relay.err114, label %relay.ok115
relay.err114:
  call void @npk_chain_push(i32 164)
  %t376 = insertvalue { %"npk.png_chunks.PngHead", i32 } zeroinitializer, %"npk.png_chunks.PngHead" zeroinitializer, 0
  %t377 = insertvalue { %"npk.png_chunks.PngHead", i32 } %t376, i32 %t374, 1
  %t378 = load i8, ptr %t132
  %t379 = icmp ne i8 %t378, 0
  br i1 %t379, label %drop.go116, label %drop.done117
drop.go116:
  call void @"npk.drop.2068"(ptr %t125)
  br label %drop.done117
drop.done117:
  ret { %"npk.png_chunks.PngHead", i32 } %t377
relay.ok115:
  br label %if.done112
if.else113:
  %t380 = load %"npk.png_chunks.Chunk", ptr %t153
  %t381 = call { i32 } @"npk.png_chunks.skipped_shape"(ptr %t99, %"npk.png_chunks.Chunk" %t380)
  %t382 = extractvalue { i32 } %t381, 0
  %t383 = icmp ne i32 %t382, 0
  br i1 %t383, label %relay.err118, label %relay.ok119
relay.err118:
  call void @npk_chain_push(i32 165)
  %t384 = insertvalue { %"npk.png_chunks.PngHead", i32 } zeroinitializer, %"npk.png_chunks.PngHead" zeroinitializer, 0
  %t385 = insertvalue { %"npk.png_chunks.PngHead", i32 } %t384, i32 %t382, 1
  %t386 = load i8, ptr %t132
  %t387 = icmp ne i8 %t386, 0
  br i1 %t387, label %drop.go120, label %drop.done121
drop.go120:
  call void @"npk.drop.2068"(ptr %t125)
  br label %drop.done121
drop.done121:
  ret { %"npk.png_chunks.PngHead", i32 } %t385
relay.ok119:
  %t388 = load %"npk.png_chunks.Chunk", ptr %t153
  %t389 = extractvalue %"npk.png_chunks.Chunk" %t388, 0
  %t390 = load i32, ptr @"npk.png_chunks.sPLT"
  %t391 = icmp eq i32 %t389, %t390
  %t392 = zext i1 %t391 to i8
  %t393 = icmp ne i8 %t392, 0
  br i1 %t393, label %if.then122, label %if.done123
if.then122:
  %t394 = load { ptr, i64 }, ptr %t0
  %t395 = load %"npk.png_chunks.Chunk", ptr %t153
  %t396 = call { i32 } @"npk.png_chunks.add_name"(ptr %t125, ptr %t124, { ptr, i64 } %t394, %"npk.png_chunks.Chunk" %t395)
  %t397 = extractvalue { i32 } %t396, 0
  %t398 = icmp ne i32 %t397, 0
  br i1 %t398, label %relay.err124, label %relay.ok125
relay.err124:
  call void @npk_chain_push(i32 166)
  %t399 = insertvalue { %"npk.png_chunks.PngHead", i32 } zeroinitializer, %"npk.png_chunks.PngHead" zeroinitializer, 0
  %t400 = insertvalue { %"npk.png_chunks.PngHead", i32 } %t399, i32 %t397, 1
  call void @"npk.drop.2068"(ptr %t125)
  ret { %"npk.png_chunks.PngHead", i32 } %t400
relay.ok125:
  br label %if.done123
if.done123:
  br label %if.done112
if.done112:
  br label %if.done97
if.done97:
  br label %wh.head26
wh.done28:
  call void @npk_chain_reset(i32 167)
  %t401 = insertvalue { %"npk.png_chunks.PngHead", i32 } zeroinitializer, %"npk.png_chunks.PngHead" zeroinitializer, 0
  %t402 = insertvalue { %"npk.png_chunks.PngHead", i32 } %t401, i32 908901305, 1
  call void @"npk.drop.2068"(ptr %t125)
  ret { %"npk.png_chunks.PngHead", i32 } %t402
}

define { i32 } @"npk.png_chunks.check_gap"({ ptr, i64 } %a0, i64 %a1, %"npk.png_chunks.Chunk" %a2) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca { ptr, i64 }
  %t1 = alloca i64
  %t2 = alloca %"npk.png_chunks.Chunk"
  %t3 = alloca i64
  %t5 = alloca %"npk.png_chunks.Chunk"
  %t7 = alloca i64
  %t8 = alloca i8
  %t32 = alloca i64
  %t34 = alloca i64
  %t35 = alloca i8
  %t51 = alloca %"npk.png_chunks.Chunk"
  store { ptr, i64 } %a0, ptr %t0
  store i64 %a1, ptr %t1
  store %"npk.png_chunks.Chunk" %a2, ptr %t2
  %t4 = load i64, ptr %t1
  store i64 %t4, ptr %t3
  %t6 = load %"npk.png_chunks.Chunk", ptr %t2
  store %"npk.png_chunks.Chunk" %t6, ptr %t5
  store i8 0, ptr %t8
  br label %wh.head0
wh.head0:
  %t9 = load %"npk.png_chunks.Chunk", ptr %t5
  %t10 = extractvalue %"npk.png_chunks.Chunk" %t9, 0
  %t11 = load i32, ptr @"npk.png_chunks.IEND"
  %t12 = icmp ne i32 %t10, %t11
  %t13 = zext i1 %t12 to i8
  %t14 = icmp ne i8 %t13, 0
  br i1 %t14, label %wh.body1, label %wh.done2
wh.body1:
  %t15 = load { ptr, i64 }, ptr %t0
  %t16 = extractvalue { ptr, i64 } %t15, 1
  %t17 = load i64, ptr %t3
  %t18 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t16, i64 %t17)
  %t19 = extractvalue { i64, i1 } %t18, 0
  %t20 = extractvalue { i64, i1 } %t18, 1
  br i1 %t20, label %ovf.trap3, label %ovf.ok4
ovf.trap3:
  call void @npk_chain_reset(i32 168)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok4:
  %t21 = icmp sge i64 %t19, 0
  br i1 %t21, label %dec.nonneg.ok5, label %dec.nonneg.bad6
dec.nonneg.bad6:
  call void @npk_chain_reset(i32 168)
  call void @npk_trap(i32 -4119)
  unreachable
dec.nonneg.ok5:
  %t22 = load i8, ptr %t8
  %t23 = icmp ne i8 %t22, 0
  br i1 %t23, label %dec.cmp7, label %dec.keep8
dec.cmp7:
  %t24 = load i64, ptr %t7
  %t25 = icmp slt i64 %t19, %t24
  br i1 %t25, label %dec.keep8, label %dec.bad9
dec.bad9:
  call void @npk_chain_reset(i32 168)
  call void @npk_trap(i32 -4119)
  unreachable
dec.keep8:
  store i64 %t19, ptr %t7
  store i8 1, ptr %t8
  %t26 = load %"npk.png_chunks.Chunk", ptr %t5
  %t27 = extractvalue %"npk.png_chunks.Chunk" %t26, 0
  %t28 = load i32, ptr @"npk.png_chunks.IDAT"
  %t29 = icmp eq i32 %t27, %t28
  %t30 = zext i1 %t29 to i8
  %t31 = icmp ne i8 %t30, 0
  br i1 %t31, label %if.then10, label %if.done11
if.then10:
  %t33 = load i64, ptr %t1
  store i64 %t33, ptr %t32
  store i8 0, ptr %t35
  br label %wh.head12
wh.head12:
  %t36 = load i64, ptr %t32
  %t37 = load i64, ptr %t3
  %t38 = icmp slt i64 %t36, %t37
  %t39 = zext i1 %t38 to i8
  %t40 = icmp ne i8 %t39, 0
  br i1 %t40, label %wh.body13, label %wh.done14
wh.body13:
  %t41 = load i64, ptr %t3
  %t42 = load i64, ptr %t32
  %t43 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t41, i64 %t42)
  %t44 = extractvalue { i64, i1 } %t43, 0
  %t45 = extractvalue { i64, i1 } %t43, 1
  br i1 %t45, label %ovf.trap15, label %ovf.ok16
ovf.trap15:
  call void @npk_chain_reset(i32 169)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok16:
  %t46 = icmp sge i64 %t44, 0
  br i1 %t46, label %dec.nonneg.ok17, label %dec.nonneg.bad18
dec.nonneg.bad18:
  call void @npk_chain_reset(i32 169)
  call void @npk_trap(i32 -4119)
  unreachable
dec.nonneg.ok17:
  %t47 = load i8, ptr %t35
  %t48 = icmp ne i8 %t47, 0
  br i1 %t48, label %dec.cmp19, label %dec.keep20
dec.cmp19:
  %t49 = load i64, ptr %t34
  %t50 = icmp slt i64 %t44, %t49
  br i1 %t50, label %dec.keep20, label %dec.bad21
dec.bad21:
  call void @npk_chain_reset(i32 169)
  call void @npk_trap(i32 -4119)
  unreachable
dec.keep20:
  store i64 %t44, ptr %t34
  store i8 1, ptr %t35
  %t52 = load { ptr, i64 }, ptr %t0
  %t53 = load i64, ptr %t32
  %t54 = call { %"npk.png_chunks.Chunk", i32 } @"npk.png_chunks.header"({ ptr, i64 } %t52, i64 %t53)
  %t55 = extractvalue { %"npk.png_chunks.Chunk", i32 } %t54, 0
  %t56 = extractvalue { %"npk.png_chunks.Chunk", i32 } %t54, 1
  %t57 = icmp ne i32 %t56, 0
  br i1 %t57, label %relay.err22, label %relay.ok23
relay.err22:
  call void @npk_chain_push(i32 170)
  %t58 = insertvalue { i32 } zeroinitializer, i32 %t56, 0
  ret { i32 } %t58
relay.ok23:
  store %"npk.png_chunks.Chunk" %t55, ptr %t51
  %t59 = load { ptr, i64 }, ptr %t0
  %t60 = load %"npk.png_chunks.Chunk", ptr %t51
  %t61 = call { i64, i32 } @"npk.png_chunks.checked_end"({ ptr, i64 } %t59, %"npk.png_chunks.Chunk" %t60)
  %t62 = extractvalue { i64, i32 } %t61, 0
  %t63 = extractvalue { i64, i32 } %t61, 1
  %t64 = icmp ne i32 %t63, 0
  br i1 %t64, label %relay.err24, label %relay.ok25
relay.err24:
  call void @npk_chain_push(i32 171)
  %t65 = insertvalue { i32 } zeroinitializer, i32 %t63, 0
  ret { i32 } %t65
relay.ok25:
  store i64 %t62, ptr %t32
  br label %wh.head12
wh.done14:
  call void @npk_chain_reset(i32 172)
  %t66 = insertvalue { i32 } zeroinitializer, i32 185484737, 0
  ret { i32 } %t66
if.done11:
  %t67 = load { ptr, i64 }, ptr %t0
  %t68 = extractvalue { ptr, i64 } %t67, 1
  %t69 = load %"npk.png_chunks.Chunk", ptr %t5
  %t70 = extractvalue %"npk.png_chunks.Chunk" %t69, 1
  %t71 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t68, i64 %t70)
  %t72 = extractvalue { i64, i1 } %t71, 0
  %t73 = extractvalue { i64, i1 } %t71, 1
  br i1 %t73, label %ovf.trap28, label %ovf.ok29
ovf.trap28:
  call void @npk_chain_reset(i32 173)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok29:
  %t74 = load %"npk.png_chunks.Chunk", ptr %t5
  %t75 = extractvalue %"npk.png_chunks.Chunk" %t74, 2
  %t76 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t75, i64 4)
  %t77 = extractvalue { i64, i1 } %t76, 0
  %t78 = extractvalue { i64, i1 } %t76, 1
  br i1 %t78, label %ovf.trap30, label %ovf.ok31
ovf.trap30:
  call void @npk_chain_reset(i32 173)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok31:
  %t79 = icmp slt i64 %t72, %t77
  %t80 = zext i1 %t79 to i8
  %t81 = icmp ne i8 %t80, 0
  br i1 %t81, label %if.then26, label %if.done27
if.then26:
  call void @npk_chain_reset(i32 173)
  %t82 = insertvalue { i32 } zeroinitializer, i32 908901305, 0
  ret { i32 } %t82
if.done27:
  %t83 = load %"npk.png_chunks.Chunk", ptr %t5
  %t84 = extractvalue %"npk.png_chunks.Chunk" %t83, 1
  %t85 = load %"npk.png_chunks.Chunk", ptr %t5
  %t86 = extractvalue %"npk.png_chunks.Chunk" %t85, 2
  %t87 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t84, i64 %t86)
  %t88 = extractvalue { i64, i1 } %t87, 0
  %t89 = extractvalue { i64, i1 } %t87, 1
  br i1 %t89, label %ovf.trap32, label %ovf.ok33
ovf.trap32:
  call void @npk_chain_reset(i32 174)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok33:
  %t90 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t88, i64 4)
  %t91 = extractvalue { i64, i1 } %t90, 0
  %t92 = extractvalue { i64, i1 } %t90, 1
  br i1 %t92, label %ovf.trap34, label %ovf.ok35
ovf.trap34:
  call void @npk_chain_reset(i32 174)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok35:
  store i64 %t91, ptr %t3
  %t93 = load { ptr, i64 }, ptr %t0
  %t94 = load i64, ptr %t3
  %t95 = call { %"npk.png_chunks.Chunk", i32 } @"npk.png_chunks.header"({ ptr, i64 } %t93, i64 %t94)
  %t96 = extractvalue { %"npk.png_chunks.Chunk", i32 } %t95, 0
  %t97 = extractvalue { %"npk.png_chunks.Chunk", i32 } %t95, 1
  %t98 = icmp ne i32 %t97, 0
  br i1 %t98, label %relay.err36, label %relay.ok37
relay.err36:
  call void @npk_chain_push(i32 175)
  %t99 = insertvalue { i32 } zeroinitializer, i32 %t97, 0
  ret { i32 } %t99
relay.ok37:
  store %"npk.png_chunks.Chunk" %t96, ptr %t5
  br label %wh.head0
wh.done2:
  ret { i32 } { i32 0 }
}

define { i32 } @"npk.png_chunks.end_idat"(ptr %a0, i8 %a1) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca ptr
  %t1 = alloca i8
  %t15 = alloca i64
  %t22 = alloca %"npk.png_chunks.Chunk"
  store ptr %a0, ptr %t0
  store i8 %a1, ptr %t1
  %t2 = load ptr, ptr %t0
  %t3 = load %"npk.png_chunks.IdatSrc", ptr %t2
  %t4 = extractvalue %"npk.png_chunks.IdatSrc" %t3, 0
  %t5 = load ptr, ptr %t0
  %t6 = load %"npk.png_chunks.IdatSrc", ptr %t5
  %t7 = extractvalue %"npk.png_chunks.IdatSrc" %t6, 1
  %t8 = load ptr, ptr %t0
  %t9 = load %"npk.png_chunks.IdatSrc", ptr %t8
  %t10 = extractvalue %"npk.png_chunks.IdatSrc" %t9, 3
  %t11 = call { i32 } @"npk.png_chunks.check_crc"({ ptr, i64 } %t4, i64 %t7, i32 %t10)
  %t12 = extractvalue { i32 } %t11, 0
  %t13 = icmp ne i32 %t12, 0
  br i1 %t13, label %relay.err0, label %relay.ok1
relay.err0:
  call void @npk_chain_push(i32 176)
  %t14 = insertvalue { i32 } zeroinitializer, i32 %t12, 0
  ret { i32 } %t14
relay.ok1:
  %t16 = load ptr, ptr %t0
  %t17 = load %"npk.png_chunks.IdatSrc", ptr %t16
  %t18 = extractvalue %"npk.png_chunks.IdatSrc" %t17, 1
  %t19 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t18, i64 4)
  %t20 = extractvalue { i64, i1 } %t19, 0
  %t21 = extractvalue { i64, i1 } %t19, 1
  br i1 %t21, label %ovf.trap2, label %ovf.ok3
ovf.trap2:
  call void @npk_chain_reset(i32 177)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok3:
  store i64 %t20, ptr %t15
  %t23 = load ptr, ptr %t0
  %t24 = load %"npk.png_chunks.IdatSrc", ptr %t23
  %t25 = extractvalue %"npk.png_chunks.IdatSrc" %t24, 0
  %t26 = load i64, ptr %t15
  %t27 = call { %"npk.png_chunks.Chunk", i32 } @"npk.png_chunks.header"({ ptr, i64 } %t25, i64 %t26)
  %t28 = extractvalue { %"npk.png_chunks.Chunk", i32 } %t27, 0
  %t29 = extractvalue { %"npk.png_chunks.Chunk", i32 } %t27, 1
  %t30 = icmp ne i32 %t29, 0
  br i1 %t30, label %relay.err4, label %relay.ok5
relay.err4:
  call void @npk_chain_push(i32 178)
  %t31 = insertvalue { i32 } zeroinitializer, i32 %t29, 0
  ret { i32 } %t31
relay.ok5:
  store %"npk.png_chunks.Chunk" %t28, ptr %t22
  %t32 = load %"npk.png_chunks.Chunk", ptr %t22
  %t33 = extractvalue %"npk.png_chunks.Chunk" %t32, 0
  %t34 = load i32, ptr @"npk.png_chunks.IDAT"
  %t35 = icmp ne i32 %t33, %t34
  %t36 = zext i1 %t35 to i8
  %t37 = icmp ne i8 %t36, 0
  br i1 %t37, label %if.then6, label %if.else8
if.then6:
  %t38 = load i8, ptr %t1
  %t39 = icmp ne i8 %t38, 0
  br i1 %t39, label %if.then9, label %if.done10
if.then9:
  %t40 = load ptr, ptr %t0
  %t41 = load %"npk.png_chunks.IdatSrc", ptr %t40
  %t42 = extractvalue %"npk.png_chunks.IdatSrc" %t41, 0
  %t43 = load i64, ptr %t15
  %t44 = load %"npk.png_chunks.Chunk", ptr %t22
  %t45 = call { i32 } @"npk.png_chunks.check_gap"({ ptr, i64 } %t42, i64 %t43, %"npk.png_chunks.Chunk" %t44)
  %t46 = extractvalue { i32 } %t45, 0
  %t47 = icmp ne i32 %t46, 0
  br i1 %t47, label %relay.err11, label %relay.ok12
relay.err11:
  call void @npk_chain_push(i32 179)
  %t48 = insertvalue { i32 } zeroinitializer, i32 %t46, 0
  ret { i32 } %t48
relay.ok12:
  br label %if.done10
if.done10:
  %t49 = load ptr, ptr %t0
  %t50 = getelementptr %"npk.png_chunks.IdatSrc", ptr %t49, i32 0, i32 1
  %t51 = load i64, ptr %t15
  store i64 %t51, ptr %t50
  %t52 = load ptr, ptr %t0
  %t53 = getelementptr %"npk.png_chunks.IdatSrc", ptr %t52, i32 0, i32 4
  store i8 1, ptr %t53
  br label %if.done7
if.else8:
  %t54 = load ptr, ptr %t0
  %t55 = getelementptr %"npk.png_chunks.IdatSrc", ptr %t54, i32 0, i32 1
  %t56 = load %"npk.png_chunks.Chunk", ptr %t22
  %t57 = extractvalue %"npk.png_chunks.Chunk" %t56, 1
  store i64 %t57, ptr %t55
  %t58 = load ptr, ptr %t0
  %t59 = getelementptr %"npk.png_chunks.IdatSrc", ptr %t58, i32 0, i32 2
  %t60 = load %"npk.png_chunks.Chunk", ptr %t22
  %t61 = extractvalue %"npk.png_chunks.Chunk" %t60, 2
  store i64 %t61, ptr %t59
  %t62 = load ptr, ptr %t0
  %t63 = getelementptr %"npk.png_chunks.IdatSrc", ptr %t62, i32 0, i32 3
  %t64 = load ptr, ptr %t0
  %t65 = load %"npk.png_chunks.IdatSrc", ptr %t64
  %t66 = extractvalue %"npk.png_chunks.IdatSrc" %t65, 0
  %t67 = extractvalue { ptr, i64 } %t66, 0
  %t68 = extractvalue { ptr, i64 } %t66, 1
  %t69 = load i64, ptr %t15
  %t70 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t69, i64 4)
  %t71 = extractvalue { i64, i1 } %t70, 0
  %t72 = extractvalue { i64, i1 } %t70, 1
  br i1 %t72, label %ovf.trap13, label %ovf.ok14
ovf.trap13:
  call void @npk_chain_reset(i32 180)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok14:
  %t73 = load %"npk.png_chunks.Chunk", ptr %t22
  %t74 = extractvalue %"npk.png_chunks.Chunk" %t73, 1
  %t75 = icmp ule i64 %t71, %t74
  %t76 = icmp ule i64 %t74, %t68
  %t77 = and i1 %t75, %t76
  br i1 %t77, label %rng.ok16, label %rng.oob15
rng.oob15:
  call void @npk_chain_reset(i32 180)
  call void @npk_trap(i32 -4099)
  unreachable
rng.ok16:
  %t78 = getelementptr i8, ptr %t67, i64 %t71
  %t79 = sub i64 %t74, %t71
  %t80 = insertvalue { ptr, i64 } zeroinitializer, ptr %t78, 0
  %t81 = insertvalue { ptr, i64 } %t80, i64 %t79, 1
  %t82 = call { i32, i32 } @"npk.png_chunks.crc32"(i32 4294967295, { ptr, i64 } %t81)
  %t83 = extractvalue { i32, i32 } %t82, 0
  store i32 %t83, ptr %t63
  br label %if.done7
if.done7:
  ret { i32 } { i32 0 }
}

define { i32, i32 } @"npk.png_chunks.idat_next"(ptr %a0, { ptr, i64 } %a1) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca ptr
  %t1 = alloca { ptr, i64 }
  %t2 = alloca i64
  %t3 = alloca i8
  %t39 = alloca i64
  %t80 = alloca i64
  %t81 = alloca i8
  %t83 = alloca i64
  store ptr %a0, ptr %t0
  store { ptr, i64 } %a1, ptr %t1
  store i8 0, ptr %t3
  br label %wh.head0
wh.head0:
  %t4 = load ptr, ptr %t0
  %t5 = load %"npk.png_chunks.IdatSrc", ptr %t4
  %t6 = extractvalue %"npk.png_chunks.IdatSrc" %t5, 4
  %t7 = icmp ne i8 %t6, 0
  %t8 = xor i1 %t7, true
  %t9 = zext i1 %t8 to i8
  %t10 = icmp ne i8 %t9, 0
  br i1 %t10, label %wh.body1, label %wh.done2
wh.body1:
  %t11 = load ptr, ptr %t0
  %t12 = load %"npk.png_chunks.IdatSrc", ptr %t11
  %t13 = extractvalue %"npk.png_chunks.IdatSrc" %t12, 0
  %t14 = extractvalue { ptr, i64 } %t13, 1
  %t15 = load ptr, ptr %t0
  %t16 = load %"npk.png_chunks.IdatSrc", ptr %t15
  %t17 = extractvalue %"npk.png_chunks.IdatSrc" %t16, 1
  %t18 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t14, i64 %t17)
  %t19 = extractvalue { i64, i1 } %t18, 0
  %t20 = extractvalue { i64, i1 } %t18, 1
  br i1 %t20, label %ovf.trap3, label %ovf.ok4
ovf.trap3:
  call void @npk_chain_reset(i32 181)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok4:
  %t21 = icmp sge i64 %t19, 0
  br i1 %t21, label %dec.nonneg.ok5, label %dec.nonneg.bad6
dec.nonneg.bad6:
  call void @npk_chain_reset(i32 181)
  call void @npk_trap(i32 -4119)
  unreachable
dec.nonneg.ok5:
  %t22 = load i8, ptr %t3
  %t23 = icmp ne i8 %t22, 0
  br i1 %t23, label %dec.cmp7, label %dec.keep8
dec.cmp7:
  %t24 = load i64, ptr %t2
  %t25 = icmp slt i64 %t19, %t24
  br i1 %t25, label %dec.keep8, label %dec.bad9
dec.bad9:
  call void @npk_chain_reset(i32 181)
  call void @npk_trap(i32 -4119)
  unreachable
dec.keep8:
  store i64 %t19, ptr %t2
  store i8 1, ptr %t3
  %t26 = load ptr, ptr %t0
  %t27 = load %"npk.png_chunks.IdatSrc", ptr %t26
  %t28 = extractvalue %"npk.png_chunks.IdatSrc" %t27, 2
  %t29 = icmp ne i64 %t28, 0
  %t30 = zext i1 %t29 to i8
  %t31 = icmp ne i8 %t30, 0
  br i1 %t31, label %if.then10, label %if.done11
if.then10:
  %t32 = load { ptr, i64 }, ptr %t1
  %t33 = extractvalue { ptr, i64 } %t32, 1
  %t34 = icmp eq i64 %t33, 0
  %t35 = zext i1 %t34 to i8
  %t36 = icmp ne i8 %t35, 0
  br i1 %t36, label %if.then12, label %if.done13
if.then12:
  call void @npk_chain_reset(i32 182)
  %t37 = insertvalue { i32, i32 } zeroinitializer, i32 0, 0
  %t38 = insertvalue { i32, i32 } %t37, i32 908901305, 1
  ret { i32, i32 } %t38
if.done13:
  %t40 = load ptr, ptr %t0
  %t41 = load %"npk.png_chunks.IdatSrc", ptr %t40
  %t42 = extractvalue %"npk.png_chunks.IdatSrc" %t41, 2
  store i64 %t42, ptr %t39
  %t43 = load i64, ptr %t39
  %t44 = load { ptr, i64 }, ptr %t1
  %t45 = extractvalue { ptr, i64 } %t44, 1
  %t46 = icmp sgt i64 %t43, %t45
  %t47 = zext i1 %t46 to i8
  %t48 = icmp ne i8 %t47, 0
  br i1 %t48, label %if.then14, label %if.done15
if.then14:
  %t49 = load { ptr, i64 }, ptr %t1
  %t50 = extractvalue { ptr, i64 } %t49, 1
  store i64 %t50, ptr %t39
  br label %if.done15
if.done15:
  %t51 = load i64, ptr %t39
  %t52 = load ptr, ptr %t0
  %t53 = load %"npk.png_chunks.IdatSrc", ptr %t52
  %t54 = extractvalue %"npk.png_chunks.IdatSrc" %t53, 0
  %t55 = extractvalue { ptr, i64 } %t54, 1
  %t56 = load ptr, ptr %t0
  %t57 = load %"npk.png_chunks.IdatSrc", ptr %t56
  %t58 = extractvalue %"npk.png_chunks.IdatSrc" %t57, 1
  %t59 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t55, i64 %t58)
  %t60 = extractvalue { i64, i1 } %t59, 0
  %t61 = extractvalue { i64, i1 } %t59, 1
  br i1 %t61, label %ovf.trap18, label %ovf.ok19
ovf.trap18:
  call void @npk_chain_reset(i32 183)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok19:
  %t62 = icmp sgt i64 %t51, %t60
  %t63 = zext i1 %t62 to i8
  %t64 = icmp ne i8 %t63, 0
  br i1 %t64, label %if.then16, label %if.done17
if.then16:
  call void @npk_chain_reset(i32 183)
  %t65 = insertvalue { i32, i32 } zeroinitializer, i32 0, 0
  %t66 = insertvalue { i32, i32 } %t65, i32 908901305, 1
  ret { i32, i32 } %t66
if.done17:
  %t67 = load i64, ptr %t39
  %t68 = insertvalue { i64, i64, i8 } zeroinitializer, i64 0, 0
  %t69 = insertvalue { i64, i64, i8 } %t68, i64 %t67, 1
  %t70 = insertvalue { i64, i64, i8 } %t69, i8 0, 2
  %t71 = extractvalue { i64, i64, i8 } %t70, 0
  %t72 = extractvalue { i64, i64, i8 } %t70, 1
  %t73 = extractvalue { i64, i64, i8 } %t70, 2
  %t74 = icmp ne i8 %t73, 0
  %t75 = icmp sgt i64 %t71, %t72
  %t76 = icmp sge i64 %t71, %t72
  %t77 = select i1 %t74, i1 %t75, i1 %t76
  %t78 = sub i64 %t72, 1
  %t79 = select i1 %t74, i64 %t72, i64 %t78
  store i64 %t79, ptr %t80
  %t82 = zext i1 %t77 to i8
  store i8 %t82, ptr %t81
  store i64 %t71, ptr %t83
  br label %fr.head20
fr.head20:
  %t84 = load i8, ptr %t81
  %t85 = icmp ne i8 %t84, 0
  br i1 %t85, label %fr.done23, label %fr.body21
fr.body21:
  %t86 = load { ptr, i64 }, ptr %t1
  %t87 = load i64, ptr %t83
  %t88 = extractvalue { ptr, i64 } %t86, 1
  %t89 = icmp ult i64 %t87, %t88
  br i1 %t89, label %idx.ok25, label %idx.oob24
idx.oob24:
  call void @npk_chain_reset(i32 184)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok25:
  %t90 = extractvalue { ptr, i64 } %t86, 0
  %t91 = getelementptr i8, ptr %t90, i64 %t87
  %t92 = load ptr, ptr %t0
  %t93 = load %"npk.png_chunks.IdatSrc", ptr %t92
  %t94 = extractvalue %"npk.png_chunks.IdatSrc" %t93, 0
  %t95 = load ptr, ptr %t0
  %t96 = load %"npk.png_chunks.IdatSrc", ptr %t95
  %t97 = extractvalue %"npk.png_chunks.IdatSrc" %t96, 1
  %t98 = load i64, ptr %t83
  %t99 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t97, i64 %t98)
  %t100 = extractvalue { i64, i1 } %t99, 0
  %t101 = extractvalue { i64, i1 } %t99, 1
  br i1 %t101, label %ovf.trap26, label %ovf.ok27
ovf.trap26:
  call void @npk_chain_reset(i32 184)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok27:
  %t102 = extractvalue { ptr, i64 } %t94, 1
  %t103 = icmp ult i64 %t100, %t102
  br i1 %t103, label %idx.ok29, label %idx.oob28
idx.oob28:
  call void @npk_chain_reset(i32 184)
  call void @npk_trap(i32 -4099)
  unreachable
idx.ok29:
  %t104 = extractvalue { ptr, i64 } %t94, 0
  %t105 = getelementptr i8, ptr %t104, i64 %t100
  %t106 = load i8, ptr %t105
  store i8 %t106, ptr %t91
  br label %fr.incr22
fr.incr22:
  %t107 = load i64, ptr %t83
  %t108 = load i64, ptr %t80
  %t109 = icmp eq i64 %t107, %t108
  %t110 = zext i1 %t109 to i8
  store i8 %t110, ptr %t81
  %t111 = select i1 %t109, i64 0, i64 1
  %t112 = add i64 %t107, %t111
  store i64 %t112, ptr %t83
  br label %fr.head20
fr.done23:
  %t113 = load ptr, ptr %t0
  %t114 = getelementptr %"npk.png_chunks.IdatSrc", ptr %t113, i32 0, i32 3
  %t115 = load ptr, ptr %t0
  %t116 = load %"npk.png_chunks.IdatSrc", ptr %t115
  %t117 = extractvalue %"npk.png_chunks.IdatSrc" %t116, 3
  %t118 = load { ptr, i64 }, ptr %t1
  %t119 = extractvalue { ptr, i64 } %t118, 0
  %t120 = extractvalue { ptr, i64 } %t118, 1
  %t121 = load i64, ptr %t39
  %t122 = icmp ule i64 0, %t121
  %t123 = icmp ule i64 %t121, %t120
  %t124 = and i1 %t122, %t123
  br i1 %t124, label %rng.ok31, label %rng.oob30
rng.oob30:
  call void @npk_chain_reset(i32 185)
  call void @npk_trap(i32 -4099)
  unreachable
rng.ok31:
  %t125 = getelementptr i8, ptr %t119, i64 0
  %t126 = sub i64 %t121, 0
  %t127 = insertvalue { ptr, i64 } zeroinitializer, ptr %t125, 0
  %t128 = insertvalue { ptr, i64 } %t127, i64 %t126, 1
  %t129 = call { i32, i32 } @"npk.png_chunks.crc32"(i32 %t117, { ptr, i64 } %t128)
  %t130 = extractvalue { i32, i32 } %t129, 0
  store i32 %t130, ptr %t114
  %t131 = load ptr, ptr %t0
  %t132 = getelementptr %"npk.png_chunks.IdatSrc", ptr %t131, i32 0, i32 1
  %t133 = load i64, ptr %t132
  %t134 = load i64, ptr %t39
  %t135 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t133, i64 %t134)
  %t136 = extractvalue { i64, i1 } %t135, 0
  %t137 = extractvalue { i64, i1 } %t135, 1
  br i1 %t137, label %ovf.trap32, label %ovf.ok33
ovf.trap32:
  call void @npk_chain_reset(i32 186)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok33:
  store i64 %t136, ptr %t132
  %t138 = load ptr, ptr %t0
  %t139 = getelementptr %"npk.png_chunks.IdatSrc", ptr %t138, i32 0, i32 2
  %t140 = load i64, ptr %t139
  %t141 = load i64, ptr %t39
  %t142 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t140, i64 %t141)
  %t143 = extractvalue { i64, i1 } %t142, 0
  %t144 = extractvalue { i64, i1 } %t142, 1
  br i1 %t144, label %ovf.trap34, label %ovf.ok35
ovf.trap34:
  call void @npk_chain_reset(i32 187)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok35:
  store i64 %t143, ptr %t139
  %t145 = load ptr, ptr %t0
  %t146 = load %"npk.png_chunks.IdatSrc", ptr %t145
  %t147 = extractvalue %"npk.png_chunks.IdatSrc" %t146, 2
  %t148 = icmp eq i64 %t147, 0
  %t149 = zext i1 %t148 to i8
  %t150 = icmp ne i8 %t149, 0
  br i1 %t150, label %if.then36, label %if.done37
if.then36:
  %t151 = load ptr, ptr %t0
  %t152 = call { i32 } @"npk.png_chunks.end_idat"(ptr %t151, i8 1)
  %t153 = extractvalue { i32 } %t152, 0
  %t154 = icmp ne i32 %t153, 0
  br i1 %t154, label %relay.err38, label %relay.ok39
relay.err38:
  call void @npk_chain_push(i32 188)
  %t155 = insertvalue { i32, i32 } zeroinitializer, i32 0, 0
  %t156 = insertvalue { i32, i32 } %t155, i32 %t153, 1
  ret { i32, i32 } %t156
relay.ok39:
  br label %if.done37
if.done37:
  %t157 = load i64, ptr %t39
  %t158 = trunc i64 %t157 to i32
  %t159 = insertvalue { i32, i32 } zeroinitializer, i32 %t158, 0
  %t160 = insertvalue { i32, i32 } %t159, i32 0, 1
  ret { i32, i32 } %t160
if.done11:
  %t161 = load ptr, ptr %t0
  %t162 = call { i32 } @"npk.png_chunks.end_idat"(ptr %t161, i8 1)
  %t163 = extractvalue { i32 } %t162, 0
  %t164 = icmp ne i32 %t163, 0
  br i1 %t164, label %relay.err40, label %relay.ok41
relay.err40:
  call void @npk_chain_push(i32 189)
  %t165 = insertvalue { i32, i32 } zeroinitializer, i32 0, 0
  %t166 = insertvalue { i32, i32 } %t165, i32 %t163, 1
  ret { i32, i32 } %t166
relay.ok41:
  br label %wh.head0
wh.done2:
  %t167 = insertvalue { i32, i32 } zeroinitializer, i32 0, 0
  %t168 = insertvalue { i32, i32 } %t167, i32 0, 1
  ret { i32, i32 } %t168
}

define { i8, i32 } @"npk.png_chunks.early_time"(ptr %a0) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca ptr
  %t1 = alloca i64
  %t2 = alloca i64
  %t9 = alloca i64
  %t10 = alloca i8
  store ptr %a0, ptr %t0
  store i64 33, ptr %t1
  %t3 = load ptr, ptr %t0
  %t4 = load %"npk.png_chunks.PngHead", ptr %t3
  %t5 = extractvalue %"npk.png_chunks.PngHead" %t4, 5
  %t6 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t5, i64 8)
  %t7 = extractvalue { i64, i1 } %t6, 0
  %t8 = extractvalue { i64, i1 } %t6, 1
  br i1 %t8, label %ovf.trap0, label %ovf.ok1
ovf.trap0:
  call void @npk_chain_reset(i32 190)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok1:
  store i64 %t7, ptr %t2
  store i8 0, ptr %t10
  br label %wh.head2
wh.head2:
  %t11 = load i64, ptr %t1
  %t12 = load i64, ptr %t2
  %t13 = icmp slt i64 %t11, %t12
  %t14 = zext i1 %t13 to i8
  %t15 = icmp ne i8 %t14, 0
  br i1 %t15, label %wh.body3, label %wh.done4
wh.body3:
  %t16 = load i64, ptr %t2
  %t17 = load i64, ptr %t1
  %t18 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t16, i64 %t17)
  %t19 = extractvalue { i64, i1 } %t18, 0
  %t20 = extractvalue { i64, i1 } %t18, 1
  br i1 %t20, label %ovf.trap5, label %ovf.ok6
ovf.trap5:
  call void @npk_chain_reset(i32 191)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok6:
  %t21 = icmp sge i64 %t19, 0
  br i1 %t21, label %dec.nonneg.ok7, label %dec.nonneg.bad8
dec.nonneg.bad8:
  call void @npk_chain_reset(i32 191)
  call void @npk_trap(i32 -4119)
  unreachable
dec.nonneg.ok7:
  %t22 = load i8, ptr %t10
  %t23 = icmp ne i8 %t22, 0
  br i1 %t23, label %dec.cmp9, label %dec.keep10
dec.cmp9:
  %t24 = load i64, ptr %t9
  %t25 = icmp slt i64 %t19, %t24
  br i1 %t25, label %dec.keep10, label %dec.bad11
dec.bad11:
  call void @npk_chain_reset(i32 191)
  call void @npk_trap(i32 -4119)
  unreachable
dec.keep10:
  store i64 %t19, ptr %t9
  store i8 1, ptr %t10
  %t26 = load ptr, ptr %t0
  %t27 = load %"npk.png_chunks.PngHead", ptr %t26
  %t28 = extractvalue %"npk.png_chunks.PngHead" %t27, 4
  %t29 = load i64, ptr %t1
  %t30 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t29, i64 4)
  %t31 = extractvalue { i64, i1 } %t30, 0
  %t32 = extractvalue { i64, i1 } %t30, 1
  br i1 %t32, label %ovf.trap14, label %ovf.ok15
ovf.trap14:
  call void @npk_chain_reset(i32 192)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok15:
  %t33 = call { i32, i32 } @"npk.png_chunks.be32"({ ptr, i64 } %t28, i64 %t31)
  %t34 = extractvalue { i32, i32 } %t33, 0
  %t35 = load i32, ptr @"npk.png_chunks.tIME"
  %t36 = icmp eq i32 %t34, %t35
  %t37 = zext i1 %t36 to i8
  %t38 = icmp ne i8 %t37, 0
  br i1 %t38, label %if.then12, label %if.done13
if.then12:
  %t39 = insertvalue { i8, i32 } zeroinitializer, i8 1, 0
  %t40 = insertvalue { i8, i32 } %t39, i32 0, 1
  ret { i8, i32 } %t40
if.done13:
  %t41 = load i64, ptr %t1
  %t42 = load ptr, ptr %t0
  %t43 = load %"npk.png_chunks.PngHead", ptr %t42
  %t44 = extractvalue %"npk.png_chunks.PngHead" %t43, 4
  %t45 = load i64, ptr %t1
  %t46 = call { i32, i32 } @"npk.png_chunks.be32"({ ptr, i64 } %t44, i64 %t45)
  %t47 = extractvalue { i32, i32 } %t46, 0
  %t48 = zext i32 %t47 to i64
  %t49 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 12, i64 %t48)
  %t50 = extractvalue { i64, i1 } %t49, 0
  %t51 = extractvalue { i64, i1 } %t49, 1
  br i1 %t51, label %ovf.trap16, label %ovf.ok17
ovf.trap16:
  call void @npk_chain_reset(i32 193)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok17:
  %t52 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t41, i64 %t50)
  %t53 = extractvalue { i64, i1 } %t52, 0
  %t54 = extractvalue { i64, i1 } %t52, 1
  br i1 %t54, label %ovf.trap18, label %ovf.ok19
ovf.trap18:
  call void @npk_chain_reset(i32 193)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok19:
  store i64 %t53, ptr %t1
  br label %wh.head2
wh.done4:
  %t55 = insertvalue { i8, i32 } zeroinitializer, i8 0, 0
  %t56 = insertvalue { i8, i32 } %t55, i32 0, 1
  ret { i8, i32 } %t56
}

define { i32 } @"npk.png_chunks.chunks_finish"(ptr %a0) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca ptr
  %t1 = alloca i64
  %t2 = alloca i8
  %t27 = alloca i64
  %t48 = alloca i64
  %t93 = alloca i64
  %t98 = alloca i8
  %t99 = alloca i64
  %t100 = alloca i8
  %t122 = alloca %"npk.png_chunks.Chunk"
  %t161 = alloca i8
  %t219 = alloca i8
  %t230 = alloca i8
  store ptr %a0, ptr %t0
  store i8 0, ptr %t2
  br label %wh.head0
wh.head0:
  %t3 = load ptr, ptr %t0
  %t4 = load %"npk.png_chunks.PngHead", ptr %t3
  %t5 = extractvalue %"npk.png_chunks.PngHead" %t4, 3
  %t6 = extractvalue %"npk.png_chunks.IdatSrc" %t5, 4
  %t7 = icmp ne i8 %t6, 0
  %t8 = xor i1 %t7, true
  %t9 = zext i1 %t8 to i8
  %t10 = icmp ne i8 %t9, 0
  br i1 %t10, label %wh.body1, label %wh.done2
wh.body1:
  %t11 = load ptr, ptr %t0
  %t12 = load %"npk.png_chunks.PngHead", ptr %t11
  %t13 = extractvalue %"npk.png_chunks.PngHead" %t12, 4
  %t14 = extractvalue { ptr, i64 } %t13, 1
  %t15 = load ptr, ptr %t0
  %t16 = load %"npk.png_chunks.PngHead", ptr %t15
  %t17 = extractvalue %"npk.png_chunks.PngHead" %t16, 3
  %t18 = extractvalue %"npk.png_chunks.IdatSrc" %t17, 1
  %t19 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t14, i64 %t18)
  %t20 = extractvalue { i64, i1 } %t19, 0
  %t21 = extractvalue { i64, i1 } %t19, 1
  br i1 %t21, label %ovf.trap3, label %ovf.ok4
ovf.trap3:
  call void @npk_chain_reset(i32 194)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok4:
  %t22 = icmp sge i64 %t20, 0
  br i1 %t22, label %dec.nonneg.ok5, label %dec.nonneg.bad6
dec.nonneg.bad6:
  call void @npk_chain_reset(i32 194)
  call void @npk_trap(i32 -4119)
  unreachable
dec.nonneg.ok5:
  %t23 = load i8, ptr %t2
  %t24 = icmp ne i8 %t23, 0
  br i1 %t24, label %dec.cmp7, label %dec.keep8
dec.cmp7:
  %t25 = load i64, ptr %t1
  %t26 = icmp slt i64 %t20, %t25
  br i1 %t26, label %dec.keep8, label %dec.bad9
dec.bad9:
  call void @npk_chain_reset(i32 194)
  call void @npk_trap(i32 -4119)
  unreachable
dec.keep8:
  store i64 %t20, ptr %t1
  store i8 1, ptr %t2
  %t28 = load ptr, ptr %t0
  %t29 = load %"npk.png_chunks.PngHead", ptr %t28
  %t30 = extractvalue %"npk.png_chunks.PngHead" %t29, 3
  %t31 = extractvalue %"npk.png_chunks.IdatSrc" %t30, 1
  store i64 %t31, ptr %t27
  %t32 = load ptr, ptr %t0
  %t33 = load %"npk.png_chunks.PngHead", ptr %t32
  %t34 = extractvalue %"npk.png_chunks.PngHead" %t33, 3
  %t35 = extractvalue %"npk.png_chunks.IdatSrc" %t34, 2
  %t36 = load ptr, ptr %t0
  %t37 = load %"npk.png_chunks.PngHead", ptr %t36
  %t38 = extractvalue %"npk.png_chunks.PngHead" %t37, 4
  %t39 = extractvalue { ptr, i64 } %t38, 1
  %t40 = load i64, ptr %t27
  %t41 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t39, i64 %t40)
  %t42 = extractvalue { i64, i1 } %t41, 0
  %t43 = extractvalue { i64, i1 } %t41, 1
  br i1 %t43, label %ovf.trap12, label %ovf.ok13
ovf.trap12:
  call void @npk_chain_reset(i32 195)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok13:
  %t44 = icmp sgt i64 %t35, %t42
  %t45 = zext i1 %t44 to i8
  %t46 = icmp ne i8 %t45, 0
  br i1 %t46, label %if.then10, label %if.done11
if.then10:
  call void @npk_chain_reset(i32 195)
  %t47 = insertvalue { i32 } zeroinitializer, i32 908901305, 0
  ret { i32 } %t47
if.done11:
  %t49 = load i64, ptr %t27
  %t50 = load ptr, ptr %t0
  %t51 = load %"npk.png_chunks.PngHead", ptr %t50
  %t52 = extractvalue %"npk.png_chunks.PngHead" %t51, 3
  %t53 = extractvalue %"npk.png_chunks.IdatSrc" %t52, 2
  %t54 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t49, i64 %t53)
  %t55 = extractvalue { i64, i1 } %t54, 0
  %t56 = extractvalue { i64, i1 } %t54, 1
  br i1 %t56, label %ovf.trap14, label %ovf.ok15
ovf.trap14:
  call void @npk_chain_reset(i32 196)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok15:
  store i64 %t55, ptr %t48
  %t57 = load ptr, ptr %t0
  %t58 = getelementptr %"npk.png_chunks.PngHead", ptr %t57, i32 0, i32 3
  %t59 = getelementptr %"npk.png_chunks.IdatSrc", ptr %t58, i32 0, i32 3
  %t60 = load ptr, ptr %t0
  %t61 = load %"npk.png_chunks.PngHead", ptr %t60
  %t62 = extractvalue %"npk.png_chunks.PngHead" %t61, 3
  %t63 = extractvalue %"npk.png_chunks.IdatSrc" %t62, 3
  %t64 = load ptr, ptr %t0
  %t65 = load %"npk.png_chunks.PngHead", ptr %t64
  %t66 = extractvalue %"npk.png_chunks.PngHead" %t65, 4
  %t67 = extractvalue { ptr, i64 } %t66, 0
  %t68 = extractvalue { ptr, i64 } %t66, 1
  %t69 = load i64, ptr %t27
  %t70 = load i64, ptr %t48
  %t71 = icmp ule i64 %t69, %t70
  %t72 = icmp ule i64 %t70, %t68
  %t73 = and i1 %t71, %t72
  br i1 %t73, label %rng.ok17, label %rng.oob16
rng.oob16:
  call void @npk_chain_reset(i32 197)
  call void @npk_trap(i32 -4099)
  unreachable
rng.ok17:
  %t74 = getelementptr i8, ptr %t67, i64 %t69
  %t75 = sub i64 %t70, %t69
  %t76 = insertvalue { ptr, i64 } zeroinitializer, ptr %t74, 0
  %t77 = insertvalue { ptr, i64 } %t76, i64 %t75, 1
  %t78 = call { i32, i32 } @"npk.png_chunks.crc32"(i32 %t63, { ptr, i64 } %t77)
  %t79 = extractvalue { i32, i32 } %t78, 0
  store i32 %t79, ptr %t59
  %t80 = load ptr, ptr %t0
  %t81 = getelementptr %"npk.png_chunks.PngHead", ptr %t80, i32 0, i32 3
  %t82 = getelementptr %"npk.png_chunks.IdatSrc", ptr %t81, i32 0, i32 1
  %t83 = load i64, ptr %t48
  store i64 %t83, ptr %t82
  %t84 = load ptr, ptr %t0
  %t85 = getelementptr %"npk.png_chunks.PngHead", ptr %t84, i32 0, i32 3
  %t86 = getelementptr %"npk.png_chunks.IdatSrc", ptr %t85, i32 0, i32 2
  store i64 0, ptr %t86
  %t87 = load ptr, ptr %t0
  %t88 = getelementptr %"npk.png_chunks.PngHead", ptr %t87, i32 0, i32 3
  %t89 = call { i32 } @"npk.png_chunks.end_idat"(ptr %t88, i8 0)
  %t90 = extractvalue { i32 } %t89, 0
  %t91 = icmp ne i32 %t90, 0
  br i1 %t91, label %relay.err18, label %relay.ok19
relay.err18:
  call void @npk_chain_push(i32 198)
  %t92 = insertvalue { i32 } zeroinitializer, i32 %t90, 0
  ret { i32 } %t92
relay.ok19:
  br label %wh.head0
wh.done2:
  %t94 = load ptr, ptr %t0
  %t95 = load %"npk.png_chunks.PngHead", ptr %t94
  %t96 = extractvalue %"npk.png_chunks.PngHead" %t95, 3
  %t97 = extractvalue %"npk.png_chunks.IdatSrc" %t96, 1
  store i64 %t97, ptr %t93
  store i8 0, ptr %t98
  store i8 0, ptr %t100
  br label %wh.head20
wh.head20:
  %t101 = load i64, ptr %t93
  %t102 = load ptr, ptr %t0
  %t103 = load %"npk.png_chunks.PngHead", ptr %t102
  %t104 = extractvalue %"npk.png_chunks.PngHead" %t103, 4
  %t105 = extractvalue { ptr, i64 } %t104, 1
  %t106 = icmp slt i64 %t101, %t105
  %t107 = zext i1 %t106 to i8
  %t108 = icmp ne i8 %t107, 0
  br i1 %t108, label %wh.body21, label %wh.done22
wh.body21:
  %t109 = load ptr, ptr %t0
  %t110 = load %"npk.png_chunks.PngHead", ptr %t109
  %t111 = extractvalue %"npk.png_chunks.PngHead" %t110, 4
  %t112 = extractvalue { ptr, i64 } %t111, 1
  %t113 = load i64, ptr %t93
  %t114 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t112, i64 %t113)
  %t115 = extractvalue { i64, i1 } %t114, 0
  %t116 = extractvalue { i64, i1 } %t114, 1
  br i1 %t116, label %ovf.trap23, label %ovf.ok24
ovf.trap23:
  call void @npk_chain_reset(i32 199)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok24:
  %t117 = icmp sge i64 %t115, 0
  br i1 %t117, label %dec.nonneg.ok25, label %dec.nonneg.bad26
dec.nonneg.bad26:
  call void @npk_chain_reset(i32 199)
  call void @npk_trap(i32 -4119)
  unreachable
dec.nonneg.ok25:
  %t118 = load i8, ptr %t100
  %t119 = icmp ne i8 %t118, 0
  br i1 %t119, label %dec.cmp27, label %dec.keep28
dec.cmp27:
  %t120 = load i64, ptr %t99
  %t121 = icmp slt i64 %t115, %t120
  br i1 %t121, label %dec.keep28, label %dec.bad29
dec.bad29:
  call void @npk_chain_reset(i32 199)
  call void @npk_trap(i32 -4119)
  unreachable
dec.keep28:
  store i64 %t115, ptr %t99
  store i8 1, ptr %t100
  %t123 = load ptr, ptr %t0
  %t124 = load %"npk.png_chunks.PngHead", ptr %t123
  %t125 = extractvalue %"npk.png_chunks.PngHead" %t124, 4
  %t126 = load i64, ptr %t93
  %t127 = call { %"npk.png_chunks.Chunk", i32 } @"npk.png_chunks.header"({ ptr, i64 } %t125, i64 %t126)
  %t128 = extractvalue { %"npk.png_chunks.Chunk", i32 } %t127, 0
  %t129 = extractvalue { %"npk.png_chunks.Chunk", i32 } %t127, 1
  %t130 = icmp ne i32 %t129, 0
  br i1 %t130, label %relay.err30, label %relay.ok31
relay.err30:
  call void @npk_chain_push(i32 200)
  %t131 = insertvalue { i32 } zeroinitializer, i32 %t129, 0
  ret { i32 } %t131
relay.ok31:
  store %"npk.png_chunks.Chunk" %t128, ptr %t122
  %t132 = load %"npk.png_chunks.Chunk", ptr %t122
  %t133 = extractvalue %"npk.png_chunks.Chunk" %t132, 0
  %t134 = load i32, ptr @"npk.png_chunks.IEND"
  %t135 = icmp eq i32 %t133, %t134
  %t136 = zext i1 %t135 to i8
  %t137 = icmp ne i8 %t136, 0
  br i1 %t137, label %if.then32, label %if.done33
if.then32:
  %t138 = load %"npk.png_chunks.Chunk", ptr %t122
  %t139 = extractvalue %"npk.png_chunks.Chunk" %t138, 2
  %t140 = icmp ne i64 %t139, 0
  %t141 = zext i1 %t140 to i8
  %t142 = icmp ne i8 %t141, 0
  br i1 %t142, label %if.then34, label %if.done35
if.then34:
  call void @npk_chain_reset(i32 201)
  %t143 = insertvalue { i32 } zeroinitializer, i32 185484737, 0
  ret { i32 } %t143
if.done35:
  %t144 = load ptr, ptr %t0
  %t145 = load %"npk.png_chunks.PngHead", ptr %t144
  %t146 = extractvalue %"npk.png_chunks.PngHead" %t145, 4
  %t147 = load %"npk.png_chunks.Chunk", ptr %t122
  %t148 = call { i64, i32 } @"npk.png_chunks.checked_end"({ ptr, i64 } %t146, %"npk.png_chunks.Chunk" %t147)
  %t149 = extractvalue { i64, i32 } %t148, 0
  %t150 = extractvalue { i64, i32 } %t148, 1
  %t151 = icmp ne i32 %t150, 0
  br i1 %t151, label %relay.err36, label %relay.ok37
relay.err36:
  call void @npk_chain_push(i32 202)
  %t152 = insertvalue { i32 } zeroinitializer, i32 %t150, 0
  ret { i32 } %t152
relay.ok37:
  store i64 %t149, ptr %t93
  %t153 = load i64, ptr %t93
  %t154 = load ptr, ptr %t0
  %t155 = load %"npk.png_chunks.PngHead", ptr %t154
  %t156 = extractvalue %"npk.png_chunks.PngHead" %t155, 4
  %t157 = extractvalue { ptr, i64 } %t156, 1
  %t158 = icmp ne i64 %t153, %t157
  %t159 = zext i1 %t158 to i8
  %t160 = icmp ne i8 %t159, 0
  br i1 %t160, label %if.then38, label %if.done39
if.then38:
  %t162 = load ptr, ptr %t0
  %t163 = load %"npk.png_chunks.PngHead", ptr %t162
  %t164 = extractvalue %"npk.png_chunks.PngHead" %t163, 4
  %t165 = extractvalue { ptr, i64 } %t164, 1
  %t166 = load i64, ptr %t93
  %t167 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t165, i64 %t166)
  %t168 = extractvalue { i64, i1 } %t167, 0
  %t169 = extractvalue { i64, i1 } %t167, 1
  br i1 %t169, label %ovf.trap44, label %ovf.ok45
ovf.trap44:
  call void @npk_chain_reset(i32 203)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok45:
  %t170 = icmp sge i64 %t168, 8
  %t171 = zext i1 %t170 to i8
  %t172 = icmp ne i8 %t171, 0
  store i8 0, ptr %t161
  br i1 %t172, label %sc.rhs42, label %sc.done43
sc.rhs42:
  %t173 = load ptr, ptr %t0
  %t174 = load %"npk.png_chunks.PngHead", ptr %t173
  %t175 = extractvalue %"npk.png_chunks.PngHead" %t174, 4
  %t176 = load i64, ptr %t93
  %t177 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t176, i64 4)
  %t178 = extractvalue { i64, i1 } %t177, 0
  %t179 = extractvalue { i64, i1 } %t177, 1
  br i1 %t179, label %ovf.trap46, label %ovf.ok47
ovf.trap46:
  call void @npk_chain_reset(i32 203)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok47:
  %t180 = call { i32, i32 } @"npk.png_chunks.be32"({ ptr, i64 } %t175, i64 %t178)
  %t181 = extractvalue { i32, i32 } %t180, 0
  %t182 = load i32, ptr @"npk.png_chunks.IEND"
  %t183 = icmp eq i32 %t181, %t182
  %t184 = zext i1 %t183 to i8
  %t185 = icmp ne i8 %t184, 0
  %t186 = zext i1 %t185 to i8
  store i8 %t186, ptr %t161
  br label %sc.done43
sc.done43:
  %t187 = load i8, ptr %t161
  %t188 = icmp ne i8 %t187, 0
  br i1 %t188, label %if.then40, label %if.done41
if.then40:
  call void @npk_chain_reset(i32 203)
  %t189 = insertvalue { i32 } zeroinitializer, i32 453023225, 0
  ret { i32 } %t189
if.done41:
  call void @npk_chain_reset(i32 204)
  %t190 = insertvalue { i32 } zeroinitializer, i32 185484737, 0
  ret { i32 } %t190
if.done39:
  ret { i32 } { i32 0 }
if.done33:
  %t191 = load %"npk.png_chunks.Chunk", ptr %t122
  %t192 = extractvalue %"npk.png_chunks.Chunk" %t191, 0
  %t193 = load i32, ptr @"npk.png_chunks.IHDR"
  %t194 = icmp eq i32 %t192, %t193
  %t195 = zext i1 %t194 to i8
  %t196 = icmp ne i8 %t195, 0
  br i1 %t196, label %if.then48, label %if.done49
if.then48:
  call void @npk_chain_reset(i32 205)
  %t197 = insertvalue { i32 } zeroinitializer, i32 453023225, 0
  ret { i32 } %t197
if.done49:
  %t198 = load %"npk.png_chunks.Chunk", ptr %t122
  %t199 = extractvalue %"npk.png_chunks.Chunk" %t198, 0
  %t200 = load i32, ptr @"npk.png_chunks.IDAT"
  %t201 = icmp eq i32 %t199, %t200
  %t202 = zext i1 %t201 to i8
  %t203 = icmp ne i8 %t202, 0
  br i1 %t203, label %if.then50, label %if.done51
if.then50:
  call void @npk_chain_reset(i32 206)
  %t204 = insertvalue { i32 } zeroinitializer, i32 185484737, 0
  ret { i32 } %t204
if.done51:
  %t205 = load ptr, ptr %t0
  %t206 = load %"npk.png_chunks.PngHead", ptr %t205
  %t207 = extractvalue %"npk.png_chunks.PngHead" %t206, 4
  %t208 = load %"npk.png_chunks.Chunk", ptr %t122
  %t209 = call { i32 } @"npk.png_chunks.check_kind"({ ptr, i64 } %t207, %"npk.png_chunks.Chunk" %t208)
  %t210 = extractvalue { i32 } %t209, 0
  %t211 = icmp ne i32 %t210, 0
  br i1 %t211, label %relay.err52, label %relay.ok53
relay.err52:
  call void @npk_chain_push(i32 207)
  %t212 = insertvalue { i32 } zeroinitializer, i32 %t210, 0
  ret { i32 } %t212
relay.ok53:
  %t213 = load %"npk.png_chunks.Chunk", ptr %t122
  %t214 = extractvalue %"npk.png_chunks.Chunk" %t213, 0
  %t215 = load i32, ptr @"npk.png_chunks.tIME"
  %t216 = icmp eq i32 %t214, %t215
  %t217 = zext i1 %t216 to i8
  %t218 = icmp ne i8 %t217, 0
  br i1 %t218, label %if.then54, label %if.else56
if.then54:
  %t220 = load i8, ptr %t98
  %t221 = icmp ne i8 %t220, 0
  store i8 1, ptr %t219
  br i1 %t221, label %sc.done60, label %sc.rhs59
sc.rhs59:
  %t222 = load ptr, ptr %t0
  %t223 = call { i8, i32 } @"npk.png_chunks.early_time"(ptr %t222)
  %t224 = extractvalue { i8, i32 } %t223, 0
  %t225 = icmp ne i8 %t224, 0
  %t226 = zext i1 %t225 to i8
  store i8 %t226, ptr %t219
  br label %sc.done60
sc.done60:
  %t227 = load i8, ptr %t219
  %t228 = icmp ne i8 %t227, 0
  br i1 %t228, label %if.then57, label %if.done58
if.then57:
  call void @npk_chain_reset(i32 208)
  %t229 = insertvalue { i32 } zeroinitializer, i32 453023225, 0
  ret { i32 } %t229
if.done58:
  store i8 1, ptr %t98
  br label %if.done55
if.else56:
  %t231 = load %"npk.png_chunks.Chunk", ptr %t122
  %t232 = extractvalue %"npk.png_chunks.Chunk" %t231, 0
  %t233 = call { i32, i32 } @"npk.png_chunks.slot"(i32 %t232)
  %t234 = extractvalue { i32, i32 } %t233, 0
  %t235 = icmp sge i32 %t234, 0
  %t236 = zext i1 %t235 to i8
  %t237 = icmp ne i8 %t236, 0
  store i8 1, ptr %t230
  br i1 %t237, label %sc.done64, label %sc.rhs63
sc.rhs63:
  %t238 = load %"npk.png_chunks.Chunk", ptr %t122
  %t239 = extractvalue %"npk.png_chunks.Chunk" %t238, 0
  %t240 = load i32, ptr @"npk.png_chunks.sPLT"
  %t241 = icmp eq i32 %t239, %t240
  %t242 = zext i1 %t241 to i8
  %t243 = icmp ne i8 %t242, 0
  %t244 = zext i1 %t243 to i8
  store i8 %t244, ptr %t230
  br label %sc.done64
sc.done64:
  %t245 = load i8, ptr %t230
  %t246 = icmp ne i8 %t245, 0
  br i1 %t246, label %if.then61, label %if.done62
if.then61:
  call void @npk_chain_reset(i32 209)
  %t247 = insertvalue { i32 } zeroinitializer, i32 185484737, 0
  ret { i32 } %t247
if.done62:
  br label %if.done55
if.done55:
  %t248 = load ptr, ptr %t0
  %t249 = load %"npk.png_chunks.PngHead", ptr %t248
  %t250 = extractvalue %"npk.png_chunks.PngHead" %t249, 4
  %t251 = load %"npk.png_chunks.Chunk", ptr %t122
  %t252 = call { i64, i32 } @"npk.png_chunks.checked_end"({ ptr, i64 } %t250, %"npk.png_chunks.Chunk" %t251)
  %t253 = extractvalue { i64, i32 } %t252, 0
  %t254 = extractvalue { i64, i32 } %t252, 1
  %t255 = icmp ne i32 %t254, 0
  br i1 %t255, label %relay.err65, label %relay.ok66
relay.err65:
  call void @npk_chain_push(i32 210)
  %t256 = insertvalue { i32 } zeroinitializer, i32 %t254, 0
  ret { i32 } %t256
relay.ok66:
  store i64 %t253, ptr %t93
  %t257 = load ptr, ptr %t0
  %t258 = load %"npk.png_chunks.Chunk", ptr %t122
  %t259 = call { i32 } @"npk.png_chunks.skipped_shape"(ptr %t257, %"npk.png_chunks.Chunk" %t258)
  %t260 = extractvalue { i32 } %t259, 0
  %t261 = icmp ne i32 %t260, 0
  br i1 %t261, label %relay.err67, label %relay.ok68
relay.err67:
  call void @npk_chain_push(i32 211)
  %t262 = insertvalue { i32 } zeroinitializer, i32 %t260, 0
  ret { i32 } %t262
relay.ok68:
  br label %wh.head20
wh.done22:
  call void @npk_chain_reset(i32 212)
  %t263 = insertvalue { i32 } zeroinitializer, i32 908901305, 0
  ret { i32 } %t263
}

define { i32 } @"npk.prelude.list_push<Fork>"(ptr %a0, %"npk.png_chunks.Fork" %a1) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca ptr
  %t1 = alloca %"npk.png_chunks.Fork"
  store ptr %a0, ptr %t0
  store %"npk.png_chunks.Fork" %a1, ptr %t1
  %t2 = load ptr, ptr %t0
  %t3 = call { i32 } @"npk.prelude.list_reserve<Fork>"(ptr %t2, i64 1)
  %t4 = load ptr, ptr %t0
  %t5 = load %"npk.prelude.List<Fork>", ptr %t4
  %t6 = extractvalue %"npk.prelude.List<Fork>" %t5, 0
  %t7 = load ptr, ptr %t0
  %t8 = load %"npk.prelude.List<Fork>", ptr %t7
  %t9 = extractvalue %"npk.prelude.List<Fork>" %t8, 1
  %t10 = getelementptr %"npk.png_chunks.Fork", ptr %t6, i64 %t9
  %t11 = load %"npk.png_chunks.Fork", ptr %t1
  store %"npk.png_chunks.Fork" %t11, ptr %t10
  %t12 = load ptr, ptr %t0
  %t13 = getelementptr %"npk.prelude.List<Fork>", ptr %t12, i32 0, i32 1
  %t14 = load ptr, ptr %t0
  %t15 = load %"npk.prelude.List<Fork>", ptr %t14
  %t16 = extractvalue %"npk.prelude.List<Fork>" %t15, 1
  %t17 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t16, i64 1)
  %t18 = extractvalue { i64, i1 } %t17, 0
  %t19 = extractvalue { i64, i1 } %t17, 1
  br i1 %t19, label %ovf.trap0, label %ovf.ok1
ovf.trap0:
  call void @npk_chain_reset(i32 213)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok1:
  store i64 %t18, ptr %t13
  %t20 = load i64, ptr %t13
  %t21 = call i8 @"npk.prelude.ListLen"(i64 %t20)
  %t22 = icmp ne i8 %t21, 0
  br i1 %t22, label %limit.ok2, label %limit.bad3
limit.bad3:
  call void @npk_chain_reset(i32 213)
  call void @npk_trap(i32 -4111)
  unreachable
limit.ok2:
  ret { i32 } { i32 0 }
}

define { %"npk.prelude.List<Fork>", i32 } @"npk.prelude.list_init<Fork>"(i64 %a0) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca i64
  %t1 = alloca i64
  %t7 = alloca ptr
  %t24 = alloca %"npk.prelude.List<Fork>"
  %t25 = alloca i8
  store i8 0, ptr %t25
  store i64 %a0, ptr %t0
  %t2 = load i64, ptr %t0
  store i64 %t2, ptr %t1
  %t3 = load i64, ptr %t1
  %t4 = icmp slt i64 %t3, 1
  %t5 = zext i1 %t4 to i8
  %t6 = icmp ne i8 %t5, 0
  br i1 %t6, label %if.then0, label %if.done1
if.then0:
  store i64 1, ptr %t1
  br label %if.done1
if.done1:
  %t8 = load i64, ptr %t1
  %t9 = getelementptr %"npk.png_chunks.Fork", ptr null, i32 1
  %t10 = ptrtoint ptr %t9 to i64
  %t11 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %t8, i64 %t10)
  %t12 = extractvalue { i64, i1 } %t11, 0
  %t13 = extractvalue { i64, i1 } %t11, 1
  br i1 %t13, label %ovf.trap2, label %ovf.ok3
ovf.trap2:
  call void @npk_chain_reset(i32 214)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok3:
  %t14 = call ptr @npk_alloc_managed(i64 %t12)
  store ptr %t14, ptr %t7
  %t15 = load ptr, ptr %t7
  %t16 = insertvalue %"npk.prelude.List<Fork>" zeroinitializer, ptr %t15, 0
  %t17 = call i8 @"npk.prelude.ListLen"(i64 0)
  %t18 = icmp ne i8 %t17, 0
  br i1 %t18, label %limit.ok4, label %limit.bad5
limit.bad5:
  call void @npk_chain_reset(i32 215)
  call void @npk_trap(i32 -4111)
  unreachable
limit.ok4:
  %t19 = insertvalue %"npk.prelude.List<Fork>" %t16, i64 0, 1
  %t20 = load i64, ptr %t1
  %t21 = call i8 @"npk.prelude.ListLen"(i64 %t20)
  %t22 = icmp ne i8 %t21, 0
  br i1 %t22, label %limit.ok6, label %limit.bad7
limit.bad7:
  call void @npk_chain_reset(i32 215)
  call void @npk_trap(i32 -4111)
  unreachable
limit.ok6:
  %t23 = insertvalue %"npk.prelude.List<Fork>" %t19, i64 %t20, 2
  store %"npk.prelude.List<Fork>" %t23, ptr %t24
  store i8 1, ptr %t25
  %t26 = insertvalue { %"npk.prelude.List<Fork>", i32 } zeroinitializer, %"npk.prelude.List<Fork>" %t23, 0
  %t27 = insertvalue { %"npk.prelude.List<Fork>", i32 } %t26, i32 0, 1
  ret { %"npk.prelude.List<Fork>", i32 } %t27
}

define { i32 } @"npk.prelude.list_reserve<Fork>"(ptr %a0, i64 %a1) "split-stack" null_pointer_is_valid {
entry:
  %t0 = alloca ptr
  %t1 = alloca i64
  %t2 = alloca i64
  %t23 = alloca i64
  %t29 = alloca ptr
  %t51 = alloca i64
  %t55 = alloca i64
  %t56 = alloca i8
  %t76 = alloca ptr
  store ptr %a0, ptr %t0
  store i64 %a1, ptr %t1
  %t3 = load ptr, ptr %t0
  %t4 = load %"npk.prelude.List<Fork>", ptr %t3
  %t5 = extractvalue %"npk.prelude.List<Fork>" %t4, 1
  %t6 = load i64, ptr %t1
  %t7 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %t5, i64 %t6)
  %t8 = extractvalue { i64, i1 } %t7, 0
  %t9 = extractvalue { i64, i1 } %t7, 1
  br i1 %t9, label %ovf.trap0, label %ovf.ok1
ovf.trap0:
  call void @npk_chain_reset(i32 216)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok1:
  store i64 %t8, ptr %t2
  %t10 = load i64, ptr %t2
  %t11 = load ptr, ptr %t0
  %t12 = load %"npk.prelude.List<Fork>", ptr %t11
  %t13 = extractvalue %"npk.prelude.List<Fork>" %t12, 2
  %t14 = icmp sle i64 %t10, %t13
  %t15 = zext i1 %t14 to i8
  %t16 = icmp ne i8 %t15, 0
  br i1 %t16, label %if.then2, label %if.done3
if.then2:
  ret { i32 } { i32 0 }
if.done3:
  %t17 = load ptr, ptr %t0
  %t18 = load %"npk.prelude.List<Fork>", ptr %t17
  %t19 = extractvalue %"npk.prelude.List<Fork>" %t18, 2
  %t20 = icmp eq i64 %t19, 0
  %t21 = zext i1 %t20 to i8
  %t22 = icmp ne i8 %t21, 0
  br i1 %t22, label %if.then4, label %if.done5
if.then4:
  %t24 = load i64, ptr %t1
  store i64 %t24, ptr %t23
  %t25 = load i64, ptr %t23
  %t26 = icmp slt i64 %t25, 1
  %t27 = zext i1 %t26 to i8
  %t28 = icmp ne i8 %t27, 0
  br i1 %t28, label %if.then6, label %if.done7
if.then6:
  store i64 1, ptr %t23
  br label %if.done7
if.done7:
  %t30 = load i64, ptr %t23
  %t31 = getelementptr %"npk.png_chunks.Fork", ptr null, i32 1
  %t32 = ptrtoint ptr %t31 to i64
  %t33 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %t30, i64 %t32)
  %t34 = extractvalue { i64, i1 } %t33, 0
  %t35 = extractvalue { i64, i1 } %t33, 1
  br i1 %t35, label %ovf.trap8, label %ovf.ok9
ovf.trap8:
  call void @npk_chain_reset(i32 217)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok9:
  %t36 = call ptr @npk_alloc_managed(i64 %t34)
  store ptr %t36, ptr %t29
  %t37 = load ptr, ptr %t0
  %t38 = getelementptr %"npk.prelude.List<Fork>", ptr %t37, i32 0, i32 0
  %t39 = load ptr, ptr %t29
  store ptr %t39, ptr %t38
  %t40 = load ptr, ptr %t0
  %t41 = getelementptr %"npk.prelude.List<Fork>", ptr %t40, i32 0, i32 2
  %t42 = load i64, ptr %t23
  store i64 %t42, ptr %t41
  %t43 = load i64, ptr %t41
  %t44 = call i8 @"npk.prelude.ListLen"(i64 %t43)
  %t45 = icmp ne i8 %t44, 0
  br i1 %t45, label %limit.ok10, label %limit.bad11
limit.bad11:
  call void @npk_chain_reset(i32 218)
  call void @npk_trap(i32 -4111)
  unreachable
limit.ok10:
  %t46 = load ptr, ptr %t0
  %t47 = getelementptr %"npk.prelude.List<Fork>", ptr %t46, i32 0, i32 1
  store i64 0, ptr %t47
  %t48 = load i64, ptr %t47
  %t49 = call i8 @"npk.prelude.ListLen"(i64 %t48)
  %t50 = icmp ne i8 %t49, 0
  br i1 %t50, label %limit.ok12, label %limit.bad13
limit.bad13:
  call void @npk_chain_reset(i32 219)
  call void @npk_trap(i32 -4111)
  unreachable
limit.ok12:
  ret { i32 } { i32 0 }
if.done5:
  %t52 = load ptr, ptr %t0
  %t53 = load %"npk.prelude.List<Fork>", ptr %t52
  %t54 = extractvalue %"npk.prelude.List<Fork>" %t53, 2
  store i64 %t54, ptr %t51
  store i8 0, ptr %t56
  br label %wh.head14
wh.head14:
  %t57 = load i64, ptr %t51
  %t58 = load i64, ptr %t2
  %t59 = icmp slt i64 %t57, %t58
  %t60 = zext i1 %t59 to i8
  %t61 = icmp ne i8 %t60, 0
  br i1 %t61, label %wh.body15, label %wh.done16
wh.body15:
  %t62 = load i64, ptr %t2
  %t63 = load i64, ptr %t51
  %t64 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %t62, i64 %t63)
  %t65 = extractvalue { i64, i1 } %t64, 0
  %t66 = extractvalue { i64, i1 } %t64, 1
  br i1 %t66, label %ovf.trap17, label %ovf.ok18
ovf.trap17:
  call void @npk_chain_reset(i32 220)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok18:
  %t67 = icmp sge i64 %t65, 0
  br i1 %t67, label %dec.nonneg.ok19, label %dec.nonneg.bad20
dec.nonneg.bad20:
  call void @npk_chain_reset(i32 220)
  call void @npk_trap(i32 -4119)
  unreachable
dec.nonneg.ok19:
  %t68 = load i8, ptr %t56
  %t69 = icmp ne i8 %t68, 0
  br i1 %t69, label %dec.cmp21, label %dec.keep22
dec.cmp21:
  %t70 = load i64, ptr %t55
  %t71 = icmp slt i64 %t65, %t70
  br i1 %t71, label %dec.keep22, label %dec.bad23
dec.bad23:
  call void @npk_chain_reset(i32 220)
  call void @npk_trap(i32 -4119)
  unreachable
dec.keep22:
  store i64 %t65, ptr %t55
  store i8 1, ptr %t56
  %t72 = load i64, ptr %t51
  %t73 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %t72, i64 2)
  %t74 = extractvalue { i64, i1 } %t73, 0
  %t75 = extractvalue { i64, i1 } %t73, 1
  br i1 %t75, label %ovf.trap24, label %ovf.ok25
ovf.trap24:
  call void @npk_chain_reset(i32 220)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok25:
  store i64 %t74, ptr %t51
  br label %wh.head14
wh.done16:
  %t77 = load ptr, ptr %t0
  %t78 = load %"npk.prelude.List<Fork>", ptr %t77
  %t79 = extractvalue %"npk.prelude.List<Fork>" %t78, 0
  %t80 = load i64, ptr %t51
  %t81 = getelementptr %"npk.png_chunks.Fork", ptr null, i32 1
  %t82 = ptrtoint ptr %t81 to i64
  %t83 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %t80, i64 %t82)
  %t84 = extractvalue { i64, i1 } %t83, 0
  %t85 = extractvalue { i64, i1 } %t83, 1
  br i1 %t85, label %ovf.trap26, label %ovf.ok27
ovf.trap26:
  call void @npk_chain_reset(i32 221)
  call void @npk_trap(i32 -4110)
  unreachable
ovf.ok27:
  %t86 = call ptr @npk_ralloc(ptr %t79, i64 %t84)
  store ptr %t86, ptr %t76
  %t87 = load ptr, ptr %t0
  %t88 = getelementptr %"npk.prelude.List<Fork>", ptr %t87, i32 0, i32 0
  %t89 = load ptr, ptr %t76
  store ptr %t89, ptr %t88
  %t90 = load ptr, ptr %t0
  %t91 = getelementptr %"npk.prelude.List<Fork>", ptr %t90, i32 0, i32 2
  %t92 = load i64, ptr %t51
  store i64 %t92, ptr %t91
  %t93 = load i64, ptr %t91
  %t94 = call i8 @"npk.prelude.ListLen"(i64 %t93)
  %t95 = icmp ne i8 %t94, 0
  br i1 %t95, label %limit.ok28, label %limit.bad29
limit.bad29:
  call void @npk_chain_reset(i32 222)
  call void @npk_trap(i32 -4111)
  unreachable
limit.ok28:
  ret { i32 } { i32 0 }
}

define internal void @"npk.drop.3"(ptr %v) "split-stack" null_pointer_is_valid {
entry:
  %cp = getelementptr { ptr, i64, i64 }, ptr %v, i32 0, i32 2
  %cap = load i64, ptr %cp
  %own = icmp ne i64 %cap, 0
  br i1 %own, label %free, label %done
free:
  %bp = getelementptr { ptr, i64, i64 }, ptr %v, i32 0, i32 0
  %b = load ptr, ptr %bp
  call void @npk_dalloc(ptr %b)
  br label %done
done:
  ret void
}
define internal void @"npk.vacant.3"(ptr %v) "split-stack" null_pointer_is_valid {
entry:
  ret void
}
define internal void @"npk.drop.4"(ptr %v) "split-stack" null_pointer_is_valid {
entry:
  %cp = getelementptr { ptr, i64, i64 }, ptr %v, i32 0, i32 2
  %cap = load i64, ptr %cp
  %own = icmp ne i64 %cap, 0
  br i1 %own, label %free, label %done
free:
  %bp = getelementptr { ptr, i64, i64 }, ptr %v, i32 0, i32 0
  %b = load ptr, ptr %bp
  call void @npk_dalloc(ptr %b)
  br label %done
done:
  ret void
}
define internal void @"npk.vacant.4"(ptr %v) "split-stack" null_pointer_is_valid {
entry:
  ret void
}
define internal void @"npk.drop.108"(ptr %v) "split-stack" null_pointer_is_valid {
entry:
  %f0 = getelementptr %"npk.prelude.ByteReader", ptr %v, i32 0, i32 0
  call void @"npk.drop.1651"(ptr %f0)
  ret void
}
define internal void @"npk.vacant.108"(ptr %v) "split-stack" null_pointer_is_valid {
entry:
  %f0 = getelementptr %"npk.prelude.ByteReader", ptr %v, i32 0, i32 0
  call void @"npk.vacant.1651"(ptr %f0)
  ret void
}
define internal void @"npk.drop.110"(ptr %v) "split-stack" null_pointer_is_valid {
entry:
  %f0 = getelementptr %"npk.prelude.ByteWriter", ptr %v, i32 0, i32 0
  call void @"npk.drop.1651"(ptr %f0)
  ret void
}
define internal void @"npk.vacant.110"(ptr %v) "split-stack" null_pointer_is_valid {
entry:
  %f0 = getelementptr %"npk.prelude.ByteWriter", ptr %v, i32 0, i32 0
  call void @"npk.vacant.1651"(ptr %f0)
  ret void
}
define internal void @"npk.drop.1651"(ptr %v) "split-stack" null_pointer_is_valid {
entry:
  %f = load i32, ptr %v
  %dead = icmp slt i32 %f, 0
  br i1 %dead, label %done, label %live
live:
  call void @npk_ofd_close(i32 %f)
  br label %done
done:
  ret void
}
define internal void @"npk.vacant.1651"(ptr %v) "split-stack" null_pointer_is_valid {
entry:
  store i32 -1, ptr %v
  ret void
}
define internal void @"npk.drop.1977"(ptr %v) "split-stack" null_pointer_is_valid {
entry:
  %cp = getelementptr { ptr, i64, i64 }, ptr %v, i32 0, i32 2
  %cap = load i64, ptr %cp
  %own = icmp ne i64 %cap, 0
  br i1 %own, label %free, label %done
free:
  %bp = getelementptr { ptr, i64, i64 }, ptr %v, i32 0, i32 0
  %b = load ptr, ptr %bp
  call void @npk_dalloc(ptr %b)
  br label %done
done:
  ret void
}
define internal void @"npk.vacant.1977"(ptr %v) "split-stack" null_pointer_is_valid {
entry:
  ret void
}
define internal void @"npk.drop.2068"(ptr %v) "split-stack" null_pointer_is_valid {
entry:
  %cp = getelementptr %"npk.prelude.List<Fork>", ptr %v, i32 0, i32 2
  %cap = load i64, ptr %cp
  %own = icmp ne i64 %cap, 0
  br i1 %own, label %walk, label %done
walk:
  %ip = getelementptr %"npk.prelude.List<Fork>", ptr %v, i32 0, i32 0
  %items = load ptr, ptr %ip
  call void @npk_dalloc(ptr %items)
  br label %done
done:
  ret void
}
define internal void @"npk.vacant.2068"(ptr %v) "split-stack" null_pointer_is_valid {
entry:
  ret void
}
define internal void @"npk.drop.1749"(ptr %v) "split-stack" null_pointer_is_valid {
entry:
  %f1 = getelementptr %"npk.prelude.LineBufWriter<ByteWriter>", ptr %v, i32 0, i32 1
  call void @"npk.drop.3"(ptr %f1)
  %f0 = getelementptr %"npk.prelude.LineBufWriter<ByteWriter>", ptr %v, i32 0, i32 0
  call void @"npk.drop.110"(ptr %f0)
  ret void
}
define internal void @"npk.vacant.1749"(ptr %v) "split-stack" null_pointer_is_valid {
entry:
  %f0 = getelementptr %"npk.prelude.LineBufWriter<ByteWriter>", ptr %v, i32 0, i32 0
  call void @"npk.vacant.110"(ptr %f0)
  %f1 = getelementptr %"npk.prelude.LineBufWriter<ByteWriter>", ptr %v, i32 0, i32 1
  call void @"npk.vacant.3"(ptr %f1)
  ret void
}
@.str.0 = private unnamed_addr constant [4 x i8] c"true"
@.str.1 = private unnamed_addr constant [5 x i8] c"false"
@.str.2 = private unnamed_addr constant [3 x i8] c"ERR"
@.str.3 = private unnamed_addr constant [3 x i8] c"ERR"
@.str.4 = private unnamed_addr constant [3 x i8] c"ERR"
@.str.5 = private unnamed_addr constant [3 x i8] c"ERR"
@.str.6 = private unnamed_addr constant [3 x i8] c"ERR"
@.str.7 = private unnamed_addr constant [3 x i8] c"ERR"
@.str.8 = private unnamed_addr constant [3 x i8] c"ERR"
@.str.9 = private unnamed_addr constant [3 x i8] c"ERR"
@.str.10 = private unnamed_addr constant [1 x i8] c"0"
@.str.11 = private unnamed_addr constant [1 x i8] c"1"
@.str.12 = private unnamed_addr constant [1 x i8] c"2"
@.str.13 = private unnamed_addr constant [1 x i8] c"3"
@.str.14 = private unnamed_addr constant [1 x i8] c"4"
@.str.15 = private unnamed_addr constant [1 x i8] c"5"
@.str.16 = private unnamed_addr constant [1 x i8] c"6"
@.str.17 = private unnamed_addr constant [1 x i8] c"7"
@.str.18 = private unnamed_addr constant [1 x i8] c"8"
@.str.19 = private unnamed_addr constant [1 x i8] c"9"
@.str.20 = private unnamed_addr constant [1 x i8] c"0"
@.str.21 = private unnamed_addr constant [0 x i8] c""
@.str.22 = private unnamed_addr constant [0 x i8] c""
@.str.23 = private unnamed_addr constant [0 x i8] c""
@.str.24 = private unnamed_addr constant [1 x i8] c"-"
@.str.25 = private unnamed_addr constant [3 x i8] c"inf"
@.str.26 = private unnamed_addr constant [3 x i8] c"nan"
@.str.27 = private unnamed_addr constant [3 x i8] c"0.0"
@.str.28 = private unnamed_addr constant [0 x i8] c""
@.str.29 = private unnamed_addr constant [0 x i8] c""
@.str.30 = private unnamed_addr constant [2 x i8] c"0."
@.str.31 = private unnamed_addr constant [1 x i8] c"0"
@.str.32 = private unnamed_addr constant [0 x i8] c""
@.str.33 = private unnamed_addr constant [0 x i8] c""
@.str.34 = private unnamed_addr constant [1 x i8] c"."
@.str.35 = private unnamed_addr constant [1 x i8] c"0"
@.str.36 = private unnamed_addr constant [2 x i8] c".0"
@.str.37 = private unnamed_addr constant [0 x i8] c""
@.str.38 = private unnamed_addr constant [0 x i8] c""
@.str.39 = private unnamed_addr constant [1 x i8] c"."
@.str.40 = private unnamed_addr constant [1 x i8] c"e"
@.str.41 = private unnamed_addr constant [1 x i8] c"-"
@.str.42 = private unnamed_addr constant [1 x i8] c"+"
@.str.43 = private unnamed_addr constant [1 x i8] c"0"
@.str.44 = private unnamed_addr constant [0 x i8] c""
@.str.45 = private unnamed_addr constant [0 x i8] c""
@.str.46 = private unnamed_addr constant [1 x i8] c"."
@.str.47 = private unnamed_addr constant [2 x i8] c".."
@.str.48 = private unnamed_addr constant [2 x i8] c".."
@.str.49 = private unnamed_addr constant [1 x i8] c"/"
@.str.50 = private unnamed_addr constant [1 x i8] c"/"
@.str.51 = private unnamed_addr constant [0 x i8] c""
@.str.52 = private unnamed_addr constant [0 x i8] c""
@.str.53 = private unnamed_addr constant [1 x i8] c"0"
@.str.54 = private unnamed_addr constant [0 x i8] c""
@.str.55 = private unnamed_addr constant [1 x i8] c"0"
@.str.56 = private unnamed_addr constant [1 x i8] c"0"
@.str.57 = private unnamed_addr constant [0 x i8] c""
@.str.58 = private unnamed_addr constant [1 x i8] c"-"
@.str.59 = private unnamed_addr constant [1 x i8] c"."
@.str.60 = private unnamed_addr constant [3 x i8] c"ERR"
@.str.61 = private unnamed_addr constant [3 x i8] c"ERR"
@.str.62 = private unnamed_addr constant [3 x i8] c"ERR"
@.str.63 = private unnamed_addr constant [3 x i8] c"ERR"
@.str.64 = private unnamed_addr constant [3 x i8] c"ERR"
@.str.65 = private unnamed_addr constant [0 x i8] c""
@.str.66 = private unnamed_addr constant [1 x i8] c" "
@.str.67 = private unnamed_addr constant [1 x i8] c"/"
@.str.68 = private unnamed_addr constant [3 x i8] c"ERR"
@.str.69 = private unnamed_addr constant [0 x i8] c""
@.str.70 = private unnamed_addr constant [1 x i8] c" "
@.str.71 = private unnamed_addr constant [1 x i8] c"/"
@.str.72 = private unnamed_addr constant [3 x i8] c"ERR"
@.str.73 = private unnamed_addr constant [0 x i8] c""
@.str.74 = private unnamed_addr constant [1 x i8] c" "
@.str.75 = private unnamed_addr constant [1 x i8] c"/"
@.str.76 = private unnamed_addr constant [3 x i8] c"ERR"
@.str.77 = private unnamed_addr constant [0 x i8] c""
@.str.78 = private unnamed_addr constant [1 x i8] c" "
@.str.79 = private unnamed_addr constant [1 x i8] c"/"
@.str.80 = private unnamed_addr constant [1 x i8] c"+"
@.str.81 = private unnamed_addr constant [1 x i8] c"-"
@.str.82 = private unnamed_addr constant [1 x i8] c"i"
@.str.83 = private unnamed_addr constant [1 x i8] c"+"
@.str.84 = private unnamed_addr constant [1 x i8] c"-"
@.str.85 = private unnamed_addr constant [1 x i8] c"i"
@.str.86 = private unnamed_addr constant [3 x i8] c"ERR"
@.str.87 = private unnamed_addr constant [1 x i8] c"+"
@.str.88 = private unnamed_addr constant [1 x i8] c"-"
@.str.89 = private unnamed_addr constant [1 x i8] c"i"
@.str.90 = private unnamed_addr constant [3 x i8] c"ERR"
@.str.91 = private unnamed_addr constant [1 x i8] c"+"
@.str.92 = private unnamed_addr constant [1 x i8] c"-"
@.str.93 = private unnamed_addr constant [1 x i8] c"i"
@.str.94 = private unnamed_addr constant [12 x i8] c"BadSignature"
@.str.95 = private unnamed_addr constant [7 x i8] c"BadIhdr"
@.str.96 = private unnamed_addr constant [9 x i8] c"OverLimit"
@.str.97 = private unnamed_addr constant [11 x i8] c"CrcMismatch"
@.str.98 = private unnamed_addr constant [13 x i8] c"ChunkTooLarge"
@.str.99 = private unnamed_addr constant [10 x i8] c"ChunkOrder"
@.str.100 = private unnamed_addr constant [14 x i8] c"DuplicateChunk"
@.str.101 = private unnamed_addr constant [15 x i8] c"UnknownCritical"
@.str.102 = private unnamed_addr constant [11 x i8] c"MissingPlte"
@.str.103 = private unnamed_addr constant [14 x i8] c"TruncatedInput"
@.str.104 = private unnamed_addr constant [13 x i8] c"OtherPngError"
@.str.105 = private unnamed_addr constant [12 x i8] c"NotAPngError"
@.str.106 = private unnamed_addr constant [1 x i8] c" "
@.str.107 = private unnamed_addr constant [0 x i8] c""
@.str.108 = private unnamed_addr constant [1 x i8] c" "
@.str.109 = private unnamed_addr constant [0 x i8] c""
@.str.110 = private unnamed_addr constant [8 x i8] c"open err"
@.str.111 = private unnamed_addr constant [1 x i8] c"\0A"
@.str.112 = private unnamed_addr constant [8 x i8] c"open ok\0A"
@.str.113 = private unnamed_addr constant [4 x i8] c"ihdr"
@.str.114 = private unnamed_addr constant [0 x i8] c""
@.str.115 = private unnamed_addr constant [0 x i8] c""
@.str.116 = private unnamed_addr constant [0 x i8] c""
@.str.117 = private unnamed_addr constant [0 x i8] c""
@.str.118 = private unnamed_addr constant [1 x i8] c"\0A"
@.str.119 = private unnamed_addr constant [4 x i8] c"plte"
@.str.120 = private unnamed_addr constant [2 x i8] c" :"
@.str.121 = private unnamed_addr constant [1 x i8] c"\0A"
@.str.122 = private unnamed_addr constant [4 x i8] c"trns"
@.str.123 = private unnamed_addr constant [0 x i8] c""
@.str.124 = private unnamed_addr constant [0 x i8] c""
@.str.125 = private unnamed_addr constant [0 x i8] c""
@.str.126 = private unnamed_addr constant [0 x i8] c""
@.str.127 = private unnamed_addr constant [0 x i8] c""
@.str.128 = private unnamed_addr constant [2 x i8] c" :"
@.str.129 = private unnamed_addr constant [1 x i8] c"\0A"
@.str.130 = private unnamed_addr constant [13 x i8] c"idat overrun\0A"
@.str.131 = private unnamed_addr constant [8 x i8] c"idat err"
@.str.132 = private unnamed_addr constant [0 x i8] c""
@.str.133 = private unnamed_addr constant [1 x i8] c"\0A"
@.str.134 = private unnamed_addr constant [14 x i8] c"idat badcount\0A"
@.str.135 = private unnamed_addr constant [15 x i8] c"idat again-err\0A"
@.str.136 = private unnamed_addr constant [15 x i8] c"idat again-err\0A"
@.str.137 = private unnamed_addr constant [19 x i8] c"idat again-nonzero\0A"
@.str.138 = private unnamed_addr constant [7 x i8] c"idat ok"
@.str.139 = private unnamed_addr constant [0 x i8] c""
@.str.140 = private unnamed_addr constant [1 x i8] c"\0A"
@.str.141 = private unnamed_addr constant [9 x i8] c"idatmatch"
@.str.142 = private unnamed_addr constant [1 x i8] c"\0A"
@.str.143 = private unnamed_addr constant [10 x i8] c"finish err"
@.str.144 = private unnamed_addr constant [1 x i8] c"\0A"
@.str.145 = private unnamed_addr constant [10 x i8] c"finish ok\0A"
@.str.146 = private unnamed_addr constant [3 x i8] c"crc"
@.str.147 = private unnamed_addr constant [0 x i8] c""
@.str.148 = private unnamed_addr constant [1 x i8] c"\0A"
@.str.149 = private unnamed_addr constant [5 x i8] c"fsize"
@.str.150 = private unnamed_addr constant [0 x i8] c""
@.str.151 = private unnamed_addr constant [0 x i8] c""
@npk.sitep.1 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.2 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.3 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.4 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.5 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.6 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.7 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.8 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.9 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.10 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.11 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.12 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.13 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.14 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.15 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.16 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.17 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.18 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.19 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.20 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.21 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.22 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.23 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.24 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.25 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.26 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.27 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.28 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.29 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.30 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.31 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.32 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.33 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.34 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.35 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.36 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.37 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.38 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.39 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.40 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.41 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.42 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.43 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.44 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.45 = internal constant [15 x i8] c"seam_chunks.npk"
@npk.sitep.46 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.47 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.48 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.49 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.50 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.51 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.52 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.53 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.54 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.55 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.56 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.57 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.58 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.59 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.60 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.61 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.62 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.63 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.64 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.65 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.66 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.67 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.68 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.69 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.70 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.71 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.72 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.73 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.74 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.75 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.76 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.77 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.78 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.79 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.80 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.81 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.82 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.83 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.84 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.85 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.86 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.87 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.88 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.89 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.90 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.91 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.92 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.93 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.94 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.95 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.96 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.97 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.98 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.99 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.100 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.101 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.102 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.103 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.104 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.105 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.106 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.107 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.108 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.109 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.110 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.111 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.112 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.113 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.114 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.115 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.116 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.117 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.118 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.119 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.120 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.121 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.122 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.123 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.124 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.125 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.126 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.127 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.128 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.129 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.130 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.131 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.132 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.133 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.134 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.135 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.136 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.137 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.138 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.139 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.140 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.141 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.142 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.143 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.144 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.145 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.146 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.147 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.148 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.149 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.150 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.151 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.152 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.153 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.154 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.155 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.156 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.157 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.158 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.159 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.160 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.161 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.162 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.163 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.164 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.165 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.166 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.167 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.168 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.169 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.170 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.171 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.172 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.173 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.174 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.175 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.176 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.177 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.178 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.179 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.180 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.181 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.182 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.183 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.184 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.185 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.186 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.187 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.188 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.189 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.190 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.191 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.192 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.193 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.194 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.195 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.196 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.197 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.198 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.199 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.200 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.201 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.202 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.203 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.204 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.205 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.206 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.207 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.208 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.209 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.210 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.211 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.212 = internal constant [34 x i8] c"../../../src/chunks/png_chunks.npk"
@npk.sitep.213 = internal constant [11 x i8] c"prelude.npk"
@npk.sitep.214 = internal constant [11 x i8] c"prelude.npk"
@npk.sitep.215 = internal constant [11 x i8] c"prelude.npk"
@npk.sitep.216 = internal constant [11 x i8] c"prelude.npk"
@npk.sitep.217 = internal constant [11 x i8] c"prelude.npk"
@npk.sitep.218 = internal constant [11 x i8] c"prelude.npk"
@npk.sitep.219 = internal constant [11 x i8] c"prelude.npk"
@npk.sitep.220 = internal constant [11 x i8] c"prelude.npk"
@npk.sitep.221 = internal constant [11 x i8] c"prelude.npk"
@npk.sitep.222 = internal constant [11 x i8] c"prelude.npk"
@npk.site.lines = internal constant [223 x i32] [i32 0, i32 44, i32 46, i32 48, i32 54, i32 55, i32 56, i32 77, i32 83, i32 84, i32 85, i32 86, i32 87, i32 110, i32 124, i32 136, i32 137, i32 138, i32 139, i32 140, i32 152, i32 153, i32 164, i32 165, i32 167, i32 170, i32 197, i32 198, i32 200, i32 201, i32 209, i32 210, i32 211, i32 218, i32 220, i32 222, i32 227, i32 228, i32 232, i32 235, i32 236, i32 237, i32 243, i32 246, i32 248, i32 249, i32 125, i32 131, i32 132, i32 138, i32 140, i32 141, i32 145, i32 146, i32 151, i32 152, i32 153, i32 154, i32 155, i32 161, i32 162, i32 163, i32 166, i32 167, i32 168, i32 169, i32 170, i32 172, i32 174, i32 175, i32 177, i32 178, i32 180, i32 182, i32 202, i32 208, i32 209, i32 210, i32 211, i32 212, i32 213, i32 226, i32 227, i32 228, i32 229, i32 231, i32 236, i32 237, i32 244, i32 248, i32 250, i32 251, i32 254, i32 256, i32 258, i32 270, i32 277, i32 279, i32 286, i32 287, i32 292, i32 293, i32 295, i32 297, i32 298, i32 299, i32 301, i32 302, i32 303, i32 304, i32 305, i32 321, i32 328, i32 329, i32 333, i32 334, i32 335, i32 337, i32 347, i32 349, i32 353, i32 354, i32 358, i32 359, i32 360, i32 361, i32 365, i32 366, i32 367, i32 369, i32 370, i32 371, i32 373, i32 379, i32 380, i32 384, i32 385, i32 388, i32 391, i32 396, i32 397, i32 398, i32 400, i32 401, i32 406, i32 408, i32 410, i32 411, i32 412, i32 413, i32 422, i32 423, i32 425, i32 426, i32 429, i32 433, i32 434, i32 435, i32 438, i32 439, i32 440, i32 442, i32 444, i32 445, i32 447, i32 449, i32 450, i32 453, i32 462, i32 465, i32 466, i32 467, i32 469, i32 471, i32 472, i32 473, i32 481, i32 482, i32 483, i32 485, i32 491, i32 497, i32 499, i32 502, i32 503, i32 504, i32 505, i32 506, i32 507, i32 510, i32 519, i32 520, i32 521, i32 522, i32 528, i32 530, i32 531, i32 532, i32 535, i32 539, i32 540, i32 542, i32 543, i32 545, i32 546, i32 550, i32 551, i32 552, i32 554, i32 556, i32 557, i32 558, i32 560, i32 2305, i32 2263, i32 2264, i32 2275, i32 2284, i32 2286, i32 2287, i32 2291, i32 2292, i32 2294]
@npk.site.paths = internal constant [223 x { ptr, i64 }] [{ ptr, i64 } { ptr null, i64 0 }, { ptr, i64 } { ptr @npk.sitep.1, i64 15 }, { ptr, i64 } { ptr @npk.sitep.2, i64 15 }, { ptr, i64 } { ptr @npk.sitep.3, i64 15 }, { ptr, i64 } { ptr @npk.sitep.4, i64 15 }, { ptr, i64 } { ptr @npk.sitep.5, i64 15 }, { ptr, i64 } { ptr @npk.sitep.6, i64 15 }, { ptr, i64 } { ptr @npk.sitep.7, i64 15 }, { ptr, i64 } { ptr @npk.sitep.8, i64 15 }, { ptr, i64 } { ptr @npk.sitep.9, i64 15 }, { ptr, i64 } { ptr @npk.sitep.10, i64 15 }, { ptr, i64 } { ptr @npk.sitep.11, i64 15 }, { ptr, i64 } { ptr @npk.sitep.12, i64 15 }, { ptr, i64 } { ptr @npk.sitep.13, i64 15 }, { ptr, i64 } { ptr @npk.sitep.14, i64 15 }, { ptr, i64 } { ptr @npk.sitep.15, i64 15 }, { ptr, i64 } { ptr @npk.sitep.16, i64 15 }, { ptr, i64 } { ptr @npk.sitep.17, i64 15 }, { ptr, i64 } { ptr @npk.sitep.18, i64 15 }, { ptr, i64 } { ptr @npk.sitep.19, i64 15 }, { ptr, i64 } { ptr @npk.sitep.20, i64 15 }, { ptr, i64 } { ptr @npk.sitep.21, i64 15 }, { ptr, i64 } { ptr @npk.sitep.22, i64 15 }, { ptr, i64 } { ptr @npk.sitep.23, i64 15 }, { ptr, i64 } { ptr @npk.sitep.24, i64 15 }, { ptr, i64 } { ptr @npk.sitep.25, i64 15 }, { ptr, i64 } { ptr @npk.sitep.26, i64 15 }, { ptr, i64 } { ptr @npk.sitep.27, i64 15 }, { ptr, i64 } { ptr @npk.sitep.28, i64 15 }, { ptr, i64 } { ptr @npk.sitep.29, i64 15 }, { ptr, i64 } { ptr @npk.sitep.30, i64 15 }, { ptr, i64 } { ptr @npk.sitep.31, i64 15 }, { ptr, i64 } { ptr @npk.sitep.32, i64 15 }, { ptr, i64 } { ptr @npk.sitep.33, i64 15 }, { ptr, i64 } { ptr @npk.sitep.34, i64 15 }, { ptr, i64 } { ptr @npk.sitep.35, i64 15 }, { ptr, i64 } { ptr @npk.sitep.36, i64 15 }, { ptr, i64 } { ptr @npk.sitep.37, i64 15 }, { ptr, i64 } { ptr @npk.sitep.38, i64 15 }, { ptr, i64 } { ptr @npk.sitep.39, i64 15 }, { ptr, i64 } { ptr @npk.sitep.40, i64 15 }, { ptr, i64 } { ptr @npk.sitep.41, i64 15 }, { ptr, i64 } { ptr @npk.sitep.42, i64 15 }, { ptr, i64 } { ptr @npk.sitep.43, i64 15 }, { ptr, i64 } { ptr @npk.sitep.44, i64 15 }, { ptr, i64 } { ptr @npk.sitep.45, i64 15 }, { ptr, i64 } { ptr @npk.sitep.46, i64 34 }, { ptr, i64 } { ptr @npk.sitep.47, i64 34 }, { ptr, i64 } { ptr @npk.sitep.48, i64 34 }, { ptr, i64 } { ptr @npk.sitep.49, i64 34 }, { ptr, i64 } { ptr @npk.sitep.50, i64 34 }, { ptr, i64 } { ptr @npk.sitep.51, i64 34 }, { ptr, i64 } { ptr @npk.sitep.52, i64 34 }, { ptr, i64 } { ptr @npk.sitep.53, i64 34 }, { ptr, i64 } { ptr @npk.sitep.54, i64 34 }, { ptr, i64 } { ptr @npk.sitep.55, i64 34 }, { ptr, i64 } { ptr @npk.sitep.56, i64 34 }, { ptr, i64 } { ptr @npk.sitep.57, i64 34 }, { ptr, i64 } { ptr @npk.sitep.58, i64 34 }, { ptr, i64 } { ptr @npk.sitep.59, i64 34 }, { ptr, i64 } { ptr @npk.sitep.60, i64 34 }, { ptr, i64 } { ptr @npk.sitep.61, i64 34 }, { ptr, i64 } { ptr @npk.sitep.62, i64 34 }, { ptr, i64 } { ptr @npk.sitep.63, i64 34 }, { ptr, i64 } { ptr @npk.sitep.64, i64 34 }, { ptr, i64 } { ptr @npk.sitep.65, i64 34 }, { ptr, i64 } { ptr @npk.sitep.66, i64 34 }, { ptr, i64 } { ptr @npk.sitep.67, i64 34 }, { ptr, i64 } { ptr @npk.sitep.68, i64 34 }, { ptr, i64 } { ptr @npk.sitep.69, i64 34 }, { ptr, i64 } { ptr @npk.sitep.70, i64 34 }, { ptr, i64 } { ptr @npk.sitep.71, i64 34 }, { ptr, i64 } { ptr @npk.sitep.72, i64 34 }, { ptr, i64 } { ptr @npk.sitep.73, i64 34 }, { ptr, i64 } { ptr @npk.sitep.74, i64 34 }, { ptr, i64 } { ptr @npk.sitep.75, i64 34 }, { ptr, i64 } { ptr @npk.sitep.76, i64 34 }, { ptr, i64 } { ptr @npk.sitep.77, i64 34 }, { ptr, i64 } { ptr @npk.sitep.78, i64 34 }, { ptr, i64 } { ptr @npk.sitep.79, i64 34 }, { ptr, i64 } { ptr @npk.sitep.80, i64 34 }, { ptr, i64 } { ptr @npk.sitep.81, i64 34 }, { ptr, i64 } { ptr @npk.sitep.82, i64 34 }, { ptr, i64 } { ptr @npk.sitep.83, i64 34 }, { ptr, i64 } { ptr @npk.sitep.84, i64 34 }, { ptr, i64 } { ptr @npk.sitep.85, i64 34 }, { ptr, i64 } { ptr @npk.sitep.86, i64 34 }, { ptr, i64 } { ptr @npk.sitep.87, i64 34 }, { ptr, i64 } { ptr @npk.sitep.88, i64 34 }, { ptr, i64 } { ptr @npk.sitep.89, i64 34 }, { ptr, i64 } { ptr @npk.sitep.90, i64 34 }, { ptr, i64 } { ptr @npk.sitep.91, i64 34 }, { ptr, i64 } { ptr @npk.sitep.92, i64 34 }, { ptr, i64 } { ptr @npk.sitep.93, i64 34 }, { ptr, i64 } { ptr @npk.sitep.94, i64 34 }, { ptr, i64 } { ptr @npk.sitep.95, i64 34 }, { ptr, i64 } { ptr @npk.sitep.96, i64 34 }, { ptr, i64 } { ptr @npk.sitep.97, i64 34 }, { ptr, i64 } { ptr @npk.sitep.98, i64 34 }, { ptr, i64 } { ptr @npk.sitep.99, i64 34 }, { ptr, i64 } { ptr @npk.sitep.100, i64 34 }, { ptr, i64 } { ptr @npk.sitep.101, i64 34 }, { ptr, i64 } { ptr @npk.sitep.102, i64 34 }, { ptr, i64 } { ptr @npk.sitep.103, i64 34 }, { ptr, i64 } { ptr @npk.sitep.104, i64 34 }, { ptr, i64 } { ptr @npk.sitep.105, i64 34 }, { ptr, i64 } { ptr @npk.sitep.106, i64 34 }, { ptr, i64 } { ptr @npk.sitep.107, i64 34 }, { ptr, i64 } { ptr @npk.sitep.108, i64 34 }, { ptr, i64 } { ptr @npk.sitep.109, i64 34 }, { ptr, i64 } { ptr @npk.sitep.110, i64 34 }, { ptr, i64 } { ptr @npk.sitep.111, i64 34 }, { ptr, i64 } { ptr @npk.sitep.112, i64 34 }, { ptr, i64 } { ptr @npk.sitep.113, i64 34 }, { ptr, i64 } { ptr @npk.sitep.114, i64 34 }, { ptr, i64 } { ptr @npk.sitep.115, i64 34 }, { ptr, i64 } { ptr @npk.sitep.116, i64 34 }, { ptr, i64 } { ptr @npk.sitep.117, i64 34 }, { ptr, i64 } { ptr @npk.sitep.118, i64 34 }, { ptr, i64 } { ptr @npk.sitep.119, i64 34 }, { ptr, i64 } { ptr @npk.sitep.120, i64 34 }, { ptr, i64 } { ptr @npk.sitep.121, i64 34 }, { ptr, i64 } { ptr @npk.sitep.122, i64 34 }, { ptr, i64 } { ptr @npk.sitep.123, i64 34 }, { ptr, i64 } { ptr @npk.sitep.124, i64 34 }, { ptr, i64 } { ptr @npk.sitep.125, i64 34 }, { ptr, i64 } { ptr @npk.sitep.126, i64 34 }, { ptr, i64 } { ptr @npk.sitep.127, i64 34 }, { ptr, i64 } { ptr @npk.sitep.128, i64 34 }, { ptr, i64 } { ptr @npk.sitep.129, i64 34 }, { ptr, i64 } { ptr @npk.sitep.130, i64 34 }, { ptr, i64 } { ptr @npk.sitep.131, i64 34 }, { ptr, i64 } { ptr @npk.sitep.132, i64 34 }, { ptr, i64 } { ptr @npk.sitep.133, i64 34 }, { ptr, i64 } { ptr @npk.sitep.134, i64 34 }, { ptr, i64 } { ptr @npk.sitep.135, i64 34 }, { ptr, i64 } { ptr @npk.sitep.136, i64 34 }, { ptr, i64 } { ptr @npk.sitep.137, i64 34 }, { ptr, i64 } { ptr @npk.sitep.138, i64 34 }, { ptr, i64 } { ptr @npk.sitep.139, i64 34 }, { ptr, i64 } { ptr @npk.sitep.140, i64 34 }, { ptr, i64 } { ptr @npk.sitep.141, i64 34 }, { ptr, i64 } { ptr @npk.sitep.142, i64 34 }, { ptr, i64 } { ptr @npk.sitep.143, i64 34 }, { ptr, i64 } { ptr @npk.sitep.144, i64 34 }, { ptr, i64 } { ptr @npk.sitep.145, i64 34 }, { ptr, i64 } { ptr @npk.sitep.146, i64 34 }, { ptr, i64 } { ptr @npk.sitep.147, i64 34 }, { ptr, i64 } { ptr @npk.sitep.148, i64 34 }, { ptr, i64 } { ptr @npk.sitep.149, i64 34 }, { ptr, i64 } { ptr @npk.sitep.150, i64 34 }, { ptr, i64 } { ptr @npk.sitep.151, i64 34 }, { ptr, i64 } { ptr @npk.sitep.152, i64 34 }, { ptr, i64 } { ptr @npk.sitep.153, i64 34 }, { ptr, i64 } { ptr @npk.sitep.154, i64 34 }, { ptr, i64 } { ptr @npk.sitep.155, i64 34 }, { ptr, i64 } { ptr @npk.sitep.156, i64 34 }, { ptr, i64 } { ptr @npk.sitep.157, i64 34 }, { ptr, i64 } { ptr @npk.sitep.158, i64 34 }, { ptr, i64 } { ptr @npk.sitep.159, i64 34 }, { ptr, i64 } { ptr @npk.sitep.160, i64 34 }, { ptr, i64 } { ptr @npk.sitep.161, i64 34 }, { ptr, i64 } { ptr @npk.sitep.162, i64 34 }, { ptr, i64 } { ptr @npk.sitep.163, i64 34 }, { ptr, i64 } { ptr @npk.sitep.164, i64 34 }, { ptr, i64 } { ptr @npk.sitep.165, i64 34 }, { ptr, i64 } { ptr @npk.sitep.166, i64 34 }, { ptr, i64 } { ptr @npk.sitep.167, i64 34 }, { ptr, i64 } { ptr @npk.sitep.168, i64 34 }, { ptr, i64 } { ptr @npk.sitep.169, i64 34 }, { ptr, i64 } { ptr @npk.sitep.170, i64 34 }, { ptr, i64 } { ptr @npk.sitep.171, i64 34 }, { ptr, i64 } { ptr @npk.sitep.172, i64 34 }, { ptr, i64 } { ptr @npk.sitep.173, i64 34 }, { ptr, i64 } { ptr @npk.sitep.174, i64 34 }, { ptr, i64 } { ptr @npk.sitep.175, i64 34 }, { ptr, i64 } { ptr @npk.sitep.176, i64 34 }, { ptr, i64 } { ptr @npk.sitep.177, i64 34 }, { ptr, i64 } { ptr @npk.sitep.178, i64 34 }, { ptr, i64 } { ptr @npk.sitep.179, i64 34 }, { ptr, i64 } { ptr @npk.sitep.180, i64 34 }, { ptr, i64 } { ptr @npk.sitep.181, i64 34 }, { ptr, i64 } { ptr @npk.sitep.182, i64 34 }, { ptr, i64 } { ptr @npk.sitep.183, i64 34 }, { ptr, i64 } { ptr @npk.sitep.184, i64 34 }, { ptr, i64 } { ptr @npk.sitep.185, i64 34 }, { ptr, i64 } { ptr @npk.sitep.186, i64 34 }, { ptr, i64 } { ptr @npk.sitep.187, i64 34 }, { ptr, i64 } { ptr @npk.sitep.188, i64 34 }, { ptr, i64 } { ptr @npk.sitep.189, i64 34 }, { ptr, i64 } { ptr @npk.sitep.190, i64 34 }, { ptr, i64 } { ptr @npk.sitep.191, i64 34 }, { ptr, i64 } { ptr @npk.sitep.192, i64 34 }, { ptr, i64 } { ptr @npk.sitep.193, i64 34 }, { ptr, i64 } { ptr @npk.sitep.194, i64 34 }, { ptr, i64 } { ptr @npk.sitep.195, i64 34 }, { ptr, i64 } { ptr @npk.sitep.196, i64 34 }, { ptr, i64 } { ptr @npk.sitep.197, i64 34 }, { ptr, i64 } { ptr @npk.sitep.198, i64 34 }, { ptr, i64 } { ptr @npk.sitep.199, i64 34 }, { ptr, i64 } { ptr @npk.sitep.200, i64 34 }, { ptr, i64 } { ptr @npk.sitep.201, i64 34 }, { ptr, i64 } { ptr @npk.sitep.202, i64 34 }, { ptr, i64 } { ptr @npk.sitep.203, i64 34 }, { ptr, i64 } { ptr @npk.sitep.204, i64 34 }, { ptr, i64 } { ptr @npk.sitep.205, i64 34 }, { ptr, i64 } { ptr @npk.sitep.206, i64 34 }, { ptr, i64 } { ptr @npk.sitep.207, i64 34 }, { ptr, i64 } { ptr @npk.sitep.208, i64 34 }, { ptr, i64 } { ptr @npk.sitep.209, i64 34 }, { ptr, i64 } { ptr @npk.sitep.210, i64 34 }, { ptr, i64 } { ptr @npk.sitep.211, i64 34 }, { ptr, i64 } { ptr @npk.sitep.212, i64 34 }, { ptr, i64 } { ptr @npk.sitep.213, i64 11 }, { ptr, i64 } { ptr @npk.sitep.214, i64 11 }, { ptr, i64 } { ptr @npk.sitep.215, i64 11 }, { ptr, i64 } { ptr @npk.sitep.216, i64 11 }, { ptr, i64 } { ptr @npk.sitep.217, i64 11 }, { ptr, i64 } { ptr @npk.sitep.218, i64 11 }, { ptr, i64 } { ptr @npk.sitep.219, i64 11 }, { ptr, i64 } { ptr @npk.sitep.220, i64 11 }, { ptr, i64 } { ptr @npk.sitep.221, i64 11 }, { ptr, i64 } { ptr @npk.sitep.222, i64 11 }]
define internal i32 @npk_site_line(i32 %i) "split-stack" null_pointer_is_valid {
entry:
  %ok = icmp ult i32 %i, 223
  br i1 %ok, label %in, label %out
in:
  %p = getelementptr [223 x i32], ptr @npk.site.lines, i32 0, i32 %i
  %v = load i32, ptr %p
  ret i32 %v
out:
  ret i32 0
}

define internal { ptr, i64, i64 } @npk_site_path(i32 %i) "split-stack" null_pointer_is_valid {
entry:
  %ok = icmp ult i32 %i, 223
  br i1 %ok, label %in, label %out
in:
  %p = getelementptr [223 x { ptr, i64 }], ptr @npk.site.paths, i32 0, i32 %i
  %hp = getelementptr { ptr, i64 }, ptr %p, i32 0, i32 0
  %hv = load ptr, ptr %hp
  %lp = getelementptr { ptr, i64 }, ptr %p, i32 0, i32 1
  %lv = load i64, ptr %lp
  %r0 = insertvalue { ptr, i64, i64 } zeroinitializer, ptr %hv, 0
  %r1 = insertvalue { ptr, i64, i64 } %r0, i64 %lv, 1
  %r2 = insertvalue { ptr, i64, i64 } %r1, i64 0, 2
  ret { ptr, i64, i64 } %r2
out:
  ret { ptr, i64, i64 } zeroinitializer
}

