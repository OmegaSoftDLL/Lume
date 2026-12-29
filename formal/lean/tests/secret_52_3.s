mk:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
.Ltail_mk:
    movq %rdi, -8(%rbp)
.Lloop_mk:
    movq $17, %rdi
    call buf_new
    movq %rax, -16(%rbp)
    movq -16(%rbp), %rdi
    movq $1, %rsi
    movq $15, %rdx
    movq %rsi, %rax
    testb $1, %al
    jz .Lb3
    sarq $1, %rax
    js .Lb3
    testq %rdi, %rdi
    jz .Lb3
    testq $7, %rdi
    jnz .Lb3
    cmpb $15, (%rdi)
    jne .Lb3
    movq (%rdi), %rcx
    shrq $8, %rcx
    cmpq %rcx, %rax
    jge .Lb3
    movq %rdx, %r11
    sarq $1, %r11
    jnc .Lb3
    testq %r11, %r11
    js .Lb3
    cmpq $255, %r11
    jg .Lb3
    movq %rax, %rcx
    movq %r11, %rax
    movb %al, 8(%rdi,%rcx)
    movq %rdi, %rax
    jmp .Lc3
.Lb3:
    call buf_set
.Lc3:
    movq %rax, -24(%rbp)
    movq -8(%rbp), %rdi
    movq -24(%rbp), %rsi
    call __lume_signal_set
    movq %rax, -32(%rbp)
    movq -16(%rbp), %rax
    movq %rbp, %rsp
    popq %rbp
    ret
use_secret:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_use_secret:
    movq %rdi, -8(%rbp)
.Lloop_use_secret:
    movq -8(%rbp), %rdi
    call mk
    movq %rax, -16(%rbp)
    movq -16(%rbp), %rdi
    movq $1, %rsi
    movq %rsi, %rax
    testb $1, %al
    jz .Lb4
    sarq $1, %rax
    js .Lb4
    testq %rdi, %rdi
    jz .Lb4
    testq $7, %rdi
    jnz .Lb4
    cmpb $15, (%rdi)
    jne .Lb4
    movq (%rdi), %rcx
    shrq $8, %rcx
    cmpq %rcx, %rax
    jge .Lb4
    movzbq 8(%rdi,%rax), %rax
    leaq 1(%rax,%rax), %rax
    jmp .Lc4
.Lb4:
    call buf_get
.Lc4:
    movq %rbp, %rsp
    popq %rbp
    ret
mk_ok:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
.Ltail_mk_ok:
    movq %rdi, -8(%rbp)
.Lloop_mk_ok:
    movq $17, %rdi
    call buf_new
    movq %rax, -16(%rbp)
    movq -16(%rbp), %rdi
    movq $1, %rsi
    movq $15, %rdx
    movq %rsi, %rax
    testb $1, %al
    jz .Lb5
    sarq $1, %rax
    js .Lb5
    testq %rdi, %rdi
    jz .Lb5
    testq $7, %rdi
    jnz .Lb5
    cmpb $15, (%rdi)
    jne .Lb5
    movq (%rdi), %rcx
    shrq $8, %rcx
    cmpq %rcx, %rax
    jge .Lb5
    movq %rdx, %r11
    sarq $1, %r11
    jnc .Lb5
    testq %r11, %r11
    js .Lb5
    cmpq $255, %r11
    jg .Lb5
    movq %rax, %rcx
    movq %r11, %rax
    movb %al, 8(%rdi,%rcx)
    movq %rdi, %rax
    jmp .Lc5
.Lb5:
    call buf_set
.Lc5:
    movq %rax, -24(%rbp)
    movq -16(%rbp), %rax
    movq %rbp, %rsp
    popq %rbp
    ret
use_ok:
    pushq %rbp
    movq %rsp, %rbp
    subq $48, %rsp
.Ltail_use_ok:
    movq %rdi, -8(%rbp)
.Lloop_use_ok:
    movq $17, %rdi
    call buf_new
    movq %rax, -16(%rbp)
    movq -16(%rbp), %rdi
    movq $1, %rsi
    movq $15, %rdx
    movq %rsi, %rax
    testb $1, %al
    jz .Lb6
    sarq $1, %rax
    js .Lb6
    testq %rdi, %rdi
    jz .Lb6
    testq $7, %rdi
    jnz .Lb6
    cmpb $15, (%rdi)
    jne .Lb6
    movq (%rdi), %rcx
    shrq $8, %rcx
    cmpq %rcx, %rax
    jge .Lb6
    movq %rdx, %r11
    sarq $1, %r11
    jnc .Lb6
    testq %r11, %r11
    js .Lb6
    cmpq $255, %r11
    jg .Lb6
    movq %rax, %rcx
    movq %r11, %rax
    movb %al, 8(%rdi,%rcx)
    movq %rdi, %rax
    jmp .Lc6
.Lb6:
    call buf_set
.Lc6:
    movq %rax, -24(%rbp)
    movq -16(%rbp), %rax
    movq %rax, -32(%rbp)
    movq -32(%rbp), %rdi
    movq $1, %rsi
    movq %rsi, %rax
    testb $1, %al
    jz .Lb7
    sarq $1, %rax
    js .Lb7
    testq %rdi, %rdi
    jz .Lb7
    testq $7, %rdi
    jnz .Lb7
    cmpb $15, (%rdi)
    jne .Lb7
    movq (%rdi), %rcx
    shrq $8, %rcx
    cmpq %rcx, %rax
    jge .Lb7
    movzbq 8(%rdi,%rax), %rax
    leaq 1(%rax,%rax), %rax
    jmp .Lc7
.Lb7:
    call buf_get
.Lc7:
    movq %rax, -40(%rbp)
    movq -32(%rbp), %rdi
    call __lume_wipe_val
    movq %rax, -48(%rbp)
    movq -40(%rbp), %rax
    movq %rbp, %rsp
    popq %rbp
    ret
cmpvg:
    ret
    .section .bss
    .lcomm __gc_bss_lo, 8
    .lcomm __rt_srt, 8
    .lcomm __gc_mk, 8
    .lcomm .Lrt_pbuf, 32
    .lcomm .Lrt_krn_slots, 8192
    .lcomm .Lrt_spawn_nowait, 8
    .lcomm .Lrt_stk_orig, 16
    .lcomm .Lrt_heap_cur, 8
    .lcomm .Lrt_heap_end, 8
    .lcomm .Lrt_heap_lo, 8
    .lcomm .Lrt_set_half, 8
    .lcomm .Lrt_set_at, 8
    .lcomm __rt_weaks, 8
    .lcomm .Lrt_heap_used, 8
    .lcomm .Lrt_heap_base, 8
    .lcomm .Lrt_heap_allocs, 8
    .lcomm .Lrt_heap_peak, 8
    .lcomm .Lrt_heap_cap, 8
    .lcomm .Lrt_brk_end, 8
    .lcomm .Lrt_ar_floor, 8
    .lcomm .Lrt_heap_arena_used, 8
    .lcomm .Lrt_emit_buf, 8
    .lcomm .Lrt_emit_len, 8
    .lcomm .Lrt_emit_cap, 8
    .lcomm .Lrt_os_argc, 8
    .lcomm .Lrt_os_argv, 8
    .lcomm .Lrt_envp_ovr, 8
    .lcomm .Lrt_ose_unset, 8
    .lcomm __rt_sb0, 8
    .lcomm __rt_sb1, 8
    .lcomm __rt_sb2, 8
    .lcomm .Lrt_ar_table, 96
    .lcomm __rt_x, 256
    .lcomm __rt_try_x, 136
    .lcomm __rt_x_txt, 64
    .lcomm __gc_map, 16
    .lcomm __rt_vs_n, 8
    .lcomm __rl_dsi, 16
    .lcomm __rt_fntab, 8
    .lcomm __rt_fntd, 8
    .lcomm __rtc_scratch, 4096
    .lcomm __rtd_tab, 7952
    .lcomm __rt_cap_buf, 8
    .lcomm __rt_gtab, 8
    .lcomm __rt_try_msg, 8
    .lcomm __rt_co_base, 8
    .lcomm __rt_co_val, 8
    .lcomm __rt_co_root, 8
    .lcomm __rt_co_k, 8
    .lcomm __rt_co_st, 8
    .lcomm __rt_cu, 8
    .lcomm __rt_cu_uh, 8
    .lcomm __rt_cu_go, 8
    .lcomm __rt_cu_n, 8
    .lcomm __rt_try_cu, 136
    .lcomm __rt_co_regs, 40
    .lcomm __rt_shr, 8
    .lcomm __rt_try_ra, 128
    .lcomm __rt_try_co, 136
    .lcomm __gc_rgn, 8
    .lcomm __gr_keep, 8
    .lcomm __gr_regs, 40
    .lcomm __gc_bss_hi, 8
    .lcomm __rt_in_sig, 8
    .lcomm __rt_sig_msg, 8
    .lcomm __rt_wipe_lo, 8
    .lcomm __rt_wipe_on, 8
    .lcomm __rt_secs, 8
    .lcomm __rt_sec_live, 8
    .lcomm __rt_sec_seq, 8
    .lcomm __rt_try_sq, 136
    .lcomm __gc_ms_end, 8
    .lcomm __gc_ms_ovf, 8
    .lcomm __gc_stp, 8
    .lcomm __gc_ph, 8
    .lcomm __gc_swi, 8
    .lcomm __gc_swe, 8
    .lcomm __gc_swu, 8
    .lcomm __gc_u0, 8
    .lcomm __gc_lim0, 8
    .lcomm __gc_inc, 8
    .lcomm __gc_pms, 8
    .lcomm __gc_wk, 8
    .lcomm __gc_wleft, 8
    .lcomm __gc_nolim, 8
    .lcomm __gc_t0, 8
    .lcomm __gc_ts, 16
    .lcomm __gc_pmax, 8
    .lcomm __gc_pall, 8
    .lcomm __gc_pn, 8
    .lcomm __gc_mbase, 8
    .lcomm __gc_mtop, 8
    .lcomm __gc_wlk, 8
    .lcomm __gc_must, 8
    .lcomm __gc_ms_fb, 65536
    .lcomm __rt_try_n, 8
    .lcomm __rt_cr_fd, 8
    .lcomm __rt_cr_q, 8
    .lcomm __rt_try_stk, 384
    .lcomm __rt_try_regs, 680
    .lcomm __rt_cap_on, 8
    .lcomm __rt_cap_len, 8
    .lcomm __rt_cap_cap, 8
    .lcomm __rt_gcap, 8
    .lcomm __gc_lo, 8
    .lcomm __gc_rsv, 8
    .lcomm __gc_span, 8
    .lcomm __gc_nchunks, 8
    .lcomm __gc_nfree, 8
    .lcomm __gc_rfree, 8
    .lcomm __gc_limit, 8
    .lcomm __gc_step, 8
    .lcomm __gc_cursor, 8
    .lcomm __gc_off, 8
    .lcomm __gc_stress, 8
    .lcomm __gc_st_ctr, 8
    .lcomm __gc_poison, 8
    .lcomm __gc_count, 8
    .lcomm __gc_stack_top, 8
    .lcomm __gc_ms_base, 8
    .lcomm __gc_ms_size, 8
    .lcomm __gc_ncolor, 8
    .lcomm .Lrt_shmem, 40
    .lcomm __gc_verify, 8
    .lcomm __gc_run, 8
    .lcomm __gc_kind, 8
    .lcomm __gc_acc, 8
    .lcomm __gr_ids, 8
    .lcomm __gr_wa, 48
    .lcomm __gc_cls2, 4128
    .lcomm __gc_retry, 8
    .lcomm __gc_tab, 8
    .lcomm __gc_tabcap, 8
    .lcomm __gc_arena_mapped, 8
    .lcomm __gc_ar_cur, 8
    .lcomm __gc_az_cur, 8
    .lcomm __rt_az_cold, 8
    .lcomm __rt_az, 256
    .lcomm __rt_az_tag, 128
    .lcomm __rt_az_win, 128
    .lcomm __rt_lz_tab, 4096
    .lcomm __rt_dir_end, 8
    .lcomm __rt_ss, 24
    .lcomm __rt_sa, 32
    .lcomm __rt_stop_sig, 8
    .lcomm __rt_altstack, 32768
    .lcomm __gc_cls, 4128
    .lcomm __gc_map_s, 32488
    .lcomm __gc_map_a, 32488
    .lcomm __gc_tab0, 32768
    .lcomm __rt_sha_w, 256
    .lcomm __rt_cc, 448
    .lcomm __rt_xc, 8
    .lcomm __rt_xs, 160
    .lcomm __rt_shk, 256
    .lcomm __rt_ae, 1280
    .lcomm __rt_gh, 256
    .lcomm __rt_py, 200
    .lcomm __rt_b2h, 64
    .lcomm __rt_b2v, 128
    .lcomm __rt_b2blk, 128
    .lcomm __rt_ar_r, 1024
    .lcomm __rt_ar_z, 1024
    .lcomm __rt_ar_p, 128
    .lcomm __rt_ar_inp, 1024
    .lcomm __rt_ar_addr, 1024
    .lcomm __rt_ar_zero, 1024
    .lcomm __rt_ar_h0, 72
    .lcomm __rt_hp_tmp, 1032
    .lcomm __rt_hp_v, 64
    .lcomm __rt_hp_v2, 64
    .lcomm __rt_ar_tag, 1024
    .lcomm __rt_wv, 368
    .lcomm __rt_wn, 1024
    .section .rodata
    .balign 8
__rt_false:
    .quad 259
    .quad 0
__rt_true:
    .quad 259
    .quad 1
__rt_opaque:
    .asciz "<opaque>"
__rt_pk_msg:
    .asciz "lume: a value of the operating system, or one counted by rc or arc, cannot go to another process\n"
__rt_pstr_msg:
    .asciz "lume: type error [T0604]: operator '+' joins two strs or adds two numbers; nothing converts implicitly (fix-it: str(x) turns a value into a str)\n"
__rt_dscale_msg:
    .asciz "lume: decimal: a scale above 70 cannot be written\n"
__rt_fbad_msg:
    .asciz "lume: type error: f64 needs an int, an f64, a decimal or a number written as text\n"
__rt_fint_msg:
    .asciz "lume: f64_int: the value is NaN, infinite or outside the int range\n"
__rt_fdig_msg:
    .asciz "lume: f64_str: the number of decimals must be 0..17\n"
__rt_mont_msg:
    .asciz "lume: runtime error: crypto_mont_mul: out, a, b and m are buffers of limbs of 8 bytes, out another one with 2 limbs more than m\n"
__rt_crbuf_msg:
    .asciz "lume: crypto: the state or output must be a byte buffer (buf_new) of the right size\n"
__rt_crrange_msg:
    .asciz "lume: crypto: the block range is outside the data or not a multiple of the block size\n"
__rt_crout_msg:
    .asciz "lume: crypto_chacha20_xor: the output buffer is shorter than the data\n"
__rt_crsize_msg:
    .asciz "lume: crypto: a key must have 32 bytes and a ChaCha20 nonce 12\n"
__rt_nbuf_msg:
    .asciz "lume: type error: this needs a byte buffer (buf_new)\n"
__rt_boob_msg:
    .asciz "lume: byte buffer index or range out of bounds\n"
__rt_bbyte_msg:
    .asciz "lume: buf_set needs a byte, 0 to 255\n"
__rt_bsize_msg:
    .asciz "lume: buf_new needs a length from 0 to 2^40\n"
__rt_bshare_msg:
    .asciz "lume: buf_shared could not map shared memory (out of shared-memory slots -- up to 1024 per process -- or out of memory)\n"
__rt_dzero_msg:
    .asciz "lume: division by zero\n"
__rt_shc_msg:
    .asciz "lume: shift count outside 0..63\n"
__rt_nint_msg:
    .asciz "lume: type error: arithmetic needs integers\n"
__rt_nbool_msg:
    .asciz "lume: type error: a condition needs a boolean\n"
__rt_nmatch_msg:
    .asciz "lume: no match arm accepts this value\n"
__rt_nfield_msg:
    .asciz "lume: this value has no such field\n"
__rt_deep_msg:
    .asciz "lume: too many nested failure handlers\n"
__rt_ovf_msg:
    .asciz "lume: integer overflow\n"
__rt_oob_msg:
    .asciz "lume: list index out of bounds\n"
__rt_nidx_msg:
    .asciz "lume: type error: indexing needs a list or a string\n"
__rt_nokey_msg:
    .asciz "lume: the map has no such key\n"
__rt_soob_msg:
    .asciz "lume: string index out of bounds\n"
__rt_nchr_msg:
    .asciz "lume: chr needs a byte, 0 to 255\n"
__rt_nchar_msg:
    .asciz "lume: this number is no character (0 to 1114111, without 55296 to 57343)\n"
__rt_nneed_msg:
    .asciz "lume: type error: this needs an integer\n"
__rt_konly_msg:
    .asciz "lume: a call of std/kernel runs in a kernel only (a program of @target(freestanding)); this program is of a system\n"
__rt_nul_msg:
    .asciz "lume: invalid path with NUL byte\n"
.Lrt_oom_msg:
    .asciz "lume: out of memory (heap exhausted)\n"
.Lrt_utf8_msg:
    .asciz "lume: utf8_chr requires a non-zero Unicode scalar <= U+10FFFF\n"
.Lrt_cap_msg:
    .asciz "lume: heap cap exceeded (LUME_HEAP_CAP="
.Lrt_lec_prefix:
    .asciz "LUME_HEAP_CAP="
.Lrt_lgh_prefix:
    .asciz "LUME_GC_HEADROOM="
.Lrt_lgh_bad_msg:
    .asciz "lume: invalid LUME_GC_HEADROOM (expected a byte count, optionally K/M/G-suffixed)\n"
.Lrt_lec_bad_msg:
    .asciz "lume: invalid LUME_HEAP_CAP (expected a byte count, optionally K/M/G-suffixed)\n"
.Lrt_pin_msg:
    .asciz "lume: out of memory (heap ceiling pinned by a live arena region; reset or destroy arenas to grow the heap)\n"
.Lrt_cap_tail:
    .asciz ")\n"
.Lrt_platform:
    .asciz "linux"
.Lrt_oge_empty:
    .asciz ""
    .balign 8
__rtc_cavlc:
    .quad 2224793059329
    .quad 362267129774540296
    .quad 506947475517999370
    .quad 651628920705780493
    .quad 796308162575404301
    .quad 1012763523522891278
    .quad 1085102596849340175
    .quad 1157442765392449552
    .quad 8859422736
    .quad 849948258075142
    .quad 289925857508984327
    .quad 434606198873327368
    .quad 507511524983113995
    .quad 796024479968594700
    .quad 868364652823448588
    .quad 940423346406624525
    .quad 1012762419716296206
    .quad 4423816314884
    .quad 289643274363471110
    .quad 289643278725612807
    .quad 289925853214017031
    .quad 434324719601649416
    .quad 578722486494431241
    .quad 651061559820880137
    .quad 723401728380766730
    .quad 4463397386
    .quad 285903087993093
    .quad 217586784182535687
    .quad 289644412596979207
    .quad 291900580392406539
    .quad 868361345580994063
    .quad 580130969563500047
    .quad 580135367610007823
    .quad 577874741638531591
    .quad 2246267895811
    .quad 362832270161282823
    .quad 433759553428194823
    .quad 289644412664088071
    .quad 290774710550859275
    .quad 579005056772017675
    .quad 867235445808631311
    .quad 74881178687376135
    .quad 64491947527
    .quad 3675714616299023
    .quad 795740818904058888
    .quad 652192953024448523
    .quad 940423354912410120
    .quad 868361362895146507
    .quad 580130956678598155
    .quad 723685398119253773
    .quad 144964015448590341
    .quad 1125281431554
    .quad 434323611415938566
    .quad 4412934150
    .quad 288089226346759
    .quad 566257162257155
    .quad 433758453916435201
    .quad 651061551230813958
    .quad 289360687040496387
    .quad 1695472800826628
    .quad 217021622320825092
    .quad 6618645595396
    .quad 289078112569000709
    .quad 21559051267
    .quad 217020518514295812
    .quad 84149508
    .quad 217020518514230534
    .quad 393988
    .quad 289077013040530694
    .quad 1539
    .quad 217019414707766278
    .quad 6
    .quad 360854227301697030
    .quad 0
    .quad 1128107553785093
    .quad 0
    .quad 3302880379908
    .quad 0
    .quad 12901811204
    .quad 0
    .quad 33620739
    .quad 0
    .quad 66050
    .quad 0
    .quad 257
    .quad 0
    .quad 216739039242486529
    .quad 72623851166630658
    .quad 217304192531105287
    .quad 1108152025858
    .quad 217301997819660037
    .quad 4311876354
    .quad 217304205416007427
    .quad 16908803
    .quad 217304205466207237
    .quad 65794
    .quad 144964032628457729
    .quad 257
    .quad 72623855478571265
    .quad 1
    .quad 72622755949904129
    .quad 0
    .quad 72340177166598145
    .quad 0
    .quad 282583128670209
    .quad 0
    .quad 3302863470848
    .quad 0
    .quad 4311810304
    .quad 0
    .quad 16843008
    .quad 0
    .quad 65792
    .quad 0
    .quad 256
    .quad 0
    .quad 565153322172929
    .quad 282578783305985
    .quad 4294967553
    .quad 257
    .quad 0
    .quad 131585
    .quad 0
    .quad 33686018
    .quad 0
    .quad 12935365122
    .quad 0
    .quad 3311470313986
    .quad 0
    .quad 847736400446210
    .quad 0
    .quad 289078112552157955
    .quad 3107258649478661
    .quad 1
    .quad 0
    .quad 257
    .quad 0
    .quad 66051
    .quad 0
    .quad 16843267
    .quad 0
    .quad 4328718851
    .quad 0
    .quad 1131406105313283
    .quad 0
    .quad 72341280990234119
    .quad 282578800148737
__rtt_at:
    .asciz "  at "
__rtt_open:
    .asciz " ("
__rtt_line:
    .asciz " (line "
__rtt_inl:
    .asciz " [inlined here: "
__gc_k_off:
    .asciz "LUME_GC="
__gc_k_cold:
    .asciz "LUME_ARENA_COLD="
__rt_pack_msg:
    .asciz "lume: packed data is corrupt\n"
__gc_k_st:
    .asciz "LUME_GC_STRESS="
__gc_bad_msg:
    .asciz "lume: invalid LUME_GC or LUME_GC_STRESS (expected LUME_GC=on|off, LUME_GC_STRESS=<positive int>)\n"
__rt_ov_msg:
    .asciz "lume: stack overflow (recursion too deep)\n"
__rt_str_msg:
    .asciz "lume: type error: this operation needs a string\n"
__rt_early_msg:
    .asciz "lume: top-level value read before its definition ran\n"
__rt_div_msg:
    .asciz "lume: division by zero or integer overflow\n"
__rt_fault_msg:
    .asciz "lume: invalid memory access\n"
__rt_goob_msg:
    .asciz "lume: global index out of bounds\n"
__gc_ms_msg:
    .asciz "lume: out of memory (cannot map the collector mark stack)\n"
__gc_stk_msg:
    .asciz "lume: garbage collector stack bounds invalid (foreign thread or uninitialized stack top)\n"
.Lrt_uaf_msg:
    .asciz "lume: ownership error [O0001]: use of dropped rc/arc reference\n"
    .balign 8
__c_Err_1:
    .quad __c_Err_1
    .quad 258
    .asciz "Err"
    .section .text
__rt_fadd:
.Lrt_fadd:
__rt_fsub:
.Lrt_fsub:
__rt_fmul:
.Lrt_fmul:
__rt_fdiv:
.Lrt_fdiv:
__rt_frem:
__rt_fcmp:
.Lrt_fcmp:
__rt_eqvf:
.Lrt_eqvf:
__rt_dadd:
.Lrt_dadd:
__rt_dsub:
.Lrt_dsub:
__rt_dmul:
.Lrt_dmul:
__rt_ddiv:
.Lrt_ddiv:
