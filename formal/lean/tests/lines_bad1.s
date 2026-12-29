
sm_put32:
    pushq %rbp
    movq %rsp, %rbp
    subq $64, %rsp
.Ltail_sm_put32:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
.Lloop_sm_put32:
    movq -24(%rbp), %rax
    movq %rax, -40(%rbp)
    movq -16(%rbp), %rax
    movq %rax, -48(%rbp)
    movq -8(%rbp), %rax
    movq %rax, -56(%rbp)
    movq $1, %rdi
    movq $11, %rsi
    movq -40(%rbp), %rdx
    movq -48(%rbp), %rcx
    movq -56(%rbp), %r8
    call __fn_sm_put32_1__f124_4
    movq %rax, -32(%rbp)
    movq $1, %rax
    movq %rbp, %rsp
    popq %rbp
    ret
__fn_sm_put32_1__f124_4:
    pushq %rbp
    movq %rsp, %rbp
    subq $80, %rsp
    subq $48, %rsp
    movq %r15, -88(%rbp)
    movq %r14, -96(%rbp)
    movq %r13, -104(%rbp)
    movq %r12, -112(%rbp)
    movq %rbx, -120(%rbp)
.Lguard___fn_sm_put32_1__f124_4:
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lgen___fn_sm_put32_1__f124_4
.Ltail___fn_sm_put32_1__f124_4:
    movq %rdi, -8(%rbp)
    movq %rdi, %rbx
    movq %rsi, -16(%rbp)
    movq %rsi, %r12
    movq %rdx, -24(%rbp)
    movq %rdx, %r13
    movq %rcx, -32(%rbp)
    movq %rcx, %r14
    movq %r8, -40(%rbp)
    movq %r8, %r15
.Lloop___fn_sm_put32_1__f124_4:
    movq %r13, %rax
    movq %rax, -48(%rbp)
    movq %r14, %rax
    movq %rax, -56(%rbp)
    movq %r15, %rax
    movq %rax, -64(%rbp)
    movq %rbx, %rdi
    movq %r12, %rsi
    cmpq %rsi, %rdi
    jge .LeZq569
    movq %rbx, %rax
    movq %rax, -72(%rbp)
    movq -56(%rbp), %rdi
    movq -72(%rbp), %rsi
    movq %rdi, %rax
    testb $1, %al
    jz .LbZq571
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jo .LbZq571
    pushq %rax
    movq -48(%rbp), %rax
    pushq %rax
    movq $17, %rdi
    movq -72(%rbp), %rsi
    movq %rdi, %rax
    sarq $1, %rax
    leaq -1(%rsi), %rcx
    imulq %rcx, %rax
    jo .LbZq574
    incq %rax
    movq %rax, %rcx
    popq %rax
    movq %rax, %rdx
    andq %rcx, %rdx
    testb $1, %dl
    jz .LbvZq573
    sarq $1, %rax
    sarq $1, %rcx
    cmpq $63, %rcx
    jg __rt_shc
    cmpq $0, %rcx
    jl __rt_shc
    sarq %cl, %rax
    movq %rax, %rdi
    call mkint
    jmp .LbdZq573
.LbvZq573:
    call __rt_un2
    cmpq $63, %rcx
    jg __rt_shc
    cmpq $0, %rcx
    jl __rt_shc
    sarq %cl, %rax
    movq %rax, %rdi
    call mkint
.LbdZq573:
    movq $511, %rcx
    movq %rax, %rdx
    andq %rcx, %rdx
    testb $1, %dl
    jz .LbvZq572
    sarq $1, %rax
    sarq $1, %rcx
    andq %rcx, %rax
    movq %rax, %rdi
    call mkint
    jmp .LbdZq572
.LbvZq572:
    call __rt_un2
    andq %rcx, %rax
    movq %rax, %rdi
    call mkint
.LbdZq572:
    movq %rax, %rdx
    popq %rsi
    movq -64(%rbp), %rdi
    movq %rsi, %rax
    sarq $1, %rax
    js .LbZq575
    testq %rdi, %rdi
    jz .LbZq575
    testq $7, %rdi
    jnz .LbZq575
    cmpb $15, (%rdi)
    jne .LbZq575
    movq (%rdi), %rcx
    shrq $8, %rcx
    cmpq %rcx, %rax
    jge .LbZq575
    movq %rdx, %r11
    sarq $1, %r11
    jnc .LbZq575
    testq %r11, %r11
    js .LbZq575
    cmpq $255, %r11
    jg .LbZq575
    movq %rax, %rcx
    movq %r11, %rax
    movb %al, 8(%rdi,%rcx)
    movq %rdi, %rax
.LcZq575:
    movq %rax, -80(%rbp)
    movq %rbx, %rax
    addq $2, %rax
    jo .LoZq576
    movq %rax, -8(%rbp)
    movq %rax, %rbx
    jmp .Lloop___fn_sm_put32_1__f124_4
    jmp .LxZq569
.LeZq569:
    movq $1, %rax
.LxZq569:
    movq -88(%rbp), %r15
    movq -96(%rbp), %r14
    movq -104(%rbp), %r13
    movq -112(%rbp), %r12
    movq -120(%rbp), %rbx
    movq %rbp, %rsp
    popq %rbp
    ret
.LbZq571:
    call addv
    jmp .Lc571
.LbZq574:
    call __rt_mul
    jmp .Lc574
.LbZq575:
    call buf_set
    jmp .LcZq575
.LoZq576:
    subq $2, %rax
.LbZq576:
    movq %rax, %rdi
    movq $3, %rsi
    call addv
    jmp .Lc576
.Lreload___fn_sm_put32_1__f124_4:
    movq %rbx, %rdi
    movq %r12, %rsi
    movq %r13, %rdx
    movq %r14, %rcx
    movq %r15, %r8
    jmp .Lguard___fn_sm_put32_1__f124_4
.Lgen___fn_sm_put32_1__f124_4:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
    movq %rcx, -32(%rbp)
    movq %r8, -40(%rbp)
.Lgloop___fn_sm_put32_1__f124_4:
    movq -24(%rbp), %rax
    movq %rax, -48(%rbp)
    movq -32(%rbp), %rax
    movq %rax, -56(%rbp)
    movq -40(%rbp), %rax
    movq %rax, -64(%rbp)
    movq -8(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb570
    cmpq %rsi, %rdi
    jmp .Lc570
.Lb570:
    call cmpv
    cmpq $0, %rax
.Lc570:
    jge .Le569
    movq -8(%rbp), %rax
    movq %rax, -72(%rbp)
    movq -56(%rbp), %rdi
    movq -72(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb571
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc571
.Lb571:
    call addv
.Lc571:
    pushq %rax
    movq -48(%rbp), %rax
    pushq %rax
    movq $17, %rdi
    movq -72(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb574
    movq %rdi, %rax
    sarq $1, %rax
    leaq -1(%rsi), %rcx
    imulq %rcx, %rax
    jo .Lb574
    incq %rax
    jmp .Lc574
.Lb574:
    call __rt_mul
.Lc574:
    movq %rax, %rcx
    popq %rax
    movq %rax, %rdx
    andq %rcx, %rdx
    testb $1, %dl
    jz .Lbv573
    sarq $1, %rax
    sarq $1, %rcx
    cmpq $63, %rcx
    jg __rt_shc
    cmpq $0, %rcx
    jl __rt_shc
    sarq %cl, %rax
    movq %rax, %rdi
    call mkint
    jmp .Lbd573
.Lbv573:
    call __rt_un2
    cmpq $63, %rcx
    jg __rt_shc
    cmpq $0, %rcx
    jl __rt_shc
    sarq %cl, %rax
    movq %rax, %rdi
    call mkint
.Lbd573:
    movq $511, %rcx
    movq %rax, %rdx
    andq %rcx, %rdx
    testb $1, %dl
    jz .Lbv572
    sarq $1, %rax
    sarq $1, %rcx
    andq %rcx, %rax
    movq %rax, %rdi
    call mkint
    jmp .Lbd572
.Lbv572:
    call __rt_un2
    andq %rcx, %rax
    movq %rax, %rdi
    call mkint
.Lbd572:
    movq %rax, %rdx
    popq %rsi
    movq -64(%rbp), %rdi
    movq %rsi, %rax
    testb $1, %al
    jz .Lb575
    sarq $1, %rax
    js .Lb575
    testq %rdi, %rdi
    jz .Lb575
    testq $7, %rdi
    jnz .Lb575
    cmpb $15, (%rdi)
    jne .Lb575
    movq (%rdi), %rcx
    shrq $8, %rcx
    cmpq %rcx, %rax
    jge .Lb575
    movq %rdx, %r11
    sarq $1, %r11
    jnc .Lb575
    testq %r11, %r11
    js .Lb575
    cmpq $255, %r11
    jg .Lb575
    movq %rax, %rcx
    movq %r11, %rax
    movb %al, 8(%rdi,%rcx)
    movq %rdi, %rax
    jmp .Lc575
.Lb575:
    call buf_set
.Lc575:
    movq %rax, -80(%rbp)
    movq -8(%rbp), %rax
    testb $1, %al
    jz .Lb576
    addq $2, %rax
    jno .Lc576
    subq $2, %rax
.Lb576:
    movq %rax, %rdi
    movq $3, %rsi
    call addv
.Lc576:
    movq %rax, -8(%rbp)
    jmp .Lgloop___fn_sm_put32_1__f124_4
    jmp .Lx569
.Le569:
    movq $1, %rax
.Lx569:
    movq -88(%rbp), %r15
    movq -96(%rbp), %r14
    movq -104(%rbp), %r13
    movq -112(%rbp), %r12
    movq -120(%rbp), %rbx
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
    cmpq __ic10_b(%rip), %rax
    jne .Lfs11
    movq __ic10_b+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx11
.Lfs11:
    leaq __k_b(%rip), %rsi
    leaq __ic10_b(%rip), %rdx
    call __rt_recget_ic
.Lfx11:
    pushq %rax
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs13
    testq %rdi, %rdi
    jz .Lfs13
    movq (%rdi), %rax
    cmpq __ic12_self(%rip), %rax
    jne .Lfs13
    movq __ic12_self+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx13
.Lfs13:
    leaq __k_self(%rip), %rsi
    leaq __ic12_self(%rip), %rdx
    call __rt_recget_ic
.Lfx13:
    movq %rax, %rdi
    testq $7, %rdi
    jnz .Lfs15
    testq %rdi, %rdi
    jz .Lfs15
    movq (%rdi), %rax
    cmpq __ic14_me(%rip), %rax
    jne .Lfs15
    movq __ic14_me+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx15
.Lfs15:
    leaq __k_me(%rip), %rsi
    leaq __ic14_me(%rip), %rdx
    call __rt_recget_ic
.Lfx15:
    movq %rax, %rsi
    popq %rdi
    call sm_read
    movq %rax, %rsi
    popq %rdi
    call __closure_call_1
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
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs17
    testq %rdi, %rdi
    jz .Lfs17
    movq (%rdi), %rax
    cmpq __ic16_b(%rip), %rax
    jne .Lfs17
    movq __ic16_b+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx17
.Lfs17:
    leaq __k_b(%rip), %rsi
    leaq __ic16_b(%rip), %rdx
    call __rt_recget_ic
.Lfx17:
    pushq %rax
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs19
    testq %rdi, %rdi
    jz .Lfs19
    movq (%rdi), %rax
    cmpq __ic18_self(%rip), %rax
    jne .Lfs19
    movq __ic18_self+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx19
.Lfs19:
    leaq __k_self(%rip), %rsi
    leaq __ic18_self(%rip), %rdx
    call __rt_recget_ic
.Lfx19:
    movq %rax, %rdi
    testq $7, %rdi
    jnz .Lfs21
    testq %rdi, %rdi
    jz .Lfs21
    movq (%rdi), %rax
    cmpq __ic20_me(%rip), %rax
    jne .Lfs21
    movq __ic20_me+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx21
.Lfs21:
    leaq __k_me(%rip), %rsi
    leaq __ic20_me(%rip), %rdx
    call __rt_recget_ic
.Lfx21:
    movq %rax, %rsi
    popq %rdi
    call sm_give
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
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs23
    testq %rdi, %rdi
    jz .Lfs23
    movq (%rdi), %rax
    cmpq __ic22_b(%rip), %rax
    jne .Lfs23
    movq __ic22_b+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx23
.Lfs23:
    leaq __k_b(%rip), %rsi
    leaq __ic22_b(%rip), %rdx
    call __rt_recget_ic
.Lfx23:
    pushq %rax
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs25
    testq %rdi, %rdi
    jz .Lfs25
    movq (%rdi), %rax
    cmpq __ic24_self(%rip), %rax
    jne .Lfs25
    movq __ic24_self+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx25
.Lfs25:
    leaq __k_self(%rip), %rsi
    leaq __ic24_self(%rip), %rdx
    call __rt_recget_ic
.Lfx25:
    movq %rax, %rdi
    testq $7, %rdi
    jnz .Lfs27
    testq %rdi, %rdi
    jz .Lfs27
    movq (%rdi), %rax
    cmpq __ic26_me(%rip), %rax
    jne .Lfs27
    movq __ic26_me+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx27
.Lfs27:
    leaq __k_me(%rip), %rsi
    leaq __ic26_me(%rip), %rdx
    call __rt_recget_ic
.Lfx27:
    pushq %rax
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs29
    testq %rdi, %rdi
    jz .Lfs29
    movq (%rdi), %rax
    cmpq __ic28_f(%rip), %rax
    jne .Lfs29
    movq __ic28_f+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx29
.Lfs29:
    leaq __k_f(%rip), %rsi
    leaq __ic28_f(%rip), %rdx
    call __rt_recget_ic
.Lfx29:
    movq %rax, %rdx
    popq %rsi
    popq %rdi
    call sm_change
    movq %rbp, %rsp
    popq %rbp
    ret
__lambda_7:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail___lambda_7:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop___lambda_7:
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs31
    testq %rdi, %rdi
    jz .Lfs31
    movq (%rdi), %rax
    cmpq __ic30_b(%rip), %rax
    jne .Lfs31
    movq __ic30_b+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx31
.Lfs31:
    leaq __k_b(%rip), %rsi
    leaq __ic30_b(%rip), %rdx
    call __rt_recget_ic
.Lfx31:
    pushq %rax
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs33
    testq %rdi, %rdi
    jz .Lfs33
    movq (%rdi), %rax
    cmpq __ic32_self(%rip), %rax
    jne .Lfs33
    movq __ic32_self+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx33
.Lfs33:
    leaq __k_self(%rip), %rsi
    leaq __ic32_self(%rip), %rdx
    call __rt_recget_ic
.Lfx33:
    movq %rax, %rdi
    testq $7, %rdi
    jnz .Lfs35
    testq %rdi, %rdi
    jz .Lfs35
    movq (%rdi), %rax
    cmpq __ic34_me(%rip), %rax
    jne .Lfs35
    movq __ic34_me+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx35
.Lfs35:
    leaq __k_me(%rip), %rsi
    leaq __ic34_me(%rip), %rdx
    call __rt_recget_ic
.Lfx35:
    movq %rax, %rsi
    popq %rdi
    call sm_give
    movq %rbp, %rsp
    popq %rbp
    ret
__lambda_8:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail___lambda_8:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop___lambda_8:
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs37
    testq %rdi, %rdi
    jz .Lfs37
    movq (%rdi), %rax
    cmpq __ic36_value(%rip), %rax
    jne .Lfs37
    movq __ic36_value+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx37
.Lfs37:
    leaq __k_value(%rip), %rsi
    leaq __ic36_value(%rip), %rdx
    call __rt_recget_ic
.Lfx37:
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
    jnz .Lfs39
    testq %rdi, %rdi
    jz .Lfs39
    movq (%rdi), %rax
    cmpq __ic38___fn_id(%rip), %rax
    jne .Lfs39
    movq __ic38___fn_id+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx39
.Lfs39:
    leaq __k___fn_id(%rip), %rsi
    leaq __ic38___fn_id(%rip), %rdx
    call __rt_recget_ic
.Lfx39:
    movq %rax, -24(%rbp)
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs41
    testq %rdi, %rdi
    jz .Lfs41
    movq (%rdi), %rax
    cmpq __ic40___env(%rip), %rax
    jne .Lfs41
    movq __ic40___env+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx41
.Lfs41:
    leaq __k___env(%rip), %rsi
    leaq __ic40___env(%rip), %rdx
    call __rt_recget_ic
.Lfx41:
    movq %rax, -32(%rbp)
    movq -24(%rbp), %rax
    testb $1, %al
    jz .Lb43
    cmpq $11, %rax
    jmp .Lc43
.Lb43:
    movq %rax, %rdi
    movq $11, %rsi
    call cmpv
    cmpq $0, %rax
.Lc43:
    jge .Le42
    movq -24(%rbp), %rax
    movq $3, %rsi
    cmpq %rsi, %rax
    je .Lc45
    testb $1, %al
    jnz .Lc45
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc45:
    jne .Le44
    movq -32(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq %rbp, %rsp
    popq %rbp
    jmp __lambda_1
    jmp .Lx44
.Le44:
    movq -24(%rbp), %rax
    movq $5, %rsi
    cmpq %rsi, %rax
    je .Lc47
    testb $1, %al
    jnz .Lc47
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc47:
    jne .Le46
    movq -32(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq %rbp, %rsp
    popq %rbp
    jmp __lambda_2
    jmp .Lx46
.Le46:
    movq -24(%rbp), %rax
    movq $7, %rsi
    cmpq %rsi, %rax
    je .Lc49
    testb $1, %al
    jnz .Lc49
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc49:
    jne .Le48
    movq -32(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq %rbp, %rsp
    popq %rbp
    jmp __lambda_3
    jmp .Lx48
.Le48:
    movq -24(%rbp), %rax
    movq $9, %rsi
    cmpq %rsi, %rax
    je .Lc51
    testb $1, %al
    jnz .Lc51
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc51:
    jne .Le50
    movq -32(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq %rbp, %rsp
    popq %rbp
    jmp __lambda_4
    jmp .Lx50
.Le50:
    leaq .Ls_58_1651853104_700544489(%rip), %rdi
    call ctfail
.Lx50:
.Lx48:
.Lx46:
.Lx44:
    jmp .Lx42
.Le42:
    movq -24(%rbp), %rax
    movq $11, %rsi
    cmpq %rsi, %rax
    je .Lc53
    testb $1, %al
    jnz .Lc53
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc53:
    jne .Le52
    movq -32(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq %rbp, %rsp
    popq %rbp
    jmp __lambda_5
    jmp .Lx52
.Le52:
    movq -24(%rbp), %rax
    movq $13, %rsi
    cmpq %rsi, %rax
    je .Lc55
    testb $1, %al
    jnz .Lc55
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc55:
    jne .Le54
    movq -32(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq %rbp, %rsp
    popq %rbp
    jmp __lambda_6
    jmp .Lx54
.Le54:
    movq -24(%rbp), %rax
    movq $15, %rsi
    cmpq %rsi, %rax
    je .Lc57
    testb $1, %al
    jnz .Lc57
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc57:
    jne .Le56
    movq -32(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq %rbp, %rsp
    popq %rbp
    jmp __lambda_7
    jmp .Lx56
.Le56:
    movq -24(%rbp), %rax
    movq $17, %rsi
    cmpq %rsi, %rax
    je .Lc59
    testb $1, %al
    jnz .Lc59
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc59:
    jne .Le58
    movq -32(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq %rbp, %rsp
    popq %rbp
    jmp __lambda_8
    jmp .Lx58
.Le58:
    leaq .Ls_58_1651853104_700544489(%rip), %rdi
    call ctfail
.Lx58:
.Lx56:
.Lx54:
.Lx52:
.Lx42:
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
.Lrt_uaf_msg:
    .asciz "lume: ownership error [O0001]: use of dropped rc/arc reference\n"
.Lrt_pf_msg:
    .asciz "lume: an address that no memory is at was read or written\n"
.Lrt_idt_ptr:
    .byte 255, 15, 0, 80, 0, 0, 0, 0, 0, 0
.Lrt_ap_tramp:
    .byte 250, 49, 192, 142, 216, 142, 192, 142, 208, 188, 0, 112, 15, 32, 224, 12, 32, 15, 34, 224, 102, 184, 0, 16, 0, 0, 15, 34, 216, 102, 185, 128, 0, 0, 192, 15, 50, 128, 204, 1, 15, 48, 15, 1, 22, 216, 124, 15, 32, 192, 102, 13, 1, 0, 0, 128, 15, 34, 192, 234, 64, 112, 8, 0, 102, 184, 16, 0, 142, 216, 142, 192, 142, 208, 72, 199, 196, 0, 240, 9, 0, 72, 199, 193, 0, 88, 0, 0, 72, 199, 192, 1, 0, 0, 0, 72, 135, 1, 72, 133, 192, 117, 241, 72, 139, 65, 8, 72, 1, 192, 72, 131, 192, 12, 72, 137, 65, 16, 72, 199, 1, 0, 0, 0, 0, 72, 199, 192, 1, 0, 0, 0, 240, 72, 15, 193, 65, 24, 15, 174, 240, 250, 244, 235, 252
    .balign 8
.Ls_101_1004714848_1371248621:
    .quad 25857
    .asciz "shared_box: a process made inside the function of `update` came out of it: end it there with os_exit\n"
    .balign 8
.Ls_11_1958913429_1354627856:
    .quad 2817
    .asciz "a generator"
    .balign 8
.Ls_11_587937044_528871659:
    .quad 2817
    .asciz " was given "
    .balign 8
.Ls_11_793580487_1419504891:
    .quad 2817
    .asciz "OpenProcess"
    .balign 8
.Ls_11_838064767_1566062565:
    .quad 2817
    .asciz "CloseHandle"
    .balign 8
.Ls_121_1579709070_1664471153:
    .quad 30977
    .asciz "lume: 'yield' ran where nothing takes the values: it belongs in the body of a function, whose call is then the generator\n"
    .balign 8
.Ls_12_1386770063_863169396:
    .quad 3073
    .asciz "kernel32.dll"
    .balign 8
.Ls_133_1739533521_157890852:
    .quad 34049
    .asciz "shared_box: this process has the box already: `update` or `with` inside the function of another one on the same box waits for itself\n"
    .balign 8
.Ls_15_951969120_939361910:
    .quad 3841
    .asciz "GetProcessTimes"
    .balign 8
.Ls_17_1742048379_1896555601:
    .quad 4353
    .asciz "a task or a scope"
    .balign 8
.Ls_17_993989718_1848055572:
    .quad 4353
    .asciz "' of the effect '"
    .balign 8
.Ls_19_1597492671_1476524038:
    .quad 4865
    .asciz "WaitForSingleObject"
    .balign 8
.Ls_21_899745758_66121944:
    .quad 5377
    .asciz "lume: effect error: '"
    .balign 8
.Ls_22_799579646_1777121938:
    .quad 5633
    .asciz "shared_box: a size of "
    .balign 8
.Ls_28_1847897465_1763965615:
    .quad 7169
    .asciz "shared_box: the value takes "
    .balign 8
.Ls_29_208615485_2044507761:
    .quad 7425
    .asciz " bytes, the box was made for "
    .balign 8
.Ls_29_933926740_461416887:
    .quad 7425
    .asciz "lume: the task was cancelled\n"
    .balign 8
.Ls_30_752114431_27526422:
    .quad 7681
    .asciz "lume: type error: this is not "
    .balign 8
.Ls_30_862035435_500881569:
    .quad 7681
    .asciz "a list, a text, a map or a set"
    .balign 8
.Ls_31_878827797_54612348:
    .quad 7937
    .asciz "lume: type error: a channel of "
    .balign 8
.Ls_32_1163610767_370724962:
    .quad 8193
    .asciz "lume: a request nothing answers\n"
    .balign 8
.Ls_43_2095022147_1412573787:
    .quad 11009
    .asciz "lume: a value was sent to a closed channel\n"
    .balign 8
.Ls_45_1808013059_172171741:
    .quad 11521
    .asciz "shared_box: the value changed under the lock\n"
    .balign 8
.Ls_58_1651853104_700544489:
    .quad 14849
    .asciz "lume: this value is not a function of that many arguments\n"
    .balign 8
.Ls_61_1576240148_79895224:
    .quad 15617
    .asciz "lume: every task waits and nothing can wake one (a deadlock)\n"
    .balign 8
.Ls_75_1957754913_1901240812:
    .quad 19201
    .asciz "lume: trait error [T0401]: no 'impl' gives the method 'cas' to this value: "
    .balign 8
.Ls_75_2078951271_593256309:
    .quad 19201
    .asciz "lume: trait error [T0401]: no 'impl' gives the method 'max' to this value: "
    .balign 8
.Ls_75_241944357_1225625755:
    .quad 19201
    .asciz "lume: trait error [T0401]: no 'impl' gives the method 'min' to this value: "
    .balign 8
.Ls_75_783628519_744044278:
    .quad 19201
    .asciz "lume: trait error [T0401]: no 'impl' gives the method 'add' to this value: "
    .balign 8
.Ls_75_995125636_1818885948:
    .quad 19201
    .asciz "lume: trait error [T0401]: no 'impl' gives the method 'sub' to this value: "
    .balign 8
.Ls_76_134549494_988537760:
    .quad 19457
    .asciz "lume: trait error [T0401]: no 'impl' gives the method 'with' to this value: "
    .balign 8
.Ls_76_1827996977_726636859:
    .quad 19457
    .asciz "lume: trait error [T0401]: no 'impl' gives the method 'swap' to this value: "
    .balign 8
.Ls_76_42329127_1947644834:
    .quad 19457
    .asciz "lume: trait error [T0401]: no 'impl' gives the method 'load' to this value: "
    .balign 8
.Ls_76_642896841_1361306159:
    .quad 19457
    .asciz "lume: trait error [T0401]: no 'impl' gives the method 'wait' to this value: "
    .balign 8
.Ls_76_793794866_1806999433:
    .quad 19457
    .asciz "lume: trait error [T0401]: no 'impl' gives the method 'lost' to this value: "
    .balign 8
.Ls_77_2059065376_233674988:
    .quad 19713
    .asciz "lume: trait error [T0401]: no 'impl' gives the method 'store' to this value: "
    .balign 8
.Ls_78_1347369675_89930719:
    .quad 19969
    .asciz "lume: trait error [T0401]: no 'impl' gives the method 'update' to this value: "
    .balign 8
.Ls_84_1376727013_1180529384:
    .quad 21505
    .asciz "lume: a generator asked itself for its next value, or it stopped on an error before\n"
    .balign 8
.Ls_89_2021245864_737599232:
    .quad 22785
    .asciz "lume: a lazy value needs itself to be worked out, or its work stopped on an error before\n"
    .balign 8
.Ls_8_1899591127_1853025947:
    .quad 2049
    .asciz ",mem,me,"
    .balign 8
.Ls_92_1142132991_2027205176:
    .quad 23553
    .asciz "lume: a range without an end has no length and is no list (take the first ones: r.take(10))\n"
    .balign 8
.Ls_97_1200808638_1125344268:
    .quad 24833
    .asciz "' was asked for and no handler is around the call (fix-it: `handle .. with` and a clause for it)\n"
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
__c_Some_1:
    .quad __c_Some_1
    .quad 258
    .asciz "Some"
    .balign 8
__cr_33_1809855852_619339650:
    .quad __r_6_394987793_1421246496
    .quad 1
    .quad 1
    .lcomm __ic0_f, 16
    .lcomm __ic10_b, 16
    .lcomm __ic12_self, 16
    .lcomm __ic14_me, 16
    .lcomm __ic16_b, 16
    .lcomm __ic18_self, 16
    .lcomm __ic20_me, 16
    .lcomm __ic22_b, 16
    .lcomm __ic24_self, 16
    .lcomm __ic26_me, 16
    .lcomm __ic28_f, 16
    .lcomm __ic2_s, 16
    .lcomm __ic30_b, 16
    .lcomm __ic32_self, 16
    .lcomm __ic34_me, 16
    .lcomm __ic36_value, 16
    .lcomm __ic38___fn_id, 16
    .lcomm __ic40___env, 16
    .lcomm __ic447__0, 16
    .lcomm __ic449__1, 16
    .lcomm __ic457_mem, 16
    .lcomm __ic459_mem, 16
    .lcomm __ic461_mem, 16
    .lcomm __ic464_mem, 16
    .lcomm __ic467_mem, 16
    .lcomm __ic470_mem, 16
    .lcomm __ic472_mem, 16
    .lcomm __ic474_mem, 16
    .lcomm __ic479_mem, 16
    .lcomm __ic481__1, 16
    .lcomm __ic483_mem, 16
    .lcomm __ic488_mem, 16
    .lcomm __ic490__1, 16
    .lcomm __ic492_mem, 16
    .lcomm __ic4_v, 16
    .lcomm __ic500__2, 16
    .lcomm __ic502__1, 16
    .lcomm __ic526__0, 16
    .lcomm __ic528__1, 16
    .lcomm __ic544__0, 16
    .lcomm __ic546__1, 16
    .lcomm __ic548__2, 16
    .lcomm __ic650__0, 16
    .lcomm __ic652__1, 16
    .lcomm __ic654__2, 16
    .lcomm __ic656__1, 16
    .lcomm __ic676__0, 16
    .lcomm __ic678__1, 16
    .lcomm __ic6_r, 16
    .lcomm __ic710_mem, 16
    .lcomm __ic712_me, 16
    .lcomm __ic714_mem, 16
    .lcomm __ic716_me, 16
    .lcomm __ic718_mem, 16
    .lcomm __ic720_me, 16
    .lcomm __ic722_mem, 16
    .lcomm __ic726_mem, 16
    .lcomm __ic736_mem, 16
    .lcomm __ic748_mem, 16
    .lcomm __ic761_mem, 16
    .lcomm __ic768_mem, 16
    .lcomm __ic775_mem, 16
    .lcomm __ic787_mem, 16
    .lcomm __ic8_f, 16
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
__k_cap:
    .asciz "cap"
    .balign 8
__k_f:
    .asciz "f"
    .balign 8
__k_me:
    .asciz "me"
    .balign 8
__k_mem:
    .asciz "mem"
    .balign 8
__k_r:
    .asciz "r"
    .balign 8
__k_s:
    .asciz "s"
    .balign 8
__k_self:
    .asciz "self"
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
__r_14_1884819454_538456369:
    .quad __r_14_1884819454_538456369
    .quad 516
    .quad __k___fn_id
    .quad __k___env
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
__r_4_160805303_2009733465:
    .quad __r_4_160805303_2009733465
    .quad 260
    .quad __k_mem
    .balign 8
__r_4_180060731_2031806631:
    .quad __r_4_180060731_2031806631
    .quad 516
    .quad __k_v
    .quad __k_s
    .balign 8
__r_6_354876333_1438483105:
    .quad __r_6_354876333_1438483105
    .quad 260
    .quad __k_value
    .balign 8
__r_6_394987793_1421246496:
    .quad __r_6_394987793_1421246496
    .quad 516
    .quad __k__0
    .quad __k__1
    .balign 8
__r_7_1854141711_1654375070:
    .quad __r_7_1854141711_1654375070
    .quad 516
    .quad __k_mem
    .quad __k_me
    .balign 8
__r_7_551201609_2122442924:
    .quad __r_7_551201609_2122442924
    .quad 516
    .quad __k_self
    .quad __k_b
    .balign 8
__r_9_1073325446_53038647:
    .quad __r_9_1073325446_53038647
    .quad 772
    .quad __k_f
    .quad __k_self
    .quad __k_b
    .balign 8
__r_9_1196024728_1080212078:
    .quad __r_9_1196024728_1080212078
    .quad 772
    .quad __k__0
    .quad __k__1
    .quad __k__2
    .balign 8
__r_9_1652844067_309936624:
    .quad __r_9_1652844067_309936624
    .quad 772
    .quad __k_self
    .quad __k_b
    .quad __k_f
    .balign 8
__r_hs:
    .quad __r_hs
    .quad 772
    .quad __k_used
    .quad __k_cap
    .quad __k_allocs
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
