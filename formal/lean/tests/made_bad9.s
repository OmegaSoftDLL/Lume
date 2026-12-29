__lambda_1:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
.Ltail___lambda_1:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
.Lloop___lambda_1:
    movq -16(%rbp), %rdi
    movq -24(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb0
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc0
.Lb0:
    call addv
.Lc0:
    movq %rbp, %rsp
    popq %rbp
    ret
__lambda_2:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
.Ltail___lambda_2:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
.Lloop___lambda_2:
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs4
    testq %rdi, %rdi
    jz .Lfs4
    movq (%rdi), %rax
    cmpq __ic3_p(%rip), %rax
    jne .Lfs4
    movq __ic3_p+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx4
.Lfs4:
    leaq __k_p(%rip), %rsi
    leaq __ic3_p(%rip), %rdx
    call __rt_recget_ic
.Lfx4:
    movq %rax, -32(%rbp)
    leaq .Ls_58_1651853104_700544489(%rip), %rdi
    call ctfail
    testb $1, %al
    jnz .Lv2
    call __rt_cond
.Lv2:
    cmpq $1, %rax
    je .Le1
    movq -24(%rbp), %rax
    testb $1, %al
    jz .Lb5
    addq $2, %rax
    jno .Lc5
    subq $2, %rax
.Lb5:
    movq %rax, %rdi
    movq $3, %rsi
    call addv
.Lc5:
    jmp .Lx1
.Le1:
    movq -24(%rbp), %rax
.Lx1:
    movq %rbp, %rsp
    popq %rbp
    ret
__lambda_3:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
.Ltail___lambda_3:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
.Lloop___lambda_3:
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs7
    testq %rdi, %rdi
    jz .Lfs7
    movq (%rdi), %rax
    cmpq __ic6_s(%rip), %rax
    jne .Lfs7
    movq __ic6_s+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx7
.Lfs7:
    leaq __k_s(%rip), %rsi
    leaq __ic6_s(%rip), %rdx
    call __rt_recget_ic
.Lfx7:
    movq %rax, %rdi
    movq -16(%rbp), %rsi
    call ord_at
    pushq %rax
    movq $24, %rdi
    call alloc
    leaq __c_Cons_2(%rip), %rcx
    movq %rcx, (%rax)
    popq %rcx
    movq %rcx, 8(%rax)
    movq -24(%rbp), %rcx
    movq %rcx, 16(%rax)
    movq %rbp, %rsp
    popq %rbp
    ret
__lambda_4:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
.Ltail___lambda_4:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
.Lloop___lambda_4:
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs9
    testq %rdi, %rdi
    jz .Lfs9
    movq (%rdi), %rax
    cmpq __ic8_f(%rip), %rax
    jne .Lfs9
    movq __ic8_f+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx9
.Lfs9:
    leaq __k_f(%rip), %rsi
    leaq __ic8_f(%rip), %rdx
    call __rt_recget_ic
.Lfx9:
    pushq %rax
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs11
    testq %rdi, %rdi
    jz .Lfs11
    movq (%rdi), %rax
    cmpq __ic10_s(%rip), %rax
    jne .Lfs11
    movq __ic10_s+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx11
.Lfs11:
    leaq __k_s(%rip), %rsi
    leaq __ic10_s(%rip), %rdx
    call __rt_recget_ic
.Lfx11:
    movq %rax, %rdi
    movq -16(%rbp), %rsi
    call ord_at
    movq %rax, %rdx
    popq %rdi
    movq -24(%rbp), %rsi
    call __closure_call_2
    movq %rbp, %rsp
    popq %rbp
    ret
__closure_call_2:
    pushq %rbp
    movq %rsp, %rbp
    subq $48, %rsp
.Ltail___closure_call_2:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
.Lloop___closure_call_2:
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs13
    testq %rdi, %rdi
    jz .Lfs13
    movq (%rdi), %rax
    cmpq __ic12___fn_id(%rip), %rax
    jne .Lfs13
    movq __ic12___fn_id+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx13
.Lfs13:
    leaq __k___fn_id(%rip), %rsi
    leaq __ic12___fn_id(%rip), %rdx
    call __rt_recget_ic
.Lfx13:
    movq %rax, -32(%rbp)
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs15
    testq %rdi, %rdi
    jz .Lfs15
    movq (%rdi), %rax
    cmpq __ic14___env(%rip), %rax
    jne .Lfs15
    movq __ic14___env+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx15
.Lfs15:
    leaq __k___env(%rip), %rsi
    leaq __ic14___env(%rip), %rdx
    call __rt_recget_ic
.Lfx15:
    movq %rax, -40(%rbp)
    movq -32(%rbp), %rax
    movq $3, %rsi
    cmpq %rsi, %rax
    je .Lc17
    testb $1, %al
    jnz .Lc17
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc17:
    jne .Le16
    movq -40(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq -24(%rbp), %rdx
    movq %rbp, %rsp
    popq %rbp
    jmp __lambda_1
    jmp .Lx16
.Le16:
    movq -32(%rbp), %rax
    movq $5, %rsi
    cmpq %rsi, %rax
    je .Lc19
    testb $1, %al
    jnz .Lc19
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc19:
    jne .Le18
    movq -40(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq -24(%rbp), %rdx
    movq %rbp, %rsp
    popq %rbp
    jmp __lambda_2
    jmp .Lx18
.Le18:
    movq -32(%rbp), %rax
    movq $11, %rsi
    cmpq %rsi, %rax
    je .Lc21
    testb $1, %al
    jnz .Lc21
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc21:
    jne .Le20
    movq -40(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq -24(%rbp), %rdx
    movq %rbp, %rsp
    popq %rbp
    jmp __lambda_3
    jmp .Lx20
.Le20:
    movq -32(%rbp), %rax
    movq $9, %rsi
    cmpq %rsi, %rax
    je .Lc23
    testb $1, %al
    jnz .Lc23
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc23:
    jne .Le22
    movq -40(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq -24(%rbp), %rdx
    movq %rbp, %rsp
    popq %rbp
    jmp __lambda_4
    jmp .Lx22
.Le22:
    leaq .Ls_58_1651853104_700544489(%rip), %rdi
    call ctfail
.Lx22:
.Lx20:
.Lx18:
.Lx16:
    movq %rbp, %rsp
    popq %rbp
    ret
__rsr___closure_call_2:
    pushq %rbp
    movq %rsp, %rbp
    subq $48, %rsp
.Ltail___rsr___closure_call_2:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
    movq %rcx, -32(%rbp)
.Lloop___rsr___closure_call_2:
    movq -8(%rbp), %rax
    movq %rax, -40(%rbp)
    movq -16(%rbp), %rax
    movq %rax, -48(%rbp)
    movq -40(%rbp), %rax
    movq $3, %rsi
    cmpq %rsi, %rax
    je .Lc25
    testb $1, %al
    jnz .Lc25
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc25:
    jne .Le24
    movq -48(%rbp), %rdi
    movq -24(%rbp), %rsi
    movq -32(%rbp), %rdx
    call __lambda_1
    jmp .Lx24
.Le24:
    movq -40(%rbp), %rax
    movq $5, %rsi
    cmpq %rsi, %rax
    je .Lc27
    testb $1, %al
    jnz .Lc27
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc27:
    jne .Le26
    movq -48(%rbp), %rdi
    movq -24(%rbp), %rsi
    movq -32(%rbp), %rdx
    call __lambda_2
    jmp .Lx26
.Le26:
    movq -40(%rbp), %rax
    movq $7, %rsi
    cmpq %rsi, %rax
    je .Lc29
    testb $1, %al
    jnz .Lc29
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc29:
    jne .Le28
    movq -48(%rbp), %rdi
    movq -24(%rbp), %rsi
    movq -32(%rbp), %rdx
    call __lambda_3
    jmp .Lx28
.Le28:
    movq -40(%rbp), %rax
    movq $9, %rsi
    cmpq %rsi, %rax
    je .Lc31
    testb $1, %al
    jnz .Lc31
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc31:
    jne .Le30
    movq -48(%rbp), %rdi
    movq -24(%rbp), %rsi
    movq -32(%rbp), %rdx
    call __lambda_4
    jmp .Lx30
.Le30:
    leaq .Ls_58_1651853104_700544489(%rip), %rdi
    call ctfail
.Lx30:
.Lx28:
.Lx26:
.Lx24:
    movq %rbp, %rsp
    popq %rbp
    ret
seq_fold:
    pushq %rbp
    movq %rsp, %rbp
    subq $48, %rsp
.Ltail_seq_fold:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
.Lloop_seq_fold:
    movq -24(%rbp), %rax
    testb $7, %al
    jnz .Lrsf39
    testq %rax, %rax
    jz .Lrsf39
    leaq __r_14_1884819454_538456369(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lrsf39
    movq $3, %rax
    jmp .Lrsx39
.Lrsf39:
    movq $1, %rax
.Lrsx39:
    testb $1, %al
    jnz .Lv38
    call __rt_cond
.Lv38:
    cmpq $1, %rax
    je .Le37
    movq -24(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs41
    testq %rdi, %rdi
    jz .Lfs41
    movq (%rdi), %rax
    cmpq __ic40___fn_id(%rip), %rax
    jne .Lfs41
    movq __ic40___fn_id+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx41
.Lfs41:
    leaq __k___fn_id(%rip), %rsi
    leaq __ic40___fn_id(%rip), %rdx
    call __rt_recget_ic
.Lfx41:
    pushq %rax
    movq -24(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs43
    testq %rdi, %rdi
    jz .Lfs43
    movq (%rdi), %rax
    cmpq __ic42___env(%rip), %rax
    jne .Lfs43
    movq __ic42___env+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx43
.Lfs43:
    leaq __k___env(%rip), %rsi
    leaq __ic42___env(%rip), %rdx
    call __rt_recget_ic
.Lfx43:
    movq %rax, %rcx
    popq %rdx
    movq -8(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq %rbp, %rsp
    popq %rbp
    jmp __rsr_seq_fold
    jmp .Lx37
.Le37:
    movq -8(%rbp), %rax
    movq %rax, -48(%rbp)
.Lm44_0:
    movq -48(%rbp), %rax
    leaq __c_Nil_0(%rip), %rcx
    cmpq %rcx, %rax
    jne .Lm44_1
    movq -16(%rbp), %rax
    jmp .Lm44_end
.Lm44_1:
    movq -48(%rbp), %rax
    testb $7, %al
    jnz .Lm44_2
    leaq __c_Cons_2(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm44_2
    movq -48(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -32(%rbp)
    movq -48(%rbp), %rax
    movq 16(%rax), %rax
    movq %rax, -40(%rbp)
    movq -40(%rbp), %rax
    pushq %rax
    movq -24(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq -32(%rbp), %rdx
    call __closure_call_2
    movq %rax, -16(%rbp)
    popq %rax
    movq %rax, -8(%rbp)
    jmp .Lloop_seq_fold
    jmp .Lm44_end
.Lm44_2:
    jmp __rt_no_match
.Lm44_end:
.Lx37:
    movq %rbp, %rsp
    popq %rbp
    ret
__rsr_seq_fold:
    pushq %rbp
    movq %rsp, %rbp
    subq $64, %rsp
.Ltail___rsr_seq_fold:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
    movq %rcx, -32(%rbp)
.Lloop___rsr_seq_fold:
    movq -8(%rbp), %rax
    movq %rax, -56(%rbp)
.Lm45_0:
    movq -56(%rbp), %rax
    leaq __c_Nil_0(%rip), %rcx
    cmpq %rcx, %rax
    jne .Lm45_1
    movq -16(%rbp), %rax
    jmp .Lm45_end
.Lm45_1:
    movq -56(%rbp), %rax
    testb $7, %al
    jnz .Lm45_2
    leaq __c_Cons_2(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm45_2
    movq -56(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -40(%rbp)
    movq -56(%rbp), %rax
    movq 16(%rax), %rax
    movq %rax, -48(%rbp)
    movq -48(%rbp), %rax
    pushq %rax
    movq -24(%rbp), %rdi
    movq -32(%rbp), %rsi
    movq -16(%rbp), %rdx
    movq -40(%rbp), %rcx
    call __rsr___closure_call_2
    movq %rax, -16(%rbp)
    popq %rax
    movq %rax, -8(%rbp)
    jmp .Lloop___rsr_seq_fold
    jmp .Lm45_end
.Lm45_2:
    jmp __rt_no_match
.Lm45_end:
    movq %rbp, %rsp
    popq %rbp
    ret
seq_sum:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_seq_sum:
    movq %rdi, -8(%rbp)
.Lloop_seq_sum:
    movq -8(%rbp), %rdi
    call __lume_bool
    pushq %rax
    leaq __r_0_7_11(%rip), %rax
    movq %rax, %rcx
    popq %rdi
    movq $1, %rsi
    movq $3, %rdx
    call __rsr_seq_fold
    movq %rbp, %rsp
    popq %rbp
    ret
seq_loop:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
.Ltail_seq_loop:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
    movq %rcx, -32(%rbp)
.Lloop_seq_loop:
    movq -32(%rbp), %rax
    testb $7, %al
    jnz .Lrsf87
    testq %rax, %rax
    jz .Lrsf87
    leaq __r_14_1884819454_538456369(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lrsf87
    movq $3, %rax
    jmp .Lrsx87
.Lrsf87:
    movq $1, %rax
.Lrsx87:
    testb $1, %al
    jnz .Lv86
    call __rt_cond
.Lv86:
    cmpq $1, %rax
    je .Le85
    movq -32(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs89
    testq %rdi, %rdi
    jz .Lfs89
    movq (%rdi), %rax
    cmpq __ic88___fn_id(%rip), %rax
    jne .Lfs89
    movq __ic88___fn_id+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx89
.Lfs89:
    leaq __k___fn_id(%rip), %rsi
    leaq __ic88___fn_id(%rip), %rdx
    call __rt_recget_ic
.Lfx89:
    pushq %rax
    movq -32(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs91
    testq %rdi, %rdi
    jz .Lfs91
    movq (%rdi), %rax
    cmpq __ic90___env(%rip), %rax
    jne .Lfs91
    movq __ic90___env+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx91
.Lfs91:
    leaq __k___env(%rip), %rsi
    leaq __ic90___env(%rip), %rdx
    call __rt_recget_ic
.Lfx91:
    movq %rax, %r8
    popq %rcx
    movq -8(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq -24(%rbp), %rdx
    movq %rbp, %rsp
    popq %rbp
    jmp __rsr_seq_loop
    jmp .Lx85
.Le85:
    movq -8(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb93
    cmpq %rsi, %rdi
    jmp .Lc93
.Lb93:
    call cmpv
    cmpq $0, %rax
.Lc93:
    jl .Le92
    movq -24(%rbp), %rax
    jmp .Lx92
.Le92:
    movq -8(%rbp), %rax
    testb $1, %al
    jz .Lb94
    addq $2, %rax
    jno .Lc94
    subq $2, %rax
.Lb94:
    movq %rax, %rdi
    movq $3, %rsi
    call addv
.Lc94:
    pushq %rax
    movq -32(%rbp), %rdi
    movq -8(%rbp), %rsi
    movq -24(%rbp), %rdx
    call __closure_call_2
    movq %rax, -24(%rbp)
    popq %rax
    movq %rax, -8(%rbp)
    jmp .Lloop_seq_loop
.Lx92:
.Lx85:
    movq %rbp, %rsp
    popq %rbp
    ret
__rsr_seq_loop:
    pushq %rbp
    movq %rsp, %rbp
    subq $48, %rsp
    subq $48, %rsp
    movq %r15, -56(%rbp)
    movq %r14, -64(%rbp)
    movq %r13, -72(%rbp)
    movq %r12, -80(%rbp)
    movq %rbx, -88(%rbp)
.Lguard___rsr_seq_loop:
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lgen___rsr_seq_loop
.Ltail___rsr_seq_loop:
    movq %rdi, -8(%rbp)
    movq %rdi, %rbx
    movq %rsi, -16(%rbp)
    movq %rsi, %r13
    movq %rdx, -24(%rbp)
    movq %rdx, %r12
    movq %rcx, -32(%rbp)
    movq %rcx, %r14
    movq %r8, -40(%rbp)
    movq %r8, %r15
.Lloop___rsr_seq_loop:
    movq %rbx, %rdi
    movq %r13, %rsi
    cmpq %rsi, %rdi
    jge .LtZq95
    movq %rbx, %rax
    addq $2, %rax
    jo .LoZq97
    pushq %rax
    movq %r14, %rdi
    movq %r15, %rsi
    movq %rbx, %rdx
    movq %r12, %rcx
    call __rsr___closure_call_2
    movq %rax, -24(%rbp)
    movq %rax, %r12
    popq %rax
    movq %rax, -8(%rbp)
    movq %rax, %rbx
    jmp .Lloop___rsr_seq_loop
    jmp .LxZq95
.LtZq95:
    movq %r12, %rax
.LxZq95:
    movq -56(%rbp), %r15
    movq -64(%rbp), %r14
    movq -72(%rbp), %r13
    movq -80(%rbp), %r12
    movq -88(%rbp), %rbx
    movq %rbp, %rsp
    popq %rbp
    ret
.LoZq97:
    subq $2, %rax
.LbZq97:
    movq %rax, %rdi
    movq $3, %rsi
    call addv
    jmp .Lc97
.Lreload___rsr_seq_loop:
    movq %rbx, %rdi
    movq %r13, %rsi
    movq %r12, %rdx
    movq %r14, %rcx
    movq %r15, %r8
    jmp .Lguard___rsr_seq_loop
.Lgen___rsr_seq_loop:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
    movq %rcx, -32(%rbp)
    movq %r8, -40(%rbp)
.Lgloop___rsr_seq_loop:
    movq -8(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb96
    cmpq %rsi, %rdi
    jmp .Lc96
.Lb96:
    call cmpv
    cmpq $0, %rax
.Lc96:
    jl .Le95
    movq -24(%rbp), %rax
    jmp .Lx95
.Le95:
    movq -8(%rbp), %rax
    testb $1, %al
    jz .Lb97
    addq $2, %rax
    jno .Lc97
    subq $2, %rax
.Lb97:
    movq %rax, %rdi
    movq $3, %rsi
    call addv
.Lc97:
    pushq %rax
    movq -32(%rbp), %rdi
    movq -40(%rbp), %rsi
    movq -8(%rbp), %rdx
    movq -24(%rbp), %rcx
    call __rsr___closure_call_2
    movq %rax, -24(%rbp)
    popq %rax
    movq %rax, -8(%rbp)
    jmp .Lgloop___rsr_seq_loop
.Lx95:
    movq -56(%rbp), %r15
    movq -64(%rbp), %r14
    movq -72(%rbp), %r13
    movq -80(%rbp), %r12
    movq -88(%rbp), %rbx
    movq %rbp, %rsp
    popq %rbp
    ret
seq_loop_down:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
.Ltail_seq_loop_down:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
    movq %rcx, -32(%rbp)
.Lloop_seq_loop_down:
    movq -32(%rbp), %rax
    testb $7, %al
    jnz .Lrsf100
    testq %rax, %rax
    jz .Lrsf100
    leaq __r_14_1884819454_538456369(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lrsf100
    movq $3, %rax
    jmp .Lrsx100
.Lrsf100:
    movq $1, %rax
.Lrsx100:
    testb $1, %al
    jnz .Lv99
    call __rt_cond
.Lv99:
    cmpq $1, %rax
    je .Le98
    movq -32(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs102
    testq %rdi, %rdi
    jz .Lfs102
    movq (%rdi), %rax
    cmpq __ic101___fn_id(%rip), %rax
    jne .Lfs102
    movq __ic101___fn_id+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx102
.Lfs102:
    leaq __k___fn_id(%rip), %rsi
    leaq __ic101___fn_id(%rip), %rdx
    call __rt_recget_ic
.Lfx102:
    pushq %rax
    movq -32(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs104
    testq %rdi, %rdi
    jz .Lfs104
    movq (%rdi), %rax
    cmpq __ic103___env(%rip), %rax
    jne .Lfs104
    movq __ic103___env+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx104
.Lfs104:
    leaq __k___env(%rip), %rsi
    leaq __ic103___env(%rip), %rdx
    call __rt_recget_ic
.Lfx104:
    movq %rax, %r8
    popq %rcx
    movq -8(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq -24(%rbp), %rdx
    movq %rbp, %rsp
    popq %rbp
    jmp __rsr_seq_loop_down
    jmp .Lx98
.Le98:
    movq -16(%rbp), %rdi
    movq -8(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb106
    cmpq %rsi, %rdi
    jmp .Lc106
.Lb106:
    call cmpv
    cmpq $0, %rax
.Lc106:
    jg .Le105
    movq -24(%rbp), %rax
    jmp .Lx105
.Le105:
    movq -16(%rbp), %rax
    testb $1, %al
    jz .Lb107
    subq $2, %rax
    jno .Lc107
    addq $2, %rax
.Lb107:
    movq %rax, %rdi
    movq $3, %rsi
    call __rt_sub
.Lc107:
    pushq %rax
    movq -16(%rbp), %rax
    testb $1, %al
    jz .Lb108
    subq $2, %rax
    jno .Lc108
    addq $2, %rax
.Lb108:
    movq %rax, %rdi
    movq $3, %rsi
    call __rt_sub
.Lc108:
    movq %rax, %rsi
    movq -32(%rbp), %rdi
    movq -24(%rbp), %rdx
    call __closure_call_2
    movq %rax, -24(%rbp)
    popq %rax
    movq %rax, -16(%rbp)
    jmp .Lloop_seq_loop_down
.Lx105:
.Lx98:
    movq %rbp, %rsp
    popq %rbp
    ret
__rsr_seq_loop_down:
    pushq %rbp
    movq %rsp, %rbp
    subq $48, %rsp
    subq $48, %rsp
    movq %r15, -56(%rbp)
    movq %r14, -64(%rbp)
    movq %r13, -72(%rbp)
    movq %r12, -80(%rbp)
    movq %rbx, -88(%rbp)
.Lguard___rsr_seq_loop_down:
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lgen___rsr_seq_loop_down
.Ltail___rsr_seq_loop_down:
    movq %rdi, -8(%rbp)
    movq %rdi, %r13
    movq %rsi, -16(%rbp)
    movq %rsi, %rbx
    movq %rdx, -24(%rbp)
    movq %rdx, %r12
    movq %rcx, -32(%rbp)
    movq %rcx, %r14
    movq %r8, -40(%rbp)
    movq %r8, %r15
.Lloop___rsr_seq_loop_down:
    movq %rbx, %rdi
    movq %r13, %rsi
    cmpq %rsi, %rdi
    jle .LtZq109
    movq %rbx, %rax
    subq $2, %rax
    jo .LoZq111
    pushq %rax
    movq %rbx, %rax
    subq $2, %rax
    jo .LoZq112
    movq %rax, %rdx
    movq %r14, %rdi
    movq %r15, %rsi
    movq %r12, %rcx
    call __rsr___closure_call_2
    movq %rax, -24(%rbp)
    movq %rax, %r12
    popq %rax
    movq %rax, -16(%rbp)
    movq %rax, %rbx
    jmp .Lloop___rsr_seq_loop_down
    jmp .LxZq109
.LtZq109:
    movq %r12, %rax
.LxZq109:
    movq -56(%rbp), %r15
    movq -64(%rbp), %r14
    movq -72(%rbp), %r13
    movq -80(%rbp), %r12
    movq -88(%rbp), %rbx
    movq %rbp, %rsp
    popq %rbp
    ret
.LoZq111:
    addq $2, %rax
.LbZq111:
    movq %rax, %rdi
    movq $3, %rsi
    call __rt_sub
    jmp .Lc111
.LoZq112:
    addq $2, %rax
.LbZq112:
    movq %rax, %rdi
    movq $3, %rsi
    call __rt_sub
    jmp .Lc112
.Lreload___rsr_seq_loop_down:
    movq %r13, %rdi
    movq %rbx, %rsi
    movq %r12, %rdx
    movq %r14, %rcx
    movq %r15, %r8
    jmp .Lguard___rsr_seq_loop_down
.Lgen___rsr_seq_loop_down:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
    movq %rcx, -32(%rbp)
    movq %r8, -40(%rbp)
.Lgloop___rsr_seq_loop_down:
    movq -16(%rbp), %rdi
    movq -8(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb110
    cmpq %rsi, %rdi
    jmp .Lc110
.Lb110:
    call cmpv
    cmpq $0, %rax
.Lc110:
    jg .Le109
    movq -24(%rbp), %rax
    jmp .Lx109
.Le109:
    movq -16(%rbp), %rax
    testb $1, %al
    jz .Lb111
    subq $2, %rax
    jno .Lc111
    addq $2, %rax
.Lb111:
    movq %rax, %rdi
    movq $3, %rsi
    call __rt_sub
.Lc111:
    pushq %rax
    movq -16(%rbp), %rax
    testb $1, %al
    jz .Lb112
    subq $2, %rax
    jno .Lc112
    addq $2, %rax
.Lb112:
    movq %rax, %rdi
    movq $3, %rsi
    call __rt_sub
.Lc112:
    movq %rax, %rdx
    movq -32(%rbp), %rdi
    movq -40(%rbp), %rsi
    movq -24(%rbp), %rcx
    call __rsr___closure_call_2
    movq %rax, -24(%rbp)
    popq %rax
    movq %rax, -16(%rbp)
    jmp .Lgloop___rsr_seq_loop_down
.Lx109:
    movq -56(%rbp), %r15
    movq -64(%rbp), %r14
    movq -72(%rbp), %r13
    movq -80(%rbp), %r12
    movq -88(%rbp), %rbx
    movq %rbp, %rsp
    popq %rbp
    ret
seq_bytes:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_seq_bytes:
    movq %rdi, -8(%rbp)
.Lloop_seq_bytes:
    movq -8(%rbp), %rdi
    call count
    pushq %rax
    movq -8(%rbp), %rdi
    call __lume_bool
    pushq %rax
    movq $16, %rdi
    call alloc
    leaq __r_2_135236_222258(%rip), %rcx
    movq %rcx, (%rax)
    popq %rcx
    movq %rcx, 8(%rax)
    movq %rax, %r8
    popq %rsi
    movq $1, %rdi
    leaq __c_Nil_0(%rip), %rdx
    movq $7, %rcx
    call __rsr_seq_loop_down
    movq %rbp, %rsp
    popq %rbp
    ret
seq_str_fold:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
.Ltail_seq_str_fold:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
.Lloop_seq_str_fold:
    movq -8(%rbp), %rdi
    call count
    pushq %rax
    movq -16(%rbp), %rdi
    call __lume_bool
    pushq %rax
    movq -8(%rbp), %rdi
    call __lume_bool
    pushq %rax
    movq -24(%rbp), %rdi
    call __lume_bool
    pushq %rax
    movq $24, %rdi
    call alloc
    leaq __r_4_173314755_2024090791(%rip), %rcx
    movq %rcx, (%rax)
    popq %rcx
    movq %rcx, 16(%rax)
    popq %rcx
    movq %rcx, 8(%rax)
    movq %rax, %r8
    popq %rdx
    popq %rsi
    movq $1, %rdi
    movq $9, %rcx
    call __rsr_seq_loop
    movq %rbp, %rsp
    popq %rbp
    ret
.Ls_58_1651853104_700544489:
    .quad 14849
    .asciz "lume: this value is not a function of that many arguments\n"
    .balign 8
__c_Cons_2:
    .quad __c_Cons_2
    .quad 514
    .asciz "Cons"
    .balign 8
__c_Nil_0:
    .quad __c_Nil_0
    .quad 2
    .asciz "Nil"
    .lcomm __ic101___fn_id, 16
    .lcomm __ic103___env, 16
    .lcomm __ic10_s, 16
    .lcomm __ic12___fn_id, 16
    .lcomm __ic14___env, 16
    .lcomm __ic3_p, 16
    .lcomm __ic40___fn_id, 16
    .lcomm __ic42___env, 16
    .lcomm __ic6_s, 16
    .lcomm __ic88___fn_id, 16
    .lcomm __ic8_f, 16
    .lcomm __ic90___env, 16
    .balign 8
__k___env:
    .asciz "__env"
    .balign 8
__k___fn_id:
    .asciz "__fn_id"
    .balign 8
__k_a:
    .asciz "a"
    .balign 8
__k_b:
    .asciz "b"
    .balign 8
__k_f:
    .asciz "f"
    .balign 8
__k_p:
    .asciz "p"
    .balign 8
__k_s:
    .asciz "s"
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
__r_2_134843_221847:
    .quad __r_2_134843_221847
    .quad 260
    .quad __k_p
    .balign 8
__r_2_135236_222258:
    .quad __r_2_135236_222258
    .quad 260
    .quad __k_s
    .balign 8
__r_4_132848593_1977805889:
    .quad __r_4_132848593_1977805889
    .quad 516
    .quad __k_a
    .quad __k_b
    .balign 8
__r_4_173314755_2024090791:
    .quad __r_4_173314755_2024090791
    .quad 516
    .quad __k_s
    .quad __k_f
    .section .text
