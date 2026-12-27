
sd_sobj:
    pushq %rbp
    movq %rsp, %rbp
    subq $96, %rsp
.Ltail_sd_sobj:
    movq %rdi, -8(%rbp)
.Lloop_sd_sobj:
    movq $435678704674, %rax
    movq %rax, -16(%rbp)
    movq $32760384526118706, %rdi
    call jv_str
    movq %rax, -24(%rbp)
    movq $24, %rdi
    call alloc
    leaq __r_10_997581896_714850882(%rip), %rcx
    movq %rcx, (%rax)
    movq -16(%rbp), %rcx
    movq %rcx, 8(%rax)
    movq -24(%rbp), %rcx
    movq %rcx, 16(%rax)
    pushq %rax
    leaq .Ls_10_965522090_99126197(%rip), %rax
    movq %rax, -32(%rbp)
    leaq __c_Nil_0(%rip), %rax
    movq %rax, -48(%rbp)
    movq -8(%rbp), %rdi
    call __lume_p_list
    movq %rax, %rdi
    movq -48(%rbp), %rsi
    call __for_sd_sobj_1
    movq %rax, %rdi
    leaq __c_Nil_0(%rip), %rsi
    call __lume_rev
    movq %rax, %rdi
    call jv_obj
    movq %rax, -40(%rbp)
    movq $24, %rdi
    call alloc
    leaq __r_10_997581896_714850882(%rip), %rcx
    movq %rcx, (%rax)
    movq -32(%rbp), %rcx
    movq %rcx, 8(%rax)
    movq -40(%rbp), %rcx
    movq %rcx, 16(%rax)
    pushq %rax
    leaq .Ls_8_1368336016_2121934583(%rip), %rax
    movq %rax, -56(%rbp)
    leaq __c_Nil_0(%rip), %rax
    movq %rax, -48(%rbp)
    movq -8(%rbp), %rdi
    call __lume_p_list
    movq %rax, %rdi
    movq -48(%rbp), %rsi
    call __for_sd_sobj_2
    movq %rax, %rdi
    leaq __c_Nil_0(%rip), %rsi
    call __lume_rev
    movq %rax, %rdi
    call jv_arr
    movq %rax, -64(%rbp)
    movq $24, %rdi
    call alloc
    leaq __r_10_997581896_714850882(%rip), %rcx
    movq %rcx, (%rax)
    movq -56(%rbp), %rcx
    movq %rcx, 8(%rax)
    movq -64(%rbp), %rcx
    movq %rcx, 16(%rax)
    pushq %rax
    leaq .Ls_20_1243571908_523750356(%rip), %rax
    movq %rax, -80(%rbp)
    movq $1, %rdi
    call jv_bool
    movq %rax, -88(%rbp)
    movq $24, %rdi
    call alloc
    leaq __r_10_997581896_714850882(%rip), %rcx
    movq %rcx, (%rax)
    movq -80(%rbp), %rcx
    movq %rcx, 8(%rax)
    movq -88(%rbp), %rcx
    movq %rcx, 16(%rax)
    pushq %rax
    movq $24, %rdi
    call alloc
    leaq __c_Cons_2(%rip), %rcx
    movq %rcx, (%rax)
    popq %rcx
    movq %rcx, 8(%rax)
    leaq __c_Nil_0(%rip), %rcx
    movq %rcx, 16(%rax)
    pushq %rax
    movq $24, %rdi
    call alloc
    leaq __c_Cons_2(%rip), %rcx
    movq %rcx, (%rax)
    popq %rcx
    movq %rcx, 16(%rax)
    popq %rcx
    movq %rcx, 8(%rax)
    pushq %rax
    movq $24, %rdi
    call alloc
    leaq __c_Cons_2(%rip), %rcx
    movq %rcx, (%rax)
    popq %rcx
    movq %rcx, 16(%rax)
    popq %rcx
    movq %rcx, 8(%rax)
    pushq %rax
    movq $24, %rdi
    call alloc
    leaq __c_Cons_2(%rip), %rcx
    movq %rcx, (%rax)
    popq %rcx
    movq %rcx, 16(%rax)
    popq %rcx
    movq %rcx, 8(%rax)
    movq %rax, %rdi
    call jv_obj
    movq %rbp, %rsp
    popq %rbp
    ret
sd_wlist:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
.Ltail_sd_wlist:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop_sd_wlist:
    leaq __c_Nil_0(%rip), %rax
    movq %rax, -24(%rbp)
    movq -8(%rbp), %rdi
    call __lume_bool
    movq %rax, %rdi
    call __lume_p_list
    movq %rax, %rdi
    movq -24(%rbp), %rsi
    movq -16(%rbp), %rdx
    call __for_sd_wlist_1
    movq %rax, %rdi
    leaq __c_Nil_0(%rip), %rsi
    call __lume_rev
    movq %rax, %rdi
    call jv_arr
    movq %rbp, %rsp
    popq %rbp
    ret
sd_schema:
    pushq %rbp
    movq %rsp, %rbp
    subq $64, %rsp
.Ltail_sd_schema:
    movq %rdi, -8(%rbp)
.Lloop_sd_schema:
    movq $1, %rdi
    call __lume_global_get
    movq %rax, %rdi
    call __lume_cell_get
    movq %rax, -16(%rbp)
    movq $1, %rdi
    call __lume_global_get
    movq %rax, %rdi
    leaq __c_Nil_0(%rip), %rsi
    call __lume_cell_set
    movq %rax, -24(%rbp)
    leaq .Ls_58_1651853104_700544489(%rip), %rdi
    call ctfail
    movq %rax, -32(%rbp)
    movq $1, %rdi
    call __lume_global_get
    movq %rax, %rdi
    call __lume_cell_get
    movq %rax, -40(%rbp)
    movq $1, %rdi
    call __lume_global_get
    movq %rax, %rdi
    movq -16(%rbp), %rsi
    call __lume_cell_set
    movq %rax, -48(%rbp)
    movq -40(%rbp), %rdi
    call __lume_p_len
    movq $1, %rsi
    cmpq %rsi, %rax
    je .Lc2562
    testb $1, %al
    jnz .Lc2562
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc2562:
    jne .Le2561
    movq -32(%rbp), %rdi
    call __lume_bool
    jmp .Lx2561
.Le2561:
    leaq __c_Nil_0(%rip), %rax
    movq %rax, -56(%rbp)
    movq -40(%rbp), %rdi
    call __lume_p_list
    movq %rax, %rdi
    movq -56(%rbp), %rsi
    call __for_sd_schema_1
    movq %rax, %rdi
    leaq __c_Nil_0(%rip), %rsi
    call __lume_rev
    movq %rax, %rdi
    call jv_obj
    movq %rax, %rdx
    movq -32(%rbp), %rdi
    movq $126883624920106, %rsi
    call json_set
.Lx2561:
    movq %rbp, %rsp
    popq %rbp
    ret
__for_sd_sobj_2:
    pushq %rbp
    movq %rsp, %rbp
    subq $48, %rsp
.Ltail___for_sd_sobj_2:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop___for_sd_sobj_2:
    movq -8(%rbp), %rax
    movq %rax, -40(%rbp)
.Lm2630_0:
    movq -40(%rbp), %rax
    leaq __c_Nil_0(%rip), %rcx
    cmpq %rcx, %rax
    jne .Lm2630_1
    movq -16(%rbp), %rax
    jmp .Lm2630_end
.Lm2630_1:
    movq -40(%rbp), %rax
    testb $7, %al
    jnz .Lm2630_2
    leaq __c_Cons_2(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm2630_2
    movq -40(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -24(%rbp)
    movq -40(%rbp), %rax
    movq 16(%rax), %rax
    movq %rax, -32(%rbp)
    movq -24(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs2634
    testq %rdi, %rdi
    jz .Lfs2634
    movq (%rdi), %rax
    cmpq __ic2633_must(%rip), %rax
    jne .Lfs2634
    movq __ic2633_must+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx2634
.Lfs2634:
    leaq __k_must(%rip), %rsi
    leaq __ic2633_must(%rip), %rdx
    call __rt_recget_ic
.Lfx2634:
    testb $1, %al
    jnz .Lv2632
    call __rt_cond
.Lv2632:
    cmpq $1, %rax
    jne .Le2631
    movq -24(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs2636
    testq %rdi, %rdi
    jz .Lfs2636
    movq (%rdi), %rax
    cmpq __ic2635_n(%rip), %rax
    jne .Lfs2636
    movq __ic2635_n+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx2636
.Lfs2636:
    leaq __k_n(%rip), %rsi
    leaq __ic2635_n(%rip), %rdx
    call __rt_recget_ic
.Lfx2636:
    movq %rax, %rdi
    call jv_str
    pushq %rax
    movq $24, %rdi
    call alloc
    leaq __c_Cons_2(%rip), %rcx
    movq %rcx, (%rax)
    popq %rcx
    movq %rcx, 8(%rax)
    movq -16(%rbp), %rcx
    movq %rcx, 16(%rax)
    jmp .Lx2631
.Le2631:
    movq -16(%rbp), %rax
.Lx2631:
    movq %rax, %rsi
    movq -32(%rbp), %rdi
    jmp .Ltail___for_sd_sobj_2
    jmp .Lm2630_end
.Lm2630_2:
    jmp __rt_no_match
.Lm2630_end:
    movq %rbp, %rsp
    popq %rbp
    ret
__for_sd_sobj_1:
    pushq %rbp
    movq %rsp, %rbp
    subq $64, %rsp
.Ltail___for_sd_sobj_1:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop___for_sd_sobj_1:
    movq -8(%rbp), %rax
    movq %rax, -56(%rbp)
.Lm2637_0:
    movq -56(%rbp), %rax
    leaq __c_Nil_0(%rip), %rcx
    cmpq %rcx, %rax
    jne .Lm2637_1
    movq -16(%rbp), %rax
    jmp .Lm2637_end
.Lm2637_1:
    movq -56(%rbp), %rax
    testb $7, %al
    jnz .Lm2637_2
    leaq __c_Cons_2(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm2637_2
    movq -56(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -24(%rbp)
    movq -56(%rbp), %rax
    movq 16(%rax), %rax
    movq %rax, -32(%rbp)
    movq -24(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs2639
    testq %rdi, %rdi
    jz .Lfs2639
    movq (%rdi), %rax
    cmpq __ic2638_n(%rip), %rax
    jne .Lfs2639
    movq __ic2638_n+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx2639
.Lfs2639:
    leaq __k_n(%rip), %rsi
    leaq __ic2638_n(%rip), %rdx
    call __rt_recget_ic
.Lfx2639:
    movq %rax, -40(%rbp)
    movq -24(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs2641
    testq %rdi, %rdi
    jz .Lfs2641
    movq (%rdi), %rax
    cmpq __ic2640_j(%rip), %rax
    jne .Lfs2641
    movq __ic2640_j+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx2641
.Lfs2641:
    leaq __k_j(%rip), %rsi
    leaq __ic2640_j(%rip), %rdx
    call __rt_recget_ic
.Lfx2641:
    movq %rax, -48(%rbp)
    movq $24, %rdi
    call alloc
    leaq __r_10_997581896_714850882(%rip), %rcx
    movq %rcx, (%rax)
    movq -40(%rbp), %rcx
    movq %rcx, 8(%rax)
    movq -48(%rbp), %rcx
    movq %rcx, 16(%rax)
    pushq %rax
    movq $24, %rdi
    call alloc
    leaq __c_Cons_2(%rip), %rcx
    movq %rcx, (%rax)
    popq %rcx
    movq %rcx, 8(%rax)
    movq -16(%rbp), %rcx
    movq %rcx, 16(%rax)
    movq %rax, %rsi
    movq -32(%rbp), %rdi
    jmp .Ltail___for_sd_sobj_1
    jmp .Lm2637_end
.Lm2637_2:
    jmp __rt_no_match
.Lm2637_end:
    movq %rbp, %rsp
    popq %rbp
    ret
__for_sd_wlist_1:
    pushq %rbp
    movq %rsp, %rbp
    subq $48, %rsp
.Ltail___for_sd_wlist_1:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
.Lloop___for_sd_wlist_1:
    movq -8(%rbp), %rax
    movq %rax, -48(%rbp)
.Lm2529_0:
    movq -48(%rbp), %rax
    leaq __c_Nil_0(%rip), %rcx
    cmpq %rcx, %rax
    jne .Lm2529_1
    movq -16(%rbp), %rax
    jmp .Lm2529_end
.Lm2529_1:
    movq -48(%rbp), %rax
    testb $7, %al
    jnz .Lm2529_2
    leaq __c_Cons_2(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm2529_2
    movq -48(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -32(%rbp)
    movq -48(%rbp), %rax
    movq 16(%rax), %rax
    movq %rax, -40(%rbp)
    movq -40(%rbp), %rax
    pushq %rax
    movq -24(%rbp), %rdi
    call __lume_bool
    movq %rax, %rdi
    movq -32(%rbp), %rsi
    call __closure_call_1
    pushq %rax
    movq $24, %rdi
    call alloc
    leaq __c_Cons_2(%rip), %rcx
    movq %rcx, (%rax)
    popq %rcx
    movq %rcx, 8(%rax)
    movq -16(%rbp), %rcx
    movq %rcx, 16(%rax)
    movq %rax, -16(%rbp)
    popq %rax
    movq %rax, -8(%rbp)
    jmp .Lloop___for_sd_wlist_1
    jmp .Lm2529_end
.Lm2529_2:
    jmp __rt_no_match
.Lm2529_end:
    movq %rbp, %rsp
    popq %rbp
    ret
__for_sd_schema_1:
    pushq %rbp
    movq %rsp, %rbp
    subq $64, %rsp
.Ltail___for_sd_schema_1:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop___for_sd_schema_1:
    movq -8(%rbp), %rax
    movq %rax, -56(%rbp)
.Lm2556_0:
    movq -56(%rbp), %rax
    leaq __c_Nil_0(%rip), %rcx
    cmpq %rcx, %rax
    jne .Lm2556_1
    movq -16(%rbp), %rax
    jmp .Lm2556_end
.Lm2556_1:
    movq -56(%rbp), %rax
    testb $7, %al
    jnz .Lm2556_2
    leaq __c_Cons_2(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm2556_2
    movq -56(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -24(%rbp)
    movq -56(%rbp), %rax
    movq 16(%rax), %rax
    movq %rax, -32(%rbp)
    movq -24(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs2558
    testq %rdi, %rdi
    jz .Lfs2558
    movq (%rdi), %rax
    cmpq __ic2557_n(%rip), %rax
    jne .Lfs2558
    movq __ic2557_n+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx2558
.Lfs2558:
    leaq __k_n(%rip), %rsi
    leaq __ic2557_n(%rip), %rdx
    call __rt_recget_ic
.Lfx2558:
    movq %rax, -40(%rbp)
    movq -24(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs2560
    testq %rdi, %rdi
    jz .Lfs2560
    movq (%rdi), %rax
    cmpq __ic2559_j(%rip), %rax
    jne .Lfs2560
    movq __ic2559_j+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx2560
.Lfs2560:
    leaq __k_j(%rip), %rsi
    leaq __ic2559_j(%rip), %rdx
    call __rt_recget_ic
.Lfx2560:
    movq %rax, -48(%rbp)
    movq $24, %rdi
    call alloc
    leaq __r_10_997581896_714850882(%rip), %rcx
    movq %rcx, (%rax)
    movq -40(%rbp), %rcx
    movq %rcx, 8(%rax)
    movq -48(%rbp), %rcx
    movq %rcx, 16(%rax)
    pushq %rax
    movq $24, %rdi
    call alloc
    leaq __c_Cons_2(%rip), %rcx
    movq %rcx, (%rax)
    popq %rcx
    movq %rcx, 8(%rax)
    movq -16(%rbp), %rcx
    movq %rcx, 16(%rax)
    movq %rax, %rsi
    movq -32(%rbp), %rdi
    jmp .Ltail___for_sd_schema_1
    jmp .Lm2556_end
.Lm2556_2:
    jmp __rt_no_match
.Lm2556_end:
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
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs1
    testq %rdi, %rdi
    jz .Lfs1
    movq (%rdi), %rax
    cmpq __ic0_f(%rip), %rax
    jne .Lfs1
    movq __ic0_f+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx1
.Lfs1:
    leaq __k_f(%rip), %rsi
    leaq __ic0_f(%rip), %rdx
    call __rt_recget_ic
.Lfx1:
    movq %rax, %rdi
    call __lume_p_tbody
    movq %rbp, %rsp
    popq %rbp
    ret
__lambda_2:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail___lambda_2:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop___lambda_2:
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs3
    testq %rdi, %rdi
    jz .Lfs3
    movq (%rdi), %rax
    cmpq __ic2_s(%rip), %rax
    jne .Lfs3
    movq __ic2_s+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx3
.Lfs3:
    leaq __k_s(%rip), %rsi
    leaq __ic2_s(%rip), %rdx
    call __rt_recget_ic
.Lfx3:
    pushq %rax
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs5
    testq %rdi, %rdi
    jz .Lfs5
    movq (%rdi), %rax
    cmpq __ic4_v(%rip), %rax
    jne .Lfs5
    movq __ic4_v+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx5
.Lfs5:
    leaq __k_v(%rip), %rsi
    leaq __ic4_v(%rip), %rdx
    call __rt_recget_ic
.Lfx5:
    pushq %rax
    movq $32, %rdi
    call alloc
    leaq __c_LumeWt_3(%rip), %rcx
    movq %rcx, (%rax)
    popq %rcx
    movq %rcx, 16(%rax)
    movq -16(%rbp), %rcx
    movq %rcx, 8(%rax)
    movq $-1, %rcx
    movq %rcx, 24(%rax)
    movq %rax, %rsi
    popq %rdi
    call __lume_p_wladd
    movq %rbp, %rsp
    popq %rbp
    ret
__lambda_3:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail___lambda_3:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop___lambda_3:
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs7
    testq %rdi, %rdi
    jz .Lfs7
    movq (%rdi), %rax
    cmpq __ic6_r(%rip), %rax
    jne .Lfs7
    movq __ic6_r+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx7
.Lfs7:
    leaq __k_r(%rip), %rsi
    leaq __ic6_r(%rip), %rdx
    call __rt_recget_ic
.Lfx7:
    pushq %rax
    movq $32, %rdi
    call alloc
    leaq __c_LumeWt_3(%rip), %rcx
    movq %rcx, (%rax)
    movq -16(%rbp), %rcx
    movq %rcx, 8(%rax)
    movq $1, %rcx
    movq %rcx, 16(%rax)
    movq $-1, %rcx
    movq %rcx, 24(%rax)
    movq %rax, %rsi
    popq %rdi
    call __lume_p_wladd
    movq %rbp, %rsp
    popq %rbp
    ret
__lambda_4:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail___lambda_4:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop___lambda_4:
    movq -16(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs9
    testq %rdi, %rdi
    jz .Lfs9
    movq (%rdi), %rax
    cmpq __ic8_n(%rip), %rax
    jne .Lfs9
    movq __ic8_n+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx9
.Lfs9:
    leaq __k_n(%rip), %rsi
    leaq __ic8_n(%rip), %rdx
    call __rt_recget_ic
.Lfx9:
    pushq %rax
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs11
    testq %rdi, %rdi
    jz .Lfs11
    movq (%rdi), %rax
    cmpq __ic10_name(%rip), %rax
    jne .Lfs11
    movq __ic10_name+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx11
.Lfs11:
    leaq __k_name(%rip), %rsi
    leaq __ic10_name(%rip), %rdx
    call __rt_recget_ic
.Lfx11:
    movq %rax, %rsi
    popq %rdi
    call eqv
    cmpq $1, %rax
    sete %al
    movzbq %al, %rax
    leaq 1(%rax,%rax), %rax
    movq %rax, %rdi
    call __lume_bool
    movq %rbp, %rsp
    popq %rbp
    ret
__lambda_5:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail___lambda_5:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop___lambda_5:
    movq -16(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs14
    testq %rdi, %rdi
    jz .Lfs14
    movq (%rdi), %rax
    cmpq __ic13_n(%rip), %rax
    jne .Lfs14
    movq __ic13_n+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx14
.Lfs14:
    leaq __k_n(%rip), %rsi
    leaq __ic13_n(%rip), %rdx
    call __rt_recget_ic
.Lfx14:
    pushq %rax
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs16
    testq %rdi, %rdi
    jz .Lfs16
    movq (%rdi), %rax
    cmpq __ic15_name(%rip), %rax
    jne .Lfs16
    movq __ic15_name+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx16
.Lfs16:
    leaq __k_name(%rip), %rsi
    leaq __ic15_name(%rip), %rdx
    call __rt_recget_ic
.Lfx16:
    movq %rax, %rsi
    popq %rdi
    call eqv
    cmpq $1, %rax
    jne .Le12
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs18
    testq %rdi, %rdi
    jz .Lfs18
    movq (%rdi), %rax
    cmpq __ic17_name(%rip), %rax
    jne .Lfs18
    movq __ic17_name+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx18
.Lfs18:
    leaq __k_name(%rip), %rsi
    leaq __ic17_name(%rip), %rdx
    call __rt_recget_ic
.Lfx18:
    pushq %rax
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs20
    testq %rdi, %rdi
    jz .Lfs20
    movq (%rdi), %rax
    cmpq __ic19_b(%rip), %rax
    jne .Lfs20
    movq __ic19_b+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx20
.Lfs20:
    leaq __k_b(%rip), %rsi
    leaq __ic19_b(%rip), %rdx
    call __rt_recget_ic
.Lfx20:
    pushq %rax
    movq $24, %rdi
    call alloc
    leaq __r_4_162074824_2011234574(%rip), %rcx
    movq %rcx, (%rax)
    popq %rcx
    movq %rcx, 16(%rax)
    popq %rcx
    movq %rcx, 8(%rax)
    jmp .Lx12
.Le12:
    movq -16(%rbp), %rax
.Lx12:
    movq %rbp, %rsp
    popq %rbp
    ret
__lambda_6:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail___lambda_6:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop___lambda_6:
    movq -16(%rbp), %rdi
    movq $12298, %rsi
    movq $14602, %rdx
    call sd_gint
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
    subq $32, %rsp
.Ltail___closure_call_1:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop___closure_call_1:
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs22
    testq %rdi, %rdi
    jz .Lfs22
    movq (%rdi), %rax
    cmpq __ic21___fn_id(%rip), %rax
    jne .Lfs22
    movq __ic21___fn_id+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx22
.Lfs22:
    leaq __k___fn_id(%rip), %rsi
    leaq __ic21___fn_id(%rip), %rdx
    call __rt_recget_ic
.Lfx22:
    movq %rax, -24(%rbp)
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs24
    testq %rdi, %rdi
    jz .Lfs24
    movq (%rdi), %rax
    cmpq __ic23___env(%rip), %rax
    jne .Lfs24
    movq __ic23___env+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx24
.Lfs24:
    leaq __k___env(%rip), %rsi
    leaq __ic23___env(%rip), %rdx
    call __rt_recget_ic
.Lfx24:
    movq %rax, -32(%rbp)
    movq -24(%rbp), %rax
    testb $1, %al
    jz .Lb26
    cmpq $9, %rax
    jmp .Lc26
.Lb26:
    movq %rax, %rdi
    movq $9, %rsi
    call cmpv
    cmpq $0, %rax
.Lc26:
    jge .Le25
    movq -24(%rbp), %rax
    movq $3, %rsi
    cmpq %rsi, %rax
    je .Lc28
    testb $1, %al
    jnz .Lc28
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc28:
    jne .Le27
    movq -32(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq %rbp, %rsp
    popq %rbp
    jmp __lambda_1
    jmp .Lx27
.Le27:
    movq -24(%rbp), %rax
    movq $5, %rsi
    cmpq %rsi, %rax
    je .Lc30
    testb $1, %al
    jnz .Lc30
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc30:
    jne .Le29
    movq -32(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq %rbp, %rsp
    popq %rbp
    jmp __lambda_2
    jmp .Lx29
.Le29:
    movq -24(%rbp), %rax
    movq $7, %rsi
    cmpq %rsi, %rax
    je .Lc32
    testb $1, %al
    jnz .Lc32
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc32:
    jne .Le31
    movq -32(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq %rbp, %rsp
    popq %rbp
    jmp __lambda_3
    jmp .Lx31
.Le31:
    leaq .Ls_58_1651853104_700544489(%rip), %rdi
    call ctfail
.Lx31:
.Lx29:
.Lx27:
    jmp .Lx25
.Le25:
    movq -24(%rbp), %rax
    movq $9, %rsi
    cmpq %rsi, %rax
    je .Lc34
    testb $1, %al
    jnz .Lc34
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc34:
    jne .Le33
    movq -32(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq %rbp, %rsp
    popq %rbp
    jmp __lambda_4
    jmp .Lx33
.Le33:
    movq -24(%rbp), %rax
    movq $11, %rsi
    cmpq %rsi, %rax
    je .Lc36
    testb $1, %al
    jnz .Lc36
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc36:
    jne .Le35
    movq -32(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq %rbp, %rsp
    popq %rbp
    jmp __lambda_5
    jmp .Lx35
.Le35:
    movq -24(%rbp), %rax
    movq $13, %rsi
    cmpq %rsi, %rax
    je .Lc38
    testb $1, %al
    jnz .Lc38
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc38:
    jne .Le37
    movq -32(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq %rbp, %rsp
    popq %rbp
    jmp __lambda_6
    jmp .Lx37
.Le37:
    leaq .Ls_58_1651853104_700544489(%rip), %rdi
    call ctfail
.Lx37:
.Lx35:
.Lx33:
.Lx25:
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
.Lrt_pf_msg:
    .asciz "lume: an address that no memory is at was read or written\n"
.Lrt_idt_ptr:
    .byte 255, 15, 0, 80, 0, 0, 0, 0, 0, 0
.Lrt_ap_tramp:
    .byte 250, 49, 192, 142, 216, 142, 192, 142, 208, 188, 0, 112, 15, 32, 224, 12, 32, 15, 34, 224, 102, 184, 0, 16, 0, 0, 15, 34, 216, 102, 185, 128, 0, 0, 192, 15, 50, 128, 204, 1, 15, 48, 15, 1, 22, 216, 124, 15, 32, 192, 102, 13, 1, 0, 0, 128, 15, 34, 192, 234, 64, 112, 8, 0, 102, 184, 16, 0, 142, 216, 142, 192, 142, 208, 72, 199, 196, 0, 240, 9, 0, 72, 199, 193, 0, 88, 0, 0, 72, 199, 192, 1, 0, 0, 0, 72, 135, 1, 72, 133, 192, 117, 241, 72, 139, 65, 8, 72, 1, 192, 72, 131, 192, 12, 72, 137, 65, 16, 72, 199, 1, 0, 0, 0, 0, 72, 199, 192, 1, 0, 0, 0, 240, 72, 15, 193, 65, 24, 15, 174, 240, 250, 244, 235, 252
    .balign 8
.Ls_10_965522090_99126197:
    .quad 2561
    .asciz "properties"
    .balign 8
.Ls_11_1958913429_1354627856:
    .quad 2817
    .asciz "a generator"
    .balign 8
.Ls_11_2091362593_389801243:
    .quad 2817
    .asciz "prefixItems"
    .balign 8
.Ls_11_587937044_528871659:
    .quad 2817
    .asciz " was given "
    .balign 8
.Ls_121_1579709070_1664471153:
    .quad 30977
    .asciz "lume: 'yield' ran where nothing takes the values: it belongs in the body of a function, whose call is then the generator\n"
    .balign 8
.Ls_12_1759770845_796676465:
    .quad 3073
    .asciz " is wanted, "
    .balign 8
.Ls_12_64141094_967745325:
    .quad 3073
    .asciz "lume: index "
    .balign 8
.Ls_12_881668593_1856922901:
    .quad 3073
    .asciz "lume: slice "
    .balign 8
.Ls_13_1177404397_393944650:
    .quad 3329
    .asciz "true or false"
    .balign 8
.Ls_13_1960032418_1584608201:
    .quad 3329
    .asciz "lume: index -"
    .balign 8
.Ls_14_1782787493_145162135:
    .quad 3585
    .asciz "invalid escape"
    .balign 8
.Ls_14_236280152_954689787:
    .quad 3585
    .asciz "' in an object"
    .balign 8
.Ls_14_894429469_2044037193:
    .quad 3585
    .asciz "a whole number"
    .balign 8
.Ls_15_1233562888_201740042:
    .quad 3841
    .asciz " has more than "
    .balign 8
.Ls_15_463622494_1017988868:
    .quad 3841
    .asciz ": there is no '"
    .balign 8
.Ls_15_688570932_1109566604:
    .quad 3841
    .asciz "invalid literal"
    .balign 8
.Ls_15_751922013_125446580:
    .quad 3841
    .asciz "a true or false"
    .balign 8
.Ls_16_1135045387_1787755188:
    .quad 4097
    .asciz "malformed number"
    .balign 8
.Ls_16_1172584455_738470625:
    .quad 4097
    .asciz " is not between "
    .balign 8
.Ls_16_1976723453_1792533397:
    .quad 4097
    .asciz "json: f64 text '"
    .balign 8
.Ls_16_451677315_896276426:
    .quad 4097
    .asciz "0123456789abcdef"
    .balign 8
.Ls_16_528630082_698088588:
    .quad 4097
    .asciz "expected a value"
    .balign 8
.Ls_17_1742048379_1896555601:
    .quad 4353
    .asciz "a task or a scope"
    .balign 8
.Ls_17_2004888138_1592013500:
    .quad 4353
    .asciz "expected ',' or '"
    .balign 8
.Ls_17_798176449_1555537053:
    .quad 4353
    .asciz "and it is missing"
    .balign 8
.Ls_17_993989718_1848055572:
    .quad 4353
    .asciz "' of the effect '"
    .balign 8
.Ls_18_1115851777_1577636842:
    .quad 4609
    .asciz "unterminated array"
    .balign 8
.Ls_18_2059949152_789066436:
    .quad 4609
    .asciz "{\"a\": [1, 2, \"x\"]}"
    .balign 8
.Ls_19_1059145671_2039249327:
    .quad 4865
    .asciz ", which is no i128\n"
    .balign 8
.Ls_19_107608289_1474959606:
    .quad 4865
    .asciz "unterminated escape"
    .balign 8
.Ls_19_1530426320_1072754405:
    .quad 4865
    .asciz "unterminated string"
    .balign 8
.Ls_19_1729218601_438445629:
    .quad 4865
    .asciz "' here (there are: "
    .balign 8
.Ls_19_298177429_1971586401:
    .quad 4865
    .asciz ", which is no u128\n"
    .balign 8
.Ls_19_650646942_1552768438:
    .quad 4865
    .asciz ",from,to,ends,step,"
    .balign 8
.Ls_19_807204216_1380230182:
    .quad 4865
    .asciz "unterminated object"
    .balign 8
.Ls_19_994523917_1981314021:
    .quad 4865
    .asciz "9223372036854775807"
    .balign 8
.Ls_19_994523918_1981314022:
    .quad 4865
    .asciz "9223372036854775808"
    .balign 8
.Ls_20_1243571908_523750356:
    .quad 5121
    .asciz "additionalProperties"
    .balign 8
.Ls_20_1288608403_649945804:
    .quad 5121
    .asciz "18446744073709551615"
    .balign 8
.Ls_21_629397585_90368723:
    .quad 5377
    .asciz "the name of a variant"
    .balign 8
.Ls_21_899745758_66121944:
    .quad 5377
    .asciz "lume: effect error: '"
    .balign 8
.Ls_22_892894870_1790122456:
    .quad 5633
    .asciz "unexpected character '"
    .balign 8
.Ls_23_155083729_271798666:
    .quad 5889
    .asciz " items are wanted, not "
    .balign 8
.Ls_23_1723146718_942532501:
    .quad 5889
    .asciz "' is not a JSON number\n"
    .balign 8
.Ls_23_613348707_2125472161:
    .quad 5889
    .asciz " digits after the point"
    .balign 8
.Ls_24_1658063625_263843879:
    .quad 6145
    .asciz " has more than 18 digits"
    .balign 8
.Ls_25_357198318_91335554:
    .quad 6401
    .asciz "invalid UTF-8 in a string"
    .balign 8
.Ls_29_1794347407_1077837802:
    .quad 7425
    .asciz "trailing data after the value"
    .balign 8
.Ls_29_933926740_461416887:
    .quad 7425
    .asciz "lume: the task was cancelled\n"
    .balign 8
.Ls_30_2085199957_1517629595:
    .quad 7681
    .asciz "nesting deeper than 512 levels"
    .balign 8
.Ls_30_222991161_629575116:
    .quad 7681
    .asciz " is outside a value of length "
    .balign 8
.Ls_30_752114431_27526422:
    .quad 7681
    .asciz "lume: type error: this is not "
    .balign 8
.Ls_30_862035435_500881569:
    .quad 7681
    .asciz "a list, a text, a map or a set"
    .balign 8
.Ls_31_1023665654_1506190415:
    .quad 7937
    .asciz " is not an index of this value\n"
    .balign 8
.Ls_31_1051110332_795195580:
    .quad 7937
    .asciz "lume: decimal division by zero\n"
    .balign 8
.Ls_31_1595991086_545349538:
    .quad 7937
    .asciz "expected ',' or ']' in an array"
    .balign 8
.Ls_31_2121471051_1869138864:
    .quad 7937
    .asciz ": one character is wanted, not "
    .balign 8
.Ls_31_388546665_821447122:
    .quad 7937
    .asciz "lume: 'as': this is no number: "
    .balign 8
.Ls_31_878827797_54612348:
    .quad 7937
    .asciz "lume: type error: a channel of "
    .balign 8
.Ls_32_1163610767_370724962:
    .quad 8193
    .asciz "lume: a request nothing answers\n"
    .balign 8
.Ls_32_1335049116_503820473:
    .quad 8193
    .asciz "a number written with its digits"
    .balign 8
.Ls_32_1833728660_1792856842:
    .quad 8193
    .asciz ": a whole number is wanted, not "
    .balign 8
.Ls_32_241252313_535039470:
    .quad 8193
    .asciz "\\u needs four hexadecimal digits"
    .balign 8
.Ls_33_1198923849_1803611040:
    .quad 8449
    .asciz "expected a member name (a string)"
    .balign 8
.Ls_34_936595421_1080210261:
    .quad 8705
    .asciz "expected ':' after the member name"
    .balign 8
.Ls_37_790189941_2049001191:
    .quad 9473
    .asciz "lume: the exponent of ** is negative\n"
    .balign 8
.Ls_39_328383391_1237932308:
    .quad 9985
    .asciz "340282366920938463463374607431768211455"
    .balign 8
.Ls_40_1246299456_2079990685:
    .quad 10241
    .asciz "lume: range error [T0608]: the value is "
    .balign 8
.Ls_41_297799326_362348825:
    .quad 10497
    .asciz "lume: range error [T0608]: the result is "
    .balign 8
.Ls_43_2095022147_1412573787:
    .quad 11009
    .asciz "lume: a value was sent to a closed channel\n"
    .balign 8
.Ls_44_1630011202_1369079837:
    .quad 11265
    .asciz "$.a[2]: a whole number is wanted, not a text"
    .balign 8
.Ls_47_1731058942_1014806870:
    .quad 12033
    .asciz "a number cannot start with 0 followed by digits"
    .balign 8
.Ls_48_1011400895_225372342:
    .quad 12289
    .asciz "lume: range error [T0608]: the result of '-' is "
    .balign 8
.Ls_48_1161832885_338686733:
    .quad 12289
    .asciz "lume: range error [T0608]: the result of '+' is "
    .balign 8
.Ls_48_1237048880_1469085743:
    .quad 12289
    .asciz "lume: range error [T0608]: the result of '*' is "
    .balign 8
.Ls_50_1324829106_471925412:
    .quad 12801
    .asciz "a low surrogate without a high surrogate before it"
    .balign 8
.Ls_53_1789215919_190259266:
    .quad 13569
    .asciz "control character in a string (write it as an escape)"
    .balign 8
.Ls_54_1168228456_146712464:
    .quad 13825
    .asciz "lume: a slice with a step, and `...`, are of a tensor\n"
    .balign 8
.Ls_55_124999362_1923878573:
    .quad 14081
    .asciz "a high surrogate must be followed by a \\u low surrogate"
    .balign 8
.Ls_58_1651853104_700544489:
    .quad 14849
    .asciz "lume: this value is not a function of that many arguments\n"
    .balign 8
.Ls_61_1576240148_79895224:
    .quad 15617
    .asciz "lume: every task waits and nothing can wake one (a deadlock)\n"
    .balign 8
.Ls_84_1376727013_1180529384:
    .quad 21505
    .asciz "lume: a generator asked itself for its next value, or it stopped on an error before\n"
    .balign 8
.Ls_89_2021245864_737599232:
    .quad 22785
    .asciz "lume: a lazy value needs itself to be worked out, or its work stopped on an error before\n"
    .balign 8
.Ls_8_1028592778_201862138:
    .quad 2049
    .asciz "a number"
    .balign 8
.Ls_8_124320207_2094064352:
    .quad 2049
    .asciz "maxItems"
    .balign 8
.Ls_8_1368336016_2121934583:
    .quad 2049
    .asciz "required"
    .balign 8
.Ls_8_138824243_1977175348:
    .quad 2049
    .asciz "#/$defs/"
    .balign 8
.Ls_8_1507012336_693891651:
    .quad 2049
    .asciz "minItems"
    .balign 8
.Ls_92_1142132991_2027205176:
    .quad 23553
    .asciz "lume: a range without an end has no length and is no list (take the first ones: r.take(10))\n"
    .balign 8
.Ls_97_1200808638_1125344268:
    .quad 24833
    .asciz "' was asked for and no handler is around the call (fix-it: `handle .. with` and a clause for it)\n"
    .balign 8
.Ls_9_2005391485_1169823340:
    .quad 2305
    .asciz ", column "
    .balign 8
.Ls_9_240809544_1807471453:
    .quad 2305
    .asciz "an object"
    .balign 8
.Ls_9_84673078_56104139:
    .quad 2305
    .asciz "a channel"
    .balign 8
__c_Cons_2:
    .quad __c_Cons_2
    .quad 514
    .asciz "Cons"
    .balign 8
__c_Err_1:
    .quad __c_Err_1
    .quad 258
    .asciz "Err"
    .balign 8
__c_LumeBusy_1:
    .quad __c_LumeBusy_1
    .quad 258
    .asciz "LumeBusy"
    .balign 8
__c_LumeChan_7:
    .quad __c_LumeChan_7
    .quad 1794
    .asciz "LumeChan"
    .balign 8
__c_LumeCo_1:
    .quad __c_LumeCo_1
    .quad 258
    .asciz "LumeCo"
    .balign 8
__c_LumeDone_1:
    .quad __c_LumeDone_1
    .quad 258
    .asciz "LumeDone"
    .balign 8
__c_LumeEnd_1:
    .quad __c_LumeEnd_1
    .quad 258
    .asciz "LumeEnd"
    .balign 8
__c_LumeFail_1:
    .quad __c_LumeFail_1
    .quad 258
    .asciz "LumeFail"
    .balign 8
__c_LumeFd_2:
    .quad __c_LumeFd_2
    .quad 514
    .asciz "LumeFd"
    .balign 8
__c_LumeGen_1:
    .quad __c_LumeGen_1
    .quad 258
    .asciz "LumeGen"
    .balign 8
__c_LumeHn_1:
    .quad __c_LumeHn_1
    .quad 258
    .asciz "LumeHn"
    .balign 8
__c_LumeHp_3:
    .quad __c_LumeHp_3
    .quad 770
    .asciz "LumeHp"
    .balign 8
__c_LumeIdle_1:
    .quad __c_LumeIdle_1
    .quad 258
    .asciz "LumeIdle"
    .balign 8
__c_LumeIt_2:
    .quad __c_LumeIt_2
    .quad 514
    .asciz "LumeIt"
    .balign 8
__c_LumeK_1:
    .quad __c_LumeK_1
    .quad 258
    .asciz "LumeK"
    .balign 8
__c_LumeKill_1:
    .quad __c_LumeKill_1
    .quad 258
    .asciz "LumeKill"
    .balign 8
__c_LumeLeaf_0:
    .quad __c_LumeLeaf_0
    .quad 2
    .asciz "LumeLeaf"
    .balign 8
__c_LumeLz_1:
    .quad __c_LumeLz_1
    .quad 258
    .asciz "LumeLz"
    .balign 8
__c_LumeMap_4:
    .quad __c_LumeMap_4
    .quad 1026
    .asciz "LumeMap"
    .balign 8
__c_LumeNat_1:
    .quad __c_LumeNat_1
    .quad 258
    .asciz "LumeNat"
    .balign 8
__c_LumeNew_2:
    .quad __c_LumeNew_2
    .quad 514
    .asciz "LumeNew"
    .balign 8
__c_LumeNode_5:
    .quad __c_LumeNode_5
    .quad 1282
    .asciz "LumeNode"
    .balign 8
__c_LumeOp_3:
    .quad __c_LumeOp_3
    .quad 770
    .asciz "LumeOp"
    .balign 8
__c_LumePa_2:
    .quad __c_LumePa_2
    .quad 514
    .asciz "LumePa"
    .balign 8
__c_LumePark_1:
    .quad __c_LumePark_1
    .quad 258
    .asciz "LumePark"
    .balign 8
__c_LumePend_1:
    .quad __c_LumePend_1
    .quad 258
    .asciz "LumePend"
    .balign 8
__c_LumePf_2:
    .quad __c_LumePf_2
    .quad 514
    .asciz "LumePf"
    .balign 8
__c_LumeQ_2:
    .quad __c_LumeQ_2
    .quad 514
    .asciz "LumeQ"
    .balign 8
__c_LumeRange_3:
    .quad __c_LumeRange_3
    .quad 770
    .asciz "LumeRange"
    .balign 8
__c_LumeSch_8:
    .quad __c_LumeSch_8
    .quad 2050
    .asciz "LumeSch"
    .balign 8
__c_LumeScope_6:
    .quad __c_LumeScope_6
    .quad 1538
    .asciz "LumeScope"
    .balign 8
__c_LumeSel_2:
    .quad __c_LumeSel_2
    .quad 514
    .asciz "LumeSel"
    .balign 8
__c_LumeSet_4:
    .quad __c_LumeSet_4
    .quad 1026
    .asciz "LumeSet"
    .balign 8
__c_LumeShut_1:
    .quad __c_LumeShut_1
    .quad 258
    .asciz "LumeShut"
    .balign 8
__c_LumeStop_2:
    .quad __c_LumeStop_2
    .quad 514
    .asciz "LumeStop"
    .balign 8
__c_LumeTask_6:
    .quad __c_LumeTask_6
    .quad 1538
    .asciz "LumeTask"
    .balign 8
__c_LumeV_1:
    .quad __c_LumeV_1
    .quad 258
    .asciz "LumeV"
    .balign 8
__c_LumeVal_1:
    .quad __c_LumeVal_1
    .quad 258
    .asciz "LumeVal"
    .balign 8
__c_LumeW_3:
    .quad __c_LumeW_3
    .quad 770
    .asciz "LumeW"
    .balign 8
__c_LumeWl_4:
    .quad __c_LumeWl_4
    .quad 1026
    .asciz "LumeWl"
    .balign 8
__c_LumeWt_3:
    .quad __c_LumeWt_3
    .quad 770
    .asciz "LumeWt"
    .balign 8
__c_LumeYld_1:
    .quad __c_LumeYld_1
    .quad 258
    .asciz "LumeYld"
    .balign 8
__c_Nil_0:
    .quad __c_Nil_0
    .quad 2
    .asciz "Nil"
    .balign 8
__c_None_0:
    .quad __c_None_0
    .quad 2
    .asciz "None"
    .balign 8
__c_Ok_1:
    .quad __c_Ok_1
    .quad 258
    .asciz "Ok"
    .balign 8
__c_Some_1:
    .quad __c_Some_1
    .quad 258
    .asciz "Some"
    .balign 8
__cr_11_1405383213_989118552:
    .quad __r_0_7_11
    .balign 8
__cr_34_1029456654_1376837233:
    .quad __r_14_1884819454_538456369
    .quad 13
    .quad __cr_11_1405383213_989118552
    .lcomm __ic0_f, 16
    .lcomm __ic100_k, 16
    .lcomm __ic104_r, 16
    .lcomm __ic106_q, 16
    .lcomm __ic108_k, 16
    .lcomm __ic10_name, 16
    .lcomm __ic110_k, 16
    .lcomm __ic1127__0, 16
    .lcomm __ic1129__1, 16
    .lcomm __ic113_coefficient, 16
    .lcomm __ic1176_ok, 16
    .lcomm __ic1178_i, 16
    .lcomm __ic1180_i, 16
    .lcomm __ic1184_ok, 16
    .lcomm __ic1186_v, 16
    .lcomm __ic1190_ok, 16
    .lcomm __ic1192_i, 16
    .lcomm __ic1196_ok, 16
    .lcomm __ic1198_err, 16
    .lcomm __ic119_scale, 16
    .lcomm __ic1205_line, 16
    .lcomm __ic1207_col, 16
    .lcomm __ic1209_line, 16
    .lcomm __ic1211_col, 16
    .lcomm __ic121_scale, 16
    .lcomm __ic1230_ok, 16
    .lcomm __ic1232_i, 16
    .lcomm __ic1234_i, 16
    .lcomm __ic1238_ok, 16
    .lcomm __ic1240_v, 16
    .lcomm __ic1244_ok, 16
    .lcomm __ic1246_i, 16
    .lcomm __ic124_coefficient, 16
    .lcomm __ic1250_ok, 16
    .lcomm __ic1252_err, 16
    .lcomm __ic1259_line, 16
    .lcomm __ic1261_col, 16
    .lcomm __ic1263_line, 16
    .lcomm __ic1265_col, 16
    .lcomm __ic1267_ok, 16
    .lcomm __ic130_scale, 16
    .lcomm __ic132_scale, 16
    .lcomm __ic136_coefficient, 16
    .lcomm __ic139_coefficient, 16
    .lcomm __ic13_n, 16
    .lcomm __ic1401_ok, 16
    .lcomm __ic1403_i, 16
    .lcomm __ic1405_err, 16
    .lcomm __ic141_q, 16
    .lcomm __ic144_q, 16
    .lcomm __ic146_k, 16
    .lcomm __ic1538_ok, 16
    .lcomm __ic1540_i, 16
    .lcomm __ic1547_v, 16
    .lcomm __ic1551_v, 16
    .lcomm __ic155_coefficient, 16
    .lcomm __ic1568_ok, 16
    .lcomm __ic1570_i, 16
    .lcomm __ic1579_ok, 16
    .lcomm __ic1581_i, 16
    .lcomm __ic1583_v, 16
    .lcomm __ic1585_s, 16
    .lcomm __ic1587_v, 16
    .lcomm __ic158_scale, 16
    .lcomm __ic1599_k, 16
    .lcomm __ic15_name, 16
    .lcomm __ic1602_k, 16
    .lcomm __ic1604_fields, 16
    .lcomm __ic1608_key, 16
    .lcomm __ic160_scale, 16
    .lcomm __ic1610_value, 16
    .lcomm __ic1613_k, 16
    .lcomm __ic1616_fields, 16
    .lcomm __ic1620_key, 16
    .lcomm __ic1623_k, 16
    .lcomm __ic1626_items, 16
    .lcomm __ic162_scale, 16
    .lcomm __ic1635_k, 16
    .lcomm __ic1637_items, 16
    .lcomm __ic1640_k, 16
    .lcomm __ic1642_fields, 16
    .lcomm __ic1645_k, 16
    .lcomm __ic1647_fields, 16
    .lcomm __ic1650_key, 16
    .lcomm __ic1653_k, 16
    .lcomm __ic1655_s, 16
    .lcomm __ic1658_k, 16
    .lcomm __ic1660_s, 16
    .lcomm __ic1662_k, 16
    .lcomm __ic1670_k, 16
    .lcomm __ic1674_s, 16
    .lcomm __ic1676_s, 16
    .lcomm __ic1678_s, 16
    .lcomm __ic167_scale, 16
    .lcomm __ic1681_k, 16
    .lcomm __ic1683_s, 16
    .lcomm __ic1688_k, 16
    .lcomm __ic1691_k, 16
    .lcomm __ic1697_k, 16
    .lcomm __ic169_scale, 16
    .lcomm __ic1727_fields, 16
    .lcomm __ic1729_fields, 16
    .lcomm __ic1733_key, 16
    .lcomm __ic1735_fields, 16
    .lcomm __ic1739_key, 16
    .lcomm __ic1741_items, 16
    .lcomm __ic175_coefficient, 16
    .lcomm __ic177_coefficient, 16
    .lcomm __ic17_name, 16
    .lcomm __ic180_scale, 16
    .lcomm __ic182_scale, 16
    .lcomm __ic1843_k, 16
    .lcomm __ic1845_s, 16
    .lcomm __ic1848_k, 16
    .lcomm __ic1850_items, 16
    .lcomm __ic1853_k, 16
    .lcomm __ic1855_fields, 16
    .lcomm __ic1859_k, 16
    .lcomm __ic1861_k, 16
    .lcomm __ic1863_s, 16
    .lcomm __ic1869_value, 16
    .lcomm __ic186_coefficient, 16
    .lcomm __ic1871_key, 16
    .lcomm __ic1880_k, 16
    .lcomm __ic1883_items, 16
    .lcomm __ic1885_items, 16
    .lcomm __ic1889_k, 16
    .lcomm __ic188_scale, 16
    .lcomm __ic1892_fields, 16
    .lcomm __ic1894_fields, 16
    .lcomm __ic1902_value, 16
    .lcomm __ic1904_key, 16
    .lcomm __ic190_scale, 16
    .lcomm __ic1916_ok, 16
    .lcomm __ic1918_i, 16
    .lcomm __ic1920_i, 16
    .lcomm __ic1924_ok, 16
    .lcomm __ic1926_v, 16
    .lcomm __ic1932_ok, 16
    .lcomm __ic1934_i, 16
    .lcomm __ic1938_ok, 16
    .lcomm __ic1940_err, 16
    .lcomm __ic1947_line, 16
    .lcomm __ic1949_col, 16
    .lcomm __ic1951_line, 16
    .lcomm __ic1953_col, 16
    .lcomm __ic195_coefficient, 16
    .lcomm __ic1962_p, 16
    .lcomm __ic1965_j, 16
    .lcomm __ic1967_k, 16
    .lcomm __ic1970_j, 16
    .lcomm __ic1972_k, 16
    .lcomm __ic1974_j, 16
    .lcomm __ic1978_p, 16
    .lcomm __ic1980_r, 16
    .lcomm __ic1982_j, 16
    .lcomm __ic1984_j, 16
    .lcomm __ic1989_p, 16
    .lcomm __ic1991_r, 16
    .lcomm __ic1994_j, 16
    .lcomm __ic1996_k, 16
    .lcomm __ic1999_j, 16
    .lcomm __ic19_b, 16
    .lcomm __ic2001_k, 16
    .lcomm __ic2004_j, 16
    .lcomm __ic2010_p, 16
    .lcomm __ic2012_j, 16
    .lcomm __ic2015_j, 16
    .lcomm __ic2017_k, 16
    .lcomm __ic2019_j, 16
    .lcomm __ic201_scale, 16
    .lcomm __ic2022_k, 16
    .lcomm __ic2024_s, 16
    .lcomm __ic2028_j, 16
    .lcomm __ic2030_k, 16
    .lcomm __ic2033_j, 16
    .lcomm __ic2036_j, 16
    .lcomm __ic203_scale, 16
    .lcomm __ic2043_p, 16
    .lcomm __ic206_coefficient, 16
    .lcomm __ic2073_j, 16
    .lcomm __ic2075_k, 16
    .lcomm __ic2077_j, 16
    .lcomm __ic2079_s, 16
    .lcomm __ic2083_r, 16
    .lcomm __ic2085_j, 16
    .lcomm __ic2087_k, 16
    .lcomm __ic2089_j, 16
    .lcomm __ic2092_k, 16
    .lcomm __ic2094_s, 16
    .lcomm __ic2101_p, 16
    .lcomm __ic2111_p, 16
    .lcomm __ic2124_j, 16
    .lcomm __ic2126_k, 16
    .lcomm __ic2128_j, 16
    .lcomm __ic212_scale, 16
    .lcomm __ic2131_k, 16
    .lcomm __ic2133_s, 16
    .lcomm __ic2137_r, 16
    .lcomm __ic2139_j, 16
    .lcomm __ic2142_k, 16
    .lcomm __ic2144_s, 16
    .lcomm __ic214_scale, 16
    .lcomm __ic2152_r, 16
    .lcomm __ic2154_j, 16
    .lcomm __ic2156_k, 16
    .lcomm __ic2159_j, 16
    .lcomm __ic2161_k, 16
    .lcomm __ic2163_j, 16
    .lcomm __ic2166_k, 16
    .lcomm __ic2168_s, 16
    .lcomm __ic2174__2, 16
    .lcomm __ic2178__0, 16
    .lcomm __ic2180__1, 16
    .lcomm __ic2188_p, 16
    .lcomm __ic218_coefficient, 16
    .lcomm __ic21___fn_id, 16
    .lcomm __ic221_coefficient, 16
    .lcomm __ic2222_j, 16
    .lcomm __ic2224_k, 16
    .lcomm __ic2226_j, 16
    .lcomm __ic2228_k, 16
    .lcomm __ic2236_p, 16
    .lcomm __ic2238_r, 16
    .lcomm __ic223_q, 16
    .lcomm __ic2244_j, 16
    .lcomm __ic2246_k, 16
    .lcomm __ic2248_j, 16
    .lcomm __ic2250_items, 16
    .lcomm __ic2252__2, 16
    .lcomm __ic2254__3, 16
    .lcomm __ic2258__0, 16
    .lcomm __ic2260__1, 16
    .lcomm __ic2263_j, 16
    .lcomm __ic2268_p, 16
    .lcomm __ic226_q, 16
    .lcomm __ic2270_r, 16
    .lcomm __ic2277__2, 16
    .lcomm __ic2279__3, 16
    .lcomm __ic2283__0, 16
    .lcomm __ic2285__1, 16
    .lcomm __ic228_k, 16
    .lcomm __ic2290_p, 16
    .lcomm __ic2296_p, 16
    .lcomm __ic2298_r, 16
    .lcomm __ic2302_j, 16
    .lcomm __ic2307_p, 16
    .lcomm __ic2309_r, 16
    .lcomm __ic230_scale, 16
    .lcomm __ic2313_j, 16
    .lcomm __ic2318_p, 16
    .lcomm __ic2320_r, 16
    .lcomm __ic2326_key, 16
    .lcomm __ic232_scale, 16
    .lcomm __ic2330_p, 16
    .lcomm __ic2332_key, 16
    .lcomm __ic2334_r, 16
    .lcomm __ic2338_value, 16
    .lcomm __ic2342_p, 16
    .lcomm __ic2344_key, 16
    .lcomm __ic2346_r, 16
    .lcomm __ic2351_j, 16
    .lcomm __ic2353_k, 16
    .lcomm __ic2355_j, 16
    .lcomm __ic2357_fields, 16
    .lcomm __ic2359__2, 16
    .lcomm __ic2363__0, 16
    .lcomm __ic2365__1, 16
    .lcomm __ic2368_j, 16
    .lcomm __ic2370_k, 16
    .lcomm __ic2372_j, 16
    .lcomm __ic2374_items, 16
    .lcomm __ic2376__2, 16
    .lcomm __ic2378__3, 16
    .lcomm __ic2382__0, 16
    .lcomm __ic2384__1, 16
    .lcomm __ic2387__0, 16
    .lcomm __ic2389__1, 16
    .lcomm __ic23___env, 16
    .lcomm __ic2468_p, 16
    .lcomm __ic246_scale, 16
    .lcomm __ic2479_scale, 16
    .lcomm __ic2485_coefficient, 16
    .lcomm __ic248_scale, 16
    .lcomm __ic2492_p, 16
    .lcomm __ic2497_coefficient, 16
    .lcomm __ic2499_coefficient, 16
    .lcomm __ic2512_p, 16
    .lcomm __ic2527_p, 16
    .lcomm __ic2532__0, 16
    .lcomm __ic2534__1, 16
    .lcomm __ic2537_k, 16
    .lcomm __ic2540_k, 16
    .lcomm __ic2542_s, 16
    .lcomm __ic2544__0, 16
    .lcomm __ic2546__1, 16
    .lcomm __ic2548__0, 16
    .lcomm __ic2550__1, 16
    .lcomm __ic2552__2, 16
    .lcomm __ic2557_n, 16
    .lcomm __ic2559_j, 16
    .lcomm __ic2579_ok, 16
    .lcomm __ic257_scale, 16
    .lcomm __ic2581_i, 16
    .lcomm __ic2583_i, 16
    .lcomm __ic2587_ok, 16
    .lcomm __ic2589_v, 16
    .lcomm __ic2595_ok, 16
    .lcomm __ic2597_i, 16
    .lcomm __ic259_scale, 16
    .lcomm __ic2601_ok, 16
    .lcomm __ic2603_err, 16
    .lcomm __ic2610_line, 16
    .lcomm __ic2612_col, 16
    .lcomm __ic2614_line, 16
    .lcomm __ic2616_col, 16
    .lcomm __ic2633_must, 16
    .lcomm __ic2635_n, 16
    .lcomm __ic2638_n, 16
    .lcomm __ic2640_j, 16
    .lcomm __ic2645_bare, 16
    .lcomm __ic2647_n, 16
    .lcomm __ic2649_j, 16
    .lcomm __ic2654_bare, 16
    .lcomm __ic2656_n, 16
    .lcomm __ic2673_j, 16
    .lcomm __ic2677_p, 16
    .lcomm __ic2679_r, 16
    .lcomm __ic269_coefficient, 16
    .lcomm __ic271_coefficient, 16
    .lcomm __ic274_scale, 16
    .lcomm __ic276_scale, 16
    .lcomm __ic2_s, 16
    .lcomm __ic4_v, 16
    .lcomm __ic64_r, 16
    .lcomm __ic67_r, 16
    .lcomm __ic69_r, 16
    .lcomm __ic6_r, 16
    .lcomm __ic72_r, 16
    .lcomm __ic76_q, 16
    .lcomm __ic79_q, 16
    .lcomm __ic81_q, 16
    .lcomm __ic8_n, 16
    .lcomm __ic94_r, 16
    .lcomm __ic96_q, 16
    .lcomm __ic98_r, 16
    .balign 8
__k__0:
    .asciz "_0"
    .balign 8
__k__1:
    .asciz "_1"
    .balign 8
__k__2:
    .asciz "_2"
    .balign 8
__k__3:
    .asciz "_3"
    .balign 8
__k___env:
    .asciz "__env"
    .balign 8
__k___fn_id:
    .asciz "__fn_id"
    .balign 8
__k_allocs:
    .asciz "allocs"
    .balign 8
__k_b:
    .asciz "b"
    .balign 8
__k_bare:
    .asciz "bare"
    .balign 8
__k_cap:
    .asciz "cap"
    .balign 8
__k_coefficient:
    .asciz "coefficient"
    .balign 8
__k_col:
    .asciz "col"
    .balign 8
__k_err:
    .asciz "err"
    .balign 8
__k_f:
    .asciz "f"
    .balign 8
__k_fields:
    .asciz "fields"
    .balign 8
__k_i:
    .asciz "i"
    .balign 8
__k_items:
    .asciz "items"
    .balign 8
__k_j:
    .asciz "j"
    .balign 8
__k_k:
    .asciz "k"
    .balign 8
__k_key:
    .asciz "key"
    .balign 8
__k_line:
    .asciz "line"
    .balign 8
__k_must:
    .asciz "must"
    .balign 8
__k_n:
    .asciz "n"
    .balign 8
__k_name:
    .asciz "name"
    .balign 8
__k_ok:
    .asciz "ok"
    .balign 8
__k_p:
    .asciz "p"
    .balign 8
__k_pos:
    .asciz "pos"
    .balign 8
__k_precision:
    .asciz "precision"
    .balign 8
__k_q:
    .asciz "q"
    .balign 8
__k_r:
    .asciz "r"
    .balign 8
__k_s:
    .asciz "s"
    .balign 8
__k_scale:
    .asciz "scale"
    .balign 8
__k_used:
    .asciz "used"
    .balign 8
__k_v:
    .asciz "v"
    .balign 8
__k_value:
    .asciz "value"
    .balign 8
__r_0_7_11:
    .quad __r_0_7_11
    .quad 4
    .balign 8
__r_10_997581896_714850882:
    .quad __r_10_997581896_714850882
    .quad 516
    .quad __k_key
    .quad __k_value
    .balign 8
__r_11_1526304072_1452761678:
    .quad __r_11_1526304072_1452761678
    .quad 1028
    .quad __k_ok
    .quad __k_v
    .quad __k_i
    .quad __k_err
    .balign 8
__r_12_495819389_1851319553:
    .quad __r_12_495819389_1851319553
    .quad 1028
    .quad __k__0
    .quad __k__1
    .quad __k__2
    .quad __k__3
    .balign 8
__r_14_1884819454_538456369:
    .quad __r_14_1884819454_538456369
    .quad 516
    .quad __k___fn_id
    .quad __k___env
    .balign 8
__r_17_927809928_1863881959:
    .quad __r_17_927809928_1863881959
    .quad 1028
    .quad __k_k
    .quad __k_s
    .quad __k_items
    .quad __k_fields
    .balign 8
__r_26_964022068_476212402:
    .quad __r_26_964022068_476212402
    .quad 1540
    .quad __k_ok
    .quad __k_value
    .quad __k_err
    .quad __k_pos
    .quad __k_line
    .quad __k_col
    .balign 8
__r_28_204882192_1987356651:
    .quad __r_28_204882192_1987356651
    .quad 772
    .quad __k_coefficient
    .quad __k_scale
    .quad __k_precision
    .balign 8
__r_2_133533_220477:
    .quad __r_2_133533_220477
    .quad 260
    .quad __k_f
    .balign 8
__r_2_135105_222121:
    .quad __r_2_135105_222121
    .quad 260
    .quad __k_r
    .balign 8
__r_4_162074824_2011234574:
    .quad __r_4_162074824_2011234574
    .quad 516
    .quad __k_n
    .quad __k_j
    .balign 8
__r_4_168819228_2018948770:
    .quad __r_4_168819228_2018948770
    .quad 516
    .quad __k_q
    .quad __k_k
    .balign 8
__r_4_180060731_2031806631:
    .quad __r_4_180060731_2031806631
    .quad 516
    .quad __k_v
    .quad __k_s
    .balign 8
__r_5_2023656938_797577995:
    .quad __r_5_2023656938_797577995
    .quad 260
    .quad __k_name
    .balign 8
__r_6_167082603_1318844599:
    .quad __r_6_167082603_1318844599
    .quad 772
    .quad __k_q
    .quad __k_r
    .quad __k_k
    .balign 8
__r_6_394987793_1421246496:
    .quad __r_6_394987793_1421246496
    .quad 516
    .quad __k__0
    .quad __k__1
    .balign 8
__r_6_689099303_636561406:
    .quad __r_6_689099303_636561406
    .quad 772
    .quad __k_j
    .quad __k_p
    .quad __k_r
    .balign 8
__r_7_1124717674_560473484:
    .quad __r_7_1124717674_560473484
    .quad 516
    .quad __k_b
    .quad __k_name
    .balign 8
__r_9_1196024728_1080212078:
    .quad __r_9_1196024728_1080212078
    .quad 772
    .quad __k__0
    .quad __k__1
    .quad __k__2
    .balign 8
__r_9_1420567106_1931692223:
    .quad __r_9_1420567106_1931692223
    .quad 772
    .quad __k_n
    .quad __k_j
    .quad __k_must
    .balign 8
__r_9_1844470116_822317476:
    .quad __r_9_1844470116_822317476
    .quad 516
    .quad __k_line
    .quad __k_col
    .balign 8
__r_9_283570676_152698997:
    .quad __r_9_283570676_152698997
    .quad 772
    .quad __k_n
    .quad __k_j
    .quad __k_bare
    .balign 8
__r_hs:
    .quad __r_hs
    .quad 772
    .quad __k_used
    .quad __k_cap
    .quad __k_allocs
    .section .text
