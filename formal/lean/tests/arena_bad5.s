
arena_u8:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_arena_u8:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop_arena_u8:
    movq -8(%rbp), %rdi
    call __lume_bool
    movq %rax, %rdi
    testq $7, %rdi
    jnz .Lfs58
    testq %rdi, %rdi
    jz .Lfs58
    movq (%rdi), %rax
    cmpq __ic57_key(%rip), %rax
    jne .Lfs58
    movq __ic57_key+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx58
.Lfs58:
    leaq __k_key(%rip), %rsi
    leaq __ic57_key(%rip), %rdx
    call __rt_recget_ic
.Lfx58:
    pushq %rax
    movq -8(%rbp), %rdi
    call __lume_bool
    movq %rax, %rdi
    testq $7, %rdi
    jnz .Lfs60
    testq %rdi, %rdi
    jz .Lfs60
    movq (%rdi), %rax
    cmpq __ic59_off(%rip), %rax
    jne .Lfs60
    movq __ic59_off+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx60
.Lfs60:
    leaq __k_off(%rip), %rsi
    leaq __ic59_off(%rip), %rdx
    call __rt_recget_ic
.Lfx60:
    pushq %rax
    movq -8(%rbp), %rdi
    call __lume_bool
    movq %rax, %rdi
    testq $7, %rdi
    jnz .Lfs62
    testq %rdi, %rdi
    jz .Lfs62
    movq (%rdi), %rax
    cmpq __ic61_len(%rip), %rax
    jne .Lfs62
    movq __ic61_len+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx62
.Lfs62:
    leaq __k_len(%rip), %rsi
    leaq __ic61_len(%rip), %rdx
    call __rt_recget_ic
.Lfx62:
    movq %rax, %rdx
    popq %rsi
    popq %rdi
    movq -16(%rbp), %rcx
    movq $3, %r8
    testq %rdi, %rdi
    jz .Lb63
    testq $7, %rdi
    jnz .Lb63
    movq (%rdi), %rax
    cmpq $6163, %rax
    jne .Lb63
    cmpq 16(%rdi), %rsi
    jne .Lb63
    cmpq 24(%rdi), %rdx
    jne .Lb63
    movq 8(%rdi), %rax
    andq $6, %rax
    salq $4, %rax
    leaq __rt_az_win(%rip), %r10
    addq %rax, %r10
    movq 8(%rdi), %rax
    cmpq (%r10), %rax
    jne .Lb63
    movq %rsi, %rax
    andq %rdx, %rax
    andq %rcx, %rax
    testb $1, %al
    jz .Lb63
    movq %rsi, %rax
    orq %rdx, %rax
    orq %rcx, %rax
    js .Lb63
    movq 16(%r10), %rax
    subq %rsi, %rax
    cmpq %rax, %rdx
    jg .Lb63
    movq %rdx, %rax
    subq %rcx, %rax
    cmpq $2, %rax
    jl .Lb63
    movq $0, 24(%r10)
    leaq (%rsi,%rcx), %rax
    sarq $1, %rax
    addq 8(%r10), %rax
    movzbq -1(%rax), %rax
    leaq 1(%rax,%rax), %rax
    jmp .Lc63
.Lb63:
    call __lume_arena_get
.Lc63:
    movq %rbp, %rsp
    popq %rbp
    ret
arena_put_u64:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
.Ltail_arena_put_u64:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
.Lloop_arena_put_u64:
    movq -8(%rbp), %rdi
    call __lume_bool
    movq %rax, %rdi
    testq $7, %rdi
    jnz .Lfs110
    testq %rdi, %rdi
    jz .Lfs110
    movq (%rdi), %rax
    cmpq __ic109_key(%rip), %rax
    jne .Lfs110
    movq __ic109_key+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx110
.Lfs110:
    leaq __k_key(%rip), %rsi
    leaq __ic109_key(%rip), %rdx
    call __rt_recget_ic
.Lfx110:
    pushq %rax
    movq -8(%rbp), %rdi
    call __lume_bool
    movq %rax, %rdi
    testq $7, %rdi
    jnz .Lfs112
    testq %rdi, %rdi
    jz .Lfs112
    movq (%rdi), %rax
    cmpq __ic111_off(%rip), %rax
    jne .Lfs112
    movq __ic111_off+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx112
.Lfs112:
    leaq __k_off(%rip), %rsi
    leaq __ic111_off(%rip), %rdx
    call __rt_recget_ic
.Lfx112:
    pushq %rax
    movq -8(%rbp), %rdi
    call __lume_bool
    movq %rax, %rdi
    testq $7, %rdi
    jnz .Lfs114
    testq %rdi, %rdi
    jz .Lfs114
    movq (%rdi), %rax
    cmpq __ic113_len(%rip), %rax
    jne .Lfs114
    movq __ic113_len+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx114
.Lfs114:
    leaq __k_len(%rip), %rsi
    leaq __ic113_len(%rip), %rdx
    call __rt_recget_ic
.Lfx114:
    movq %rax, %rdx
    popq %rsi
    popq %rdi
    movq -16(%rbp), %rcx
    movq $17, %r8
    movq -24(%rbp), %r9
    movq %r9, %r11
    sarq $1, %r11
    jnc .Lb115
    testq %rdi, %rdi
    jz .Lb115
    testq $7, %rdi
    jnz .Lb115
    movq (%rdi), %rax
    cmpq $6163, %rax
    jne .Lb115
    cmpq 16(%rdi), %rsi
    jne .Lb115
    cmpq 24(%rdi), %rdx
    jne .Lb115
    movq 8(%rdi), %rax
    andq $6, %rax
    salq $4, %rax
    leaq __rt_az_win(%rip), %r10
    addq %rax, %r10
    movq 8(%rdi), %rax
    cmpq (%r10), %rax
    jne .Lb115
    movq %rsi, %rax
    andq %rdx, %rax
    andq %rcx, %rax
    testb $1, %al
    jz .Lb115
    movq %rsi, %rax
    orq %rdx, %rax
    orq %rcx, %rax
    js .Lb115
    movq 16(%r10), %rax
    subq %rsi, %rax
    cmpq %rax, %rdx
    jg .Lb115
    movq %rdx, %rax
    subq %rcx, %rax
    cmpq $16, %rax
    jl .Lb115
    movq $0, 24(%r10)
    leaq (%rsi,%rcx), %rax
    sarq $1, %rax
    addq 8(%r10), %rax
    movq %r11, -1(%rax)
    movq %r9, %rax
    jmp .Lc115
.Lb115:
    call __lume_arena_put
.Lc115:
    movq %rbp, %rsp
    popq %rbp
    ret
arena_destroy:
    pushq %rbp
    movq %rsp, %rbp
    subq $80, %rsp
.Ltail_arena_destroy:
    movq %rdi, -8(%rbp)
.Lloop_arena_destroy:
    movq -8(%rbp), %rax
    movq %rax, -48(%rbp)
    movq $2000001, %rax
    movq %rax, -32(%rbp)
    movq $3, %rax
    movq %rax, -40(%rbp)
    movq __rt_cu(%rip), %rax
    movq %rax, -24(%rbp)
    leaq -24(%rbp), %rax
    movq %rax, __rt_cu(%rip)
    movq %rax, -16(%rbp)
    movq -8(%rbp), %rdi
    call __lume_bool
    movq %rax, %rdi
    testq $7, %rdi
    jnz .Lfs34
    testq %rdi, %rdi
    jz .Lfs34
    movq (%rdi), %rax
    cmpq __ic33_live(%rip), %rax
    jne .Lfs34
    movq __ic33_live+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx34
.Lfs34:
    leaq __k_live(%rip), %rsi
    leaq __ic33_live(%rip), %rdx
    call __rt_recget_ic
.Lfx34:
    movq %rax, %rdi
    movq $1, %rsi
    call __lume_signal_set
    movq %rax, -56(%rbp)
    movq -8(%rbp), %rdi
    call __lume_bool
    movq %rax, %rdi
    testq $7, %rdi
    jnz .Lfs36
    testq %rdi, %rdi
    jz .Lfs36
    movq (%rdi), %rax
    cmpq __ic35_h(%rip), %rax
    jne .Lfs36
    movq __ic35_h+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx36
.Lfs36:
    leaq __k_h(%rip), %rsi
    leaq __ic35_h(%rip), %rdx
    call __rt_recget_ic
.Lfx36:
    movq %rax, %rdi
    call __lume_arena_destroy
    movq %rax, -64(%rbp)
    movq -16(%rbp), %rax
    movq __rt_cu(%rip), %rcx
    cmpq %rcx, %rax
    je .Lcue37
    movq %rax, %rdi
    call __lume_cu_off
    jmp .Lcux37
.Lcue37:
    movq 8(%rax), %rcx
    movq %rcx, __rt_cu(%rip)
    movq $1, %rax
.Lcux37:
    movq %rax, -72(%rbp)
    movq -8(%rbp), %rdi
    call __lume_bool
    movq %rax, %rdi
    call __lume_p_drop_Arena
    movq %rax, -72(%rbp)
    movq -64(%rbp), %rax
    movq %rbp, %rsp
    popq %rbp
    ret
__closure_call_cu:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail___closure_call_cu:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop___closure_call_cu:
    movq -8(%rbp), %rax
    movq $2000001, %rsi
    cmpq %rsi, %rax
    je .Lc1
    testb $1, %al
    jnz .Lc1
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc1:
    jne .Le0
    movq -16(%rbp), %rdi
    movq $1, %rsi
    call __lume_cu_val
    movq %rax, %rdi
    call __cleanup_1000000
    jmp .Lx0
.Le0:
    movq -8(%rbp), %rax
    movq $2000003, %rsi
    cmpq %rsi, %rax
    je .Lc3
    testb $1, %al
    jnz .Lc3
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc3:
    jne .Le2
    movq -16(%rbp), %rdi
    movq $1, %rsi
    call __lume_cu_val
    movq %rax, %rdi
    call __cleanup_1000001
    jmp .Lx2
.Le2:
    movq $1, %rax
.Lx2:
.Lx0:
    movq %rbp, %rsp
    popq %rbp
    ret
__lambda_1:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail___lambda_1:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop___lambda_1:
    movq $1, %rax
    movq %rbp, %rsp
    popq %rbp
    ret
__closure_call_0:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail___closure_call_0:
    movq %rdi, -8(%rbp)
.Lloop___closure_call_0:
    leaq .Ls_58_1651853104_700544489(%rip), %rdi
    call ctfail
    movq %rbp, %rsp
    popq %rbp
    ret
__closure_call_1:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail___closure_call_1:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop___closure_call_1:
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs14
    testq %rdi, %rdi
    jz .Lfs14
    movq (%rdi), %rax
    cmpq __ic13___fn_id(%rip), %rax
    jne .Lfs14
    movq __ic13___fn_id+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx14
.Lfs14:
    leaq __k___fn_id(%rip), %rsi
    leaq __ic13___fn_id(%rip), %rdx
    call __rt_recget_ic
.Lfx14:
    movq $3, %rsi
    cmpq %rsi, %rax
    je .Lc12
    testb $1, %al
    jnz .Lc12
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc12:
    jne .Le11
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs16
    testq %rdi, %rdi
    jz .Lfs16
    movq (%rdi), %rax
    cmpq __ic15___env(%rip), %rax
    jne .Lfs16
    movq __ic15___env+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx16
.Lfs16:
    leaq __k___env(%rip), %rsi
    leaq __ic15___env(%rip), %rdx
    call __rt_recget_ic
.Lfx16:
    movq %rax, %rdi
    movq -16(%rbp), %rsi
    movq %rbp, %rsp
    popq %rbp
    jmp __lambda_1
    jmp .Lx11
.Le11:
    leaq .Ls_58_1651853104_700544489(%rip), %rdi
    call ctfail
.Lx11:
    movq %rbp, %rsp
    popq %rbp
    ret
__closure_call_2:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
.Ltail___closure_call_2:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
.Lloop___closure_call_2:
    leaq .Ls_58_1651853104_700544489(%rip), %rdi
    call ctfail
    movq %rbp, %rsp
    popq %rbp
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
    .lcomm __dbg_state, 4096
    .lcomm .Lrt_ar_table, 96
    .lcomm .Lrt_irq32_cnt, 8
    .lcomm .Lrt_pf14_cnt, 8
    .lcomm .Lrt_pf14_addr, 8
    .lcomm .Lrt_ctx_sp_a, 8
    .lcomm .Lrt_ctx_sp_b, 8
    .lcomm .Lrt_ctx_sw_cnt, 8
    .lcomm .Lrt_hw_scratch, 8192
    .lcomm .Lrt_wstat, 8
    .lcomm .Lrt_tmo, 8
    .lcomm .Lrt_pipefd, 8
    .lcomm .Lrt_pipeint, 8
    .lcomm .Lrt_static_arena, 65536
    .lcomm __rt_x, 256
    .lcomm __rt_try_x, 136
    .lcomm __rt_x_txt, 64
    .lcomm __gc_map, 16
    .lcomm __rt_vs_n, 8
    .lcomm __rt_fntab, 8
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
__lume_dbgcmd:
    .asciz ""
    .balign 8
__lume_dbgtab:
    .quad 0
    .quad 0
__lume_dbgpl:
    .quad 0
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
__rt_fnan_msg:
    .asciz "lume: f64: a comparison with NaN (test it with f64_is_nan first)\n"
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
.Lrt_sha_k:
    .quad 1116352408
    .quad 1899447441
    .quad 3049323471
    .quad 3921009573
    .quad 961987163
    .quad 1508970993
    .quad 2453635748
    .quad 2870763221
    .quad 3624381080
    .quad 310598401
    .quad 607225278
    .quad 1426881987
    .quad 1925078388
    .quad 2162078206
    .quad 2614888103
    .quad 3248222580
    .quad 3835390401
    .quad 4022224774
    .quad 264347078
    .quad 604807628
    .quad 770255983
    .quad 1249150122
    .quad 1555081692
    .quad 1996064986
    .quad 2554220882
    .quad 2821834349
    .quad 2952996808
    .quad 3210313671
    .quad 3336571891
    .quad 3584528711
    .quad 113926993
    .quad 338241895
    .quad 666307205
    .quad 773529912
    .quad 1294757372
    .quad 1396182291
    .quad 1695183700
    .quad 1986661051
    .quad 2177026350
    .quad 2456956037
    .quad 2730485921
    .quad 2820302411
    .quad 3259730800
    .quad 3345764771
    .quad 3516065817
    .quad 3600352804
    .quad 4094571909
    .quad 275423344
    .quad 430227734
    .quad 506948616
    .quad 659060556
    .quad 883997877
    .quad 958139571
    .quad 1322822218
    .quad 1537002063
    .quad 1747873779
    .quad 1955562222
    .quad 2024104815
    .quad 2227730452
    .quad 2361852424
    .quad 2428436474
    .quad 2756734187
    .quad 3204031479
    .quad 3329325298
    .balign 8
.Lrt_b2sig:
    .byte 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15
    .byte 14, 10, 4, 8, 9, 15, 13, 6, 1, 12, 0, 2, 11, 7, 5, 3
    .byte 11, 8, 12, 0, 5, 2, 15, 13, 10, 14, 3, 6, 7, 1, 9, 4
    .byte 7, 9, 3, 1, 13, 12, 11, 14, 2, 6, 5, 10, 4, 0, 15, 8
    .byte 9, 0, 5, 7, 2, 4, 10, 15, 14, 1, 11, 12, 6, 8, 3, 13
    .byte 2, 12, 6, 10, 0, 11, 8, 3, 4, 13, 7, 5, 15, 14, 1, 9
    .byte 12, 5, 1, 15, 14, 13, 4, 10, 0, 7, 6, 3, 9, 2, 8, 11
    .byte 13, 11, 7, 14, 12, 1, 3, 9, 5, 0, 15, 4, 8, 6, 2, 10
    .byte 6, 15, 14, 9, 11, 3, 0, 8, 12, 2, 13, 7, 1, 4, 10, 5
    .byte 10, 2, 8, 4, 7, 6, 1, 5, 15, 11, 9, 14, 3, 12, 13, 0
    .byte 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15
    .byte 14, 10, 4, 8, 9, 15, 13, 6, 1, 12, 0, 2, 11, 7, 5, 3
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
.Lrt_ar_msg_secret:
    .asciz "lume: arena error: a secret arena is never compressed (decompression timing leaks it, [C0009])\n"
.Lrt_ar_msg_many:
    .asciz "lume: arena error: too many live arenas (the runtime supports 4)\n"
.Lrt_ar_msg_dead:
    .asciz "lume: arena error: no live arena at this handle (arena_new first)\n"
.Lrt_ar_msg_handle:
    .asciz "lume: arena error: invalid arena handle\n"
.Lrt_ar_msg_budget:
    .asciz "lume: arena error: arena capacity exceeded (arena_new cap_hint is a hard budget)\n"
.Lrt_ar_msg_size:
    .asciz "lume: arena error: arena_alloc size must be positive\n"
.Lrt_uaf_msg:
    .asciz "lume: ownership error [O0001]: use of dropped rc/arc reference\n"
.Lrt_pf_msg:
    .asciz "lume: an address that no memory is at was read or written\n"
.Lrt_idt_ptr:
    .byte 255, 15, 0, 80, 0, 0, 0, 0, 0, 0
.Lrt_ap_tramp:
    .byte 250, 49, 192, 142, 216, 142, 192, 142, 208, 188, 0, 112, 15, 32, 224, 12, 32, 15, 34, 224, 102, 184, 0, 16, 0, 0, 15, 34, 216, 102, 185, 128, 0, 0, 192, 15, 50, 128, 204, 1, 15, 48, 15, 1, 22, 216, 124, 15, 32, 192, 102, 13, 1, 0, 0, 128, 15, 34, 192, 234, 64, 112, 8, 0, 102, 184, 16, 0, 142, 216, 142, 192, 142, 208, 72, 199, 196, 0, 240, 9, 0, 72, 199, 193, 0, 88, 0, 0, 72, 199, 192, 1, 0, 0, 0, 72, 135, 1, 72, 133, 192, 117, 241, 72, 139, 65, 8, 72, 1, 192, 72, 131, 192, 12, 72, 137, 65, 16, 72, 199, 1, 0, 0, 0, 0, 72, 199, 192, 1, 0, 0, 0, 240, 72, 15, 193, 65, 24, 15, 174, 240, 250, 244, 235, 252
    .balign 8
.Ls_58_1651853104_700544489:
    .quad 14849
    .asciz "lume: this value is not a function of that many arguments\n"
    .balign 8
__cr_11_1405383213_989118552:
    .quad __r_0_7_11
    .balign 8
__cr_34_1704440696_1762944057:
    .quad __r_14_1884819454_538456369
    .quad 3
    .quad __cr_11_1405383213_989118552
    .lcomm __ic109_key, 16
    .lcomm __ic111_off, 16
    .lcomm __ic113_len, 16
    .lcomm __ic13___fn_id, 16
    .lcomm __ic15___env, 16
    .lcomm __ic33_live, 16
    .lcomm __ic35_h, 16
    .lcomm __ic57_key, 16
    .lcomm __ic59_off, 16
    .lcomm __ic61_len, 16
__k___env:
    .asciz "__env"
    .balign 8
__k___fn_id:
    .asciz "__fn_id"
    .balign 8
__k_h:
    .asciz "h"
    .balign 8
__k_key:
    .asciz "key"
    .balign 8
__k_len:
    .asciz "len"
    .balign 8
__k_live:
    .asciz "live"
    .balign 8
__k_off:
    .asciz "off"
    .balign 8
__r_0_7_11:
    .quad __r_0_7_11
    .quad 4
    .balign 8
__r_14_1884819454_538456369:
    .quad __r_14_1884819454_538456369
    .quad 516
    .quad __k___fn_id
    .quad __k___env
    .balign 8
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
