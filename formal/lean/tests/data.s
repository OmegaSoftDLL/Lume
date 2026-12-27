    .data
.Ls_448_1518274281_599991708:
    .quad 114689
    .asciz "fn w_parse_neg(s, i, n, acc) = if i >= n then acc else w_parse_neg(s, i + 1, n, acc * 10 - (ord(at(s, i)) - 48))\nfn w_parse(s) = 0 - w_parse_neg(s, 0, count(s), 0)\nfn w_kernel(lo: int, hi: int, acc: int) -> int = if lo >= hi then acc else w_kernel(lo + 1, hi, acc + (lo * lo + 3 * lo + 7))\nlet lo = if os_arg_count() >= 2 then w_parse(os_arg_at(1)) else 0\nlet hi = if os_arg_count() >= 3 then w_parse(os_arg_at(2)) else 0\nprint w_kernel(lo, hi, 0)\n"
    .balign 8
.Ls_68_2033408232_1533382860:
    .quad 17409
    .asciz "lume: runtime contract violation (requires) in 'spsc_ring_can_push'\n"
    .balign 8
.Ls_72_122542099_2020094126:
    .quad 18433
    .asciz "lume: runtime contract violation (requires) in 'spsc_ring_advance_slot'\n"
    .balign 8
__r_20_528405474_1711856090:
    .quad __r_20_528405474_1711856090
    .quad 1028
    .quad __k_head
    .quad __k_tail
    .quad __k_cap
    .quad __k_items
    .balign 8
__r_8_674045619_387872335:
    .quad __r_8_674045619_387872335
    .quad 516
    .quad __k_ok
    .quad __k_ring
    .balign 8
    .text
gcr_new:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_gcr_new:
    movq %rdi, -8(%rbp)
.Lloop_gcr_new:
    movq -8(%rbp), %rax
    movq $1, %rsi
    cmpq %rsi, %rax
    je .Lc3
    testb $1, %al
    jnz .Lc3
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc3:
    sete %al
    movzbq %al, %rax
    leaq 1(%rax,%rax), %rax
    movq %rbp, %rsp
    popq %rbp
    ret
gcr_room:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_gcr_room:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop_gcr_room:
    movq -8(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb6
    cmpq %rsi, %rdi
    jmp .Lc6
.Lb6:
    call cmpv
    cmpq $0, %rax
.Lc6:
    setl %al
    movzbq %al, %rax
    leaq 1(%rax,%rax), %rax
    movq %rbp, %rsp
    popq %rbp
    ret
gcr_owed:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_gcr_owed:
    movq %rdi, -8(%rbp)
.Lloop_gcr_owed:
    movq -8(%rbp), %rax
    movq $7, %rsi
    cmpq %rsi, %rax
    je .Lc4
    testb $1, %al
    jnz .Lc4
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc4:
    sete %al
    movzbq %al, %rax
    leaq 1(%rax,%rax), %rax
    movq %rbp, %rsp
    popq %rbp
    ret
gcr_again:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_gcr_again:
    movq %rdi, -8(%rbp)
.Lloop_gcr_again:
    movq -8(%rbp), %rax
    movq $1, %rsi
    cmpq %rsi, %rax
    je .Lc7
    testb $1, %al
    jnz .Lc7
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc7:
    setne %al
    movzbq %al, %rax
    leaq 1(%rax,%rax), %rax
    movq %rbp, %rsp
    popq %rbp
    ret
gcr_grow:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_gcr_grow:
    movq %rdi, -8(%rbp)
.Lloop_gcr_grow:
    movq -8(%rbp), %rdi
    movq $5, %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb18
    movq %rdi, %rax
    sarq $1, %rax
    leaq -1(%rsi), %rcx
    imulq %rcx, %rax
    jo .Lb18
    incq %rax
    jmp .Lc18
.Lb18:
    call __rt_mul
.Lc18:
    pushq %rax
    movq -8(%rbp), %rax
    testb $1, %al
    jz .Lb20
    sarq $1, %rax
    movq %rax, %rcx
    sarq $63, %rax
    andq $1, %rax
    addq %rcx, %rax
    sarq $1, %rax
    leaq 1(%rax,%rax), %rax
    jmp .Lc20
.Lb20:
    movq %rax, %rdi
    movq $5, %rsi
    call __rt_div
.Lc20:
    movq %rax, %rsi
    movq $1610612737, %rdi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb19
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc19
.Lb19:
    call addv
.Lc19:
    movq %rax, %rsi
    popq %rdi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb17
    cmpq %rsi, %rdi
    jmp .Lc17
.Lb17:
    call cmpv
    cmpq $0, %rax
.Lc17:
    jge .Le16
    movq -8(%rbp), %rdi
    movq $5, %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb21
    movq %rdi, %rax
    sarq $1, %rax
    leaq -1(%rsi), %rcx
    imulq %rcx, %rax
    jo .Lb21
    incq %rax
    jmp .Lc21
.Lb21:
    call __rt_mul
.Lc21:
    jmp .Lx16
.Le16:
    movq -8(%rbp), %rax
    testb $1, %al
    jz .Lb23
    sarq $1, %rax
    movq %rax, %rcx
    sarq $63, %rax
    andq $1, %rax
    addq %rcx, %rax
    sarq $1, %rax
    leaq 1(%rax,%rax), %rax
    jmp .Lc23
.Lb23:
    movq %rax, %rdi
    movq $5, %rsi
    call __rt_div
.Lc23:
    movq %rax, %rsi
    movq $1610612737, %rdi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb22
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc22
.Lb22:
    call addv
.Lc22:
.Lx16:
    movq %rbp, %rsp
    popq %rbp
    ret
gcr_holds:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
.Ltail_gcr_holds:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
.Lloop_gcr_holds:
    movq -8(%rbp), %rax
    testb $1, %al
    jz .Lb51
    cmpq $3, %rax
    jmp .Lc51
.Lb51:
    movq %rax, %rdi
    movq $3, %rsi
    call cmpv
    cmpq $0, %rax
.Lc51:
    jl .Lsc_f50
    movq -24(%rbp), %rax
    testb $1, %al
    jz .Lb52
    cmpq $3, %rax
    jmp .Lc52
.Lb52:
    movq %rax, %rdi
    movq $3, %rsi
    call cmpv
    cmpq $0, %rax
.Lc52:
    jl .Lsc_f50
    movq -16(%rbp), %rax
    testb $1, %al
    jz .Lb53
    cmpq $131, %rax
    jmp .Lc53
.Lb53:
    movq %rax, %rdi
    movq $131, %rsi
    call cmpv
    cmpq $0, %rax
.Lc53:
    jl .Lsc_f50
    movq -16(%rbp), %rdi
    movq -8(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb55
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc55
.Lb55:
    call addv
.Lc55:
    pushq %rax
    movq -24(%rbp), %rdi
    movq $131073, %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb56
    movq %rdi, %rax
    sarq $1, %rax
    leaq -1(%rsi), %rcx
    imulq %rcx, %rax
    jo .Lb56
    incq %rax
    jmp .Lc56
.Lb56:
    call __rt_mul
.Lc56:
    movq %rax, %rsi
    popq %rdi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb54
    cmpq %rsi, %rdi
    jmp .Lc54
.Lb54:
    call cmpv
    cmpq $0, %rax
.Lc54:
    jg .Lsc_f50
    movq $3, %rax
    jmp .Lsc_x50
.Lsc_f50:
    movq $1, %rax
.Lsc_x50:
    movq %rbp, %rsp
    popq %rbp
    ret
mark_u:
    pushq %rbp
    movq %rsp, %rbp
    subq $96, %rsp
.Ltail_mark_u:
    movq %rdi, -8(%rbp)
.Lloop_mark_u:
    movq -8(%rbp), %rax
    movq %rax, -96(%rbp)
.Lm57_0:
    movq -96(%rbp), %rax
    leaq __c_Start_0(%rip), %rcx
    cmpq %rcx, %rax
    jne .Lm57_1
    movq $1, %rax
    jmp .Lm57_end
.Lm57_1:
    movq -96(%rbp), %rax
    testb $7, %al
    jnz .Lm57_2
    leaq __c_SeeU_3(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm57_2
    movq -96(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -16(%rbp)
    movq -96(%rbp), %rax
    movq 16(%rax), %rax
    movq %rax, -24(%rbp)
    movq -96(%rbp), %rax
    movq 24(%rax), %rax
    movq %rax, -32(%rbp)
    movq -32(%rbp), %rdi
    call mark_u
    movq %rax, -40(%rbp)
    movq -40(%rbp), %rax
    movq $1, %rsi
    cmpq %rsi, %rax
    je .Lc60
    testb $1, %al
    jnz .Lc60
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc60:
    sete %al
    movzbq %al, %rax
    leaq 1(%rax,%rax), %rax
    testb $1, %al
    jnz .Lv59
    call __rt_cond
.Lv59:
    cmpq $1, %rax
    je .Le58
    movq -16(%rbp), %rdi
    movq -24(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb62
    cmpq %rsi, %rdi
    jmp .Lc62
.Lb62:
    call cmpv
    cmpq $0, %rax
.Lc62:
    jge .Le61
    movq $3, %rax
    jmp .Lx61
.Le61:
    movq $7, %rax
.Lx61:
    jmp .Lx58
.Le58:
    movq -32(%rbp), %rdi
    jmp .Ltail_mark_u
.Lx58:
    jmp .Lm57_end
.Lm57_2:
    movq -96(%rbp), %rax
    testb $7, %al
    jnz .Lm57_3
    leaq __c_SeeV_2(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm57_3
    movq -96(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -48(%rbp)
    movq -96(%rbp), %rax
    movq 16(%rax), %rax
    movq %rax, -32(%rbp)
    movq -32(%rbp), %rdi
    jmp .Ltail_mark_u
    jmp .Lm57_end
.Lm57_3:
    movq -96(%rbp), %rax
    testb $7, %al
    jnz .Lm57_4
    leaq __c_ReadU_1(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm57_4
    movq -96(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -32(%rbp)
    movq -32(%rbp), %rdi
    jmp .Ltail_mark_u
    jmp .Lm57_end
.Lm57_4:
    movq -96(%rbp), %rax
    testb $7, %al
    jnz .Lm57_5
    leaq __c_Round_1(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm57_5
    movq -96(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -32(%rbp)
    movq -32(%rbp), %rdi
    jmp .Ltail_mark_u
    jmp .Lm57_end
.Lm57_5:
    movq -96(%rbp), %rax
    testb $7, %al
    jnz .Lm57_6
    leaq __c_WalkU_1(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm57_6
    movq -96(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -32(%rbp)
    movq -32(%rbp), %rdi
    call walking
    movq $1, %rsi
    cmpq %rsi, %rax
    je .Lc64
    testb $1, %al
    jnz .Lc64
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc64:
    je .Le63
    movq -32(%rbp), %rdi
    call mark_u
    movq %rax, -88(%rbp)
    movq -88(%rbp), %rax
    movq $7, %rsi
    cmpq %rsi, %rax
    je .Lc67
    testb $1, %al
    jnz .Lc67
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc67:
    sete %al
    movzbq %al, %rax
    leaq 1(%rax,%rax), %rax
    testb $1, %al
    jnz .Lv66
    call __rt_cond
.Lv66:
    cmpq $1, %rax
    je .Le65
    movq $3, %rax
    jmp .Lx65
.Le65:
    movq -32(%rbp), %rdi
    jmp .Ltail_mark_u
.Lx65:
    jmp .Lx63
.Le63:
    movq -32(%rbp), %rdi
    jmp .Ltail_mark_u
.Lx63:
    jmp .Lm57_end
.Lm57_6:
    jmp __rt_no_match
.Lm57_end:
    movq %rbp, %rsp
    popq %rbp
    ret
stacked:
    pushq %rbp
    movq %rsp, %rbp
    subq $96, %rsp
.Ltail_stacked:
    movq %rdi, -8(%rbp)
.Lloop_stacked:
    movq -8(%rbp), %rax
    movq %rax, -88(%rbp)
.Lm68_0:
    movq -88(%rbp), %rax
    leaq __c_Start_0(%rip), %rcx
    cmpq %rcx, %rax
    jne .Lm68_1
    movq $1, %rax
    jmp .Lm68_end
.Lm68_1:
    movq -88(%rbp), %rax
    testb $7, %al
    jnz .Lm68_2
    leaq __c_SeeU_3(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm68_2
    movq -88(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -16(%rbp)
    movq -88(%rbp), %rax
    movq 16(%rax), %rax
    movq %rax, -24(%rbp)
    movq -88(%rbp), %rax
    movq 24(%rax), %rax
    movq %rax, -32(%rbp)
    movq -32(%rbp), %rdi
    call mark_u
    movq %rax, -40(%rbp)
    movq -40(%rbp), %rax
    movq $1, %rsi
    cmpq %rsi, %rax
    je .Lc71
    testb $1, %al
    jnz .Lc71
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc71:
    sete %al
    movzbq %al, %rax
    leaq 1(%rax,%rax), %rax
    testb $1, %al
    jnz .Lv70
    call __rt_cond
.Lv70:
    cmpq $1, %rax
    je .Le69
    movq -16(%rbp), %rdi
    movq -24(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb73
    cmpq %rsi, %rdi
    jmp .Lc73
.Lb73:
    call cmpv
    cmpq $0, %rax
.Lc73:
    jge .Le72
    movq $3, %rax
    jmp .Lx72
.Le72:
    movq -32(%rbp), %rdi
    jmp .Ltail_stacked
.Lx72:
    jmp .Lx69
.Le69:
    movq -32(%rbp), %rdi
    jmp .Ltail_stacked
.Lx69:
    jmp .Lm68_end
.Lm68_2:
    movq -88(%rbp), %rax
    testb $7, %al
    jnz .Lm68_3
    leaq __c_SeeV_2(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm68_3
    movq -88(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -48(%rbp)
    movq -88(%rbp), %rax
    movq 16(%rax), %rax
    movq %rax, -32(%rbp)
    movq -32(%rbp), %rdi
    jmp .Ltail_stacked
    jmp .Lm68_end
.Lm68_3:
    movq -88(%rbp), %rax
    testb $7, %al
    jnz .Lm68_4
    leaq __c_ReadU_1(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm68_4
    movq -88(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -32(%rbp)
    movq $1, %rax
    jmp .Lm68_end
.Lm68_4:
    movq -88(%rbp), %rax
    testb $7, %al
    jnz .Lm68_5
    leaq __c_Round_1(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm68_5
    movq -88(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -32(%rbp)
    movq -32(%rbp), %rdi
    jmp .Ltail_stacked
    jmp .Lm68_end
.Lm68_5:
    movq -88(%rbp), %rax
    testb $7, %al
    jnz .Lm68_6
    leaq __c_WalkU_1(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm68_6
    movq -88(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -32(%rbp)
    movq -32(%rbp), %rdi
    jmp .Ltail_stacked
    jmp .Lm68_end
.Lm68_6:
    jmp __rt_no_match
.Lm68_end:
    movq %rbp, %rsp
    popq %rbp
    ret
over:
    pushq %rbp
    movq %rsp, %rbp
    subq $96, %rsp
.Ltail_over:
    movq %rdi, -8(%rbp)
.Lloop_over:
    movq -8(%rbp), %rax
    movq %rax, -96(%rbp)
.Lm82_0:
    movq -96(%rbp), %rax
    leaq __c_Start_0(%rip), %rcx
    cmpq %rcx, %rax
    jne .Lm82_1
    movq $1, %rax
    jmp .Lm82_end
.Lm82_1:
    movq -96(%rbp), %rax
    testb $7, %al
    jnz .Lm82_2
    leaq __c_SeeU_3(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm82_2
    movq -96(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -16(%rbp)
    movq -96(%rbp), %rax
    movq 16(%rax), %rax
    movq %rax, -24(%rbp)
    movq -96(%rbp), %rax
    movq 24(%rax), %rax
    movq %rax, -32(%rbp)
    movq -32(%rbp), %rdi
    call mark_u
    movq %rax, -40(%rbp)
    movq -40(%rbp), %rax
    movq $1, %rsi
    cmpq %rsi, %rax
    je .Lc85
    testb $1, %al
    jnz .Lc85
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc85:
    sete %al
    movzbq %al, %rax
    leaq 1(%rax,%rax), %rax
    testb $1, %al
    jnz .Lv84
    call __rt_cond
.Lv84:
    cmpq $1, %rax
    je .Le83
    movq -16(%rbp), %rdi
    movq -24(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb87
    cmpq %rsi, %rdi
    jmp .Lc87
.Lb87:
    call cmpv
    cmpq $0, %rax
.Lc87:
    jge .Le86
    movq -32(%rbp), %rdi
    jmp .Ltail_over
    jmp .Lx86
.Le86:
    movq $3, %rax
.Lx86:
    jmp .Lx83
.Le83:
    movq -32(%rbp), %rdi
    jmp .Ltail_over
.Lx83:
    jmp .Lm82_end
.Lm82_2:
    movq -96(%rbp), %rax
    testb $7, %al
    jnz .Lm82_3
    leaq __c_SeeV_2(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm82_3
    movq -96(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -48(%rbp)
    movq -96(%rbp), %rax
    movq 16(%rax), %rax
    movq %rax, -32(%rbp)
    movq -48(%rbp), %rax
    movq $1, %rsi
    cmpq %rsi, %rax
    je .Lc89
    testb $1, %al
    jnz .Lc89
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc89:
    je .Le88
    movq $3, %rax
    jmp .Lx88
.Le88:
    movq -32(%rbp), %rdi
    jmp .Ltail_over
.Lx88:
    jmp .Lm82_end
.Lm82_3:
    movq -96(%rbp), %rax
    testb $7, %al
    jnz .Lm82_4
    leaq __c_ReadU_1(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm82_4
    movq -96(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -32(%rbp)
    movq -32(%rbp), %rdi
    jmp .Ltail_over
    jmp .Lm82_end
.Lm82_4:
    movq -96(%rbp), %rax
    testb $7, %al
    jnz .Lm82_5
    leaq __c_Round_1(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm82_5
    movq -96(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -32(%rbp)
    movq -32(%rbp), %rdi
    call over
    movq %rax, -80(%rbp)
    movq -80(%rbp), %rax
    movq $1, %rsi
    cmpq %rsi, %rax
    je .Lc92
    testb $1, %al
    jnz .Lc92
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc92:
    setne %al
    movzbq %al, %rax
    leaq 1(%rax,%rax), %rax
    testb $1, %al
    jnz .Lv91
    call __rt_cond
.Lv91:
    cmpq $1, %rax
    je .Le90
    movq $1, %rax
    jmp .Lx90
.Le90:
    movq -32(%rbp), %rdi
    jmp .Ltail_over
.Lx90:
    jmp .Lm82_end
.Lm82_5:
    movq -96(%rbp), %rax
    testb $7, %al
    jnz .Lm82_6
    leaq __c_WalkU_1(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm82_6
    movq -96(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -32(%rbp)
    movq -32(%rbp), %rdi
    jmp .Ltail_over
    jmp .Lm82_end
.Lm82_6:
    jmp __rt_no_match
.Lm82_end:
    movq %rbp, %rsp
    popq %rbp
    ret
walking:
    pushq %rbp
    movq %rsp, %rbp
    subq $96, %rsp
.Ltail_walking:
    movq %rdi, -8(%rbp)
.Lloop_walking:
    movq -8(%rbp), %rax
    movq %rax, -88(%rbp)
.Lm93_0:
    movq -88(%rbp), %rax
    leaq __c_Start_0(%rip), %rcx
    cmpq %rcx, %rax
    jne .Lm93_1
    movq $1, %rax
    jmp .Lm93_end
.Lm93_1:
    movq -88(%rbp), %rax
    testb $7, %al
    jnz .Lm93_2
    leaq __c_SeeU_3(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm93_2
    movq -88(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -16(%rbp)
    movq -88(%rbp), %rax
    movq 16(%rax), %rax
    movq %rax, -24(%rbp)
    movq -88(%rbp), %rax
    movq 24(%rax), %rax
    movq %rax, -32(%rbp)
    movq -32(%rbp), %rdi
    jmp .Ltail_walking
    jmp .Lm93_end
.Lm93_2:
    movq -88(%rbp), %rax
    testb $7, %al
    jnz .Lm93_3
    leaq __c_SeeV_2(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm93_3
    movq -88(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -40(%rbp)
    movq -88(%rbp), %rax
    movq 16(%rax), %rax
    movq %rax, -32(%rbp)
    movq -32(%rbp), %rdi
    jmp .Ltail_walking
    jmp .Lm93_end
.Lm93_3:
    movq -88(%rbp), %rax
    testb $7, %al
    jnz .Lm93_4
    leaq __c_ReadU_1(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm93_4
    movq -88(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -32(%rbp)
    movq -32(%rbp), %rdi
    jmp .Ltail_walking
    jmp .Lm93_end
.Lm93_4:
    movq -88(%rbp), %rax
    testb $7, %al
    jnz .Lm93_5
    leaq __c_Round_1(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm93_5
    movq -88(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -32(%rbp)
    movq -32(%rbp), %rdi
    call over
    movq %rax, -72(%rbp)
    movq -72(%rbp), %rax
    movq $1, %rsi
    cmpq %rsi, %rax
    je .Lc96
    testb $1, %al
    jnz .Lc96
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc96:
    setne %al
    movzbq %al, %rax
    leaq 1(%rax,%rax), %rax
    testb $1, %al
    jnz .Lv95
    call __rt_cond
.Lv95:
    cmpq $1, %rax
    je .Le94
    movq $3, %rax
    jmp .Lx94
.Le94:
    movq -32(%rbp), %rdi
    jmp .Ltail_walking
.Lx94:
    jmp .Lm93_end
.Lm93_5:
    movq -88(%rbp), %rax
    testb $7, %al
    jnz .Lm93_6
    leaq __c_WalkU_1(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm93_6
    movq -88(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -32(%rbp)
    movq $1, %rax
    jmp .Lm93_end
.Lm93_6:
    jmp __rt_no_match
.Lm93_end:
    movq %rbp, %rsp
    popq %rbp
    ret
last:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
.Ltail_last:
    movq %rdi, -8(%rbp)
.Lloop_last:
    movq -8(%rbp), %rax
    movq %rax, -32(%rbp)
.Lm128_0:
    movq -32(%rbp), %rax
    leaq __c_Root_0(%rip), %rcx
    cmpq %rcx, %rax
    jne .Lm128_1
    movq $3, %rax
    jmp .Lm128_end
.Lm128_1:
    movq -32(%rbp), %rax
    testb $7, %al
    jnz .Lm128_2
    leaq __c_Hop_2(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm128_2
    movq -32(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -16(%rbp)
    movq -32(%rbp), %rax
    movq 16(%rax), %rax
    movq %rax, -24(%rbp)
    movq -16(%rbp), %rax
    jmp .Lm128_end
.Lm128_2:
    jmp __rt_no_match
.Lm128_end:
    movq %rbp, %rsp
    popq %rbp
    ret
sound:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
.Ltail_sound:
    movq %rdi, -8(%rbp)
.Lloop_sound:
    movq -8(%rbp), %rax
    movq %rax, -32(%rbp)
.Lm129_0:
    movq -32(%rbp), %rax
    leaq __c_Root_0(%rip), %rcx
    cmpq %rcx, %rax
    jne .Lm129_1
    movq $3, %rax
    jmp .Lm129_end
.Lm129_1:
    movq -32(%rbp), %rax
    testb $7, %al
    jnz .Lm129_2
    leaq __c_Hop_2(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm129_2
    movq -32(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -16(%rbp)
    movq -32(%rbp), %rax
    movq 16(%rax), %rax
    movq %rax, -24(%rbp)
    movq -24(%rbp), %rdi
    call sound
    movq $1, %rsi
    cmpq %rsi, %rax
    je .Lc131
    testb $1, %al
    jnz .Lc131
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc131:
    je .Le130
    movq -24(%rbp), %rdi
    call last
    movq $1, %rsi
    cmpq %rsi, %rax
    je .Lc133
    testb $1, %al
    jnz .Lc133
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc133:
    je .Lsk132
    movq -16(%rbp), %rax
    movq $1, %rsi
    cmpq %rsi, %rax
    je .Lc134
    testb $1, %al
    jnz .Lc134
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc134:
    je .Le130
.Lsk132:
    movq $3, %rax
    jmp .Lx130
.Le130:
    movq $1, %rax
.Lx130:
    jmp .Lm129_end
.Lm129_2:
    jmp __rt_no_match
.Lm129_end:
    movq %rbp, %rsp
    popq %rbp
    ret
news:
    pushq %rbp
    movq %rsp, %rbp
    subq $48, %rsp
.Ltail_news:
    movq %rdi, -8(%rbp)
.Lloop_news:
    movq -8(%rbp), %rax
    movq %rax, -48(%rbp)
.Lm190_0:
    movq -48(%rbp), %rax
    leaq __c_Begin_0(%rip), %rcx
    cmpq %rcx, %rax
    jne .Lm190_1
    movq $1, %rax
    jmp .Lm190_end
.Lm190_1:
    movq -48(%rbp), %rax
    testb $7, %al
    jnz .Lm190_2
    leaq __c_Met_4(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm190_2
    movq -48(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -16(%rbp)
    movq -48(%rbp), %rax
    movq 16(%rax), %rax
    movq %rax, -24(%rbp)
    movq -48(%rbp), %rax
    movq 24(%rax), %rax
    movq %rax, -32(%rbp)
    movq -48(%rbp), %rax
    movq 32(%rax), %rax
    movq %rax, -40(%rbp)
    movq -16(%rbp), %rax
    movq $1, %rsi
    cmpq %rsi, %rax
    je .Lc192
    testb $1, %al
    jnz .Lc192
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc192:
    jne .Le191
    movq -40(%rbp), %rdi
    call news
    testb $1, %al
    jz .Lb193
    addq $2, %rax
    jno .Lc193
    subq $2, %rax
.Lb193:
    movq %rax, %rdi
    movq $3, %rsi
    call addv
.Lc193:
    jmp .Lx191
.Le191:
    movq -40(%rbp), %rdi
    jmp .Ltail_news
.Lx191:
    jmp .Lm190_end
.Lm190_2:
    jmp __rt_no_match
.Lm190_end:
    movq %rbp, %rsp
    popq %rbp
    ret
spsc_ring_can_push:
    pushq %rbp
    movq %rsp, %rbp
    subq $48, %rsp
.Ltail_spsc_ring_can_push:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
.Lloop_spsc_ring_can_push:
    movq -24(%rbp), %rax
    testb $1, %al
    jz .Lb912
    cmpq $5, %rax
    jmp .Lc912
.Lb912:
    movq %rax, %rdi
    movq $5, %rsi
    call cmpv
    cmpq $0, %rax
.Lc912:
    jl .Le911
    movq -8(%rbp), %rax
    testb $1, %al
    jz .Lb913
    cmpq $1, %rax
    jmp .Lc913
.Lb913:
    movq %rax, %rdi
    movq $1, %rsi
    call cmpv
    cmpq $0, %rax
.Lc913:
    jl .Le911
    movq -8(%rbp), %rdi
    movq -24(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb914
    cmpq %rsi, %rdi
    jmp .Lc914
.Lb914:
    call cmpv
    cmpq $0, %rax
.Lc914:
    jge .Le911
    movq -16(%rbp), %rax
    testb $1, %al
    jz .Lb915
    cmpq $1, %rax
    jmp .Lc915
.Lb915:
    movq %rax, %rdi
    movq $1, %rsi
    call cmpv
    cmpq $0, %rax
.Lc915:
    jl .Le911
    movq -16(%rbp), %rdi
    movq -24(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb916
    cmpq %rsi, %rdi
    jmp .Lc916
.Lb916:
    call cmpv
    cmpq $0, %rax
.Lc916:
    jge .Le911
    movq $3, %rax
    jmp .Lx911
.Le911:
    leaq .Ls_68_2033408232_1533382860(%rip), %rdi
    call ctfail
.Lx911:
    movq %rax, -32(%rbp)
    movq -16(%rbp), %rax
    testb $1, %al
    jz .Lb919
    addq $2, %rax
    jno .Lc919
    subq $2, %rax
.Lb919:
    movq %rax, %rdi
    movq $3, %rsi
    call addv
.Lc919:
    movq %rax, %rdi
    movq -24(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb918
    cmpq %rsi, %rdi
    jmp .Lc918
.Lb918:
    call cmpv
    cmpq $0, %rax
.Lc918:
    jl .Le917
    movq $1, %rax
    jmp .Lx917
.Le917:
    movq -16(%rbp), %rax
    testb $1, %al
    jz .Lb920
    addq $2, %rax
    jno .Lc920
    subq $2, %rax
.Lb920:
    movq %rax, %rdi
    movq $3, %rsi
    call addv
.Lc920:
.Lx917:
    movq %rax, -40(%rbp)
    movq -40(%rbp), %rdi
    movq -8(%rbp), %rsi
    call eqv
    cmpq $1, %rax
    je .Le921
    movq $3, %rax
    jmp .Lx921
.Le921:
    movq $1, %rax
.Lx921:
    movq %rbp, %rsp
    popq %rbp
    ret
spsc_ring_advance_slot:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
.Ltail_spsc_ring_advance_slot:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop_spsc_ring_advance_slot:
    movq -16(%rbp), %rax
    testb $1, %al
    jz .Lb880
    cmpq $5, %rax
    jmp .Lc880
.Lb880:
    movq %rax, %rdi
    movq $5, %rsi
    call cmpv
    cmpq $0, %rax
.Lc880:
    jl .Le879
    movq -8(%rbp), %rax
    testb $1, %al
    jz .Lb881
    cmpq $1, %rax
    jmp .Lc881
.Lb881:
    movq %rax, %rdi
    movq $1, %rsi
    call cmpv
    cmpq $0, %rax
.Lc881:
    jl .Le879
    movq -8(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb882
    cmpq %rsi, %rdi
    jmp .Lc882
.Lb882:
    call cmpv
    cmpq $0, %rax
.Lc882:
    jge .Le879
    movq $3, %rax
    jmp .Lx879
.Le879:
    leaq .Ls_72_122542099_2020094126(%rip), %rdi
    call ctfail
.Lx879:
    movq %rax, -24(%rbp)
    movq -8(%rbp), %rax
    testb $1, %al
    jz .Lb885
    addq $2, %rax
    jno .Lc885
    subq $2, %rax
.Lb885:
    movq %rax, %rdi
    movq $3, %rsi
    call addv
.Lc885:
    movq %rax, %rdi
    movq -16(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb884
    cmpq %rsi, %rdi
    jmp .Lc884
.Lb884:
    call cmpv
    cmpq $0, %rax
.Lc884:
    jl .Le883
    movq $1, %rax
    jmp .Lx883
.Le883:
    movq -8(%rbp), %rax
    testb $1, %al
    jz .Lb886
    addq $2, %rax
    jno .Lc886
    subq $2, %rax
.Lb886:
    movq %rax, %rdi
    movq $3, %rsi
    call addv
.Lc886:
.Lx883:
    movq %rbp, %rsp
    popq %rbp
    ret
lconc_worker_src:
    pushq %rbp
    movq %rsp, %rbp
.Ltail_lconc_worker_src:
.Lloop_lconc_worker_src:
    leaq .Ls_448_1518274281_599991708(%rip), %rax
    movq %rbp, %rsp
    popq %rbp
    ret
lconc_rev_acc:
    pushq %rbp
    movq %rsp, %rbp
    subq $48, %rsp
.Ltail_lconc_rev_acc:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop_lconc_rev_acc:
    movq -8(%rbp), %rax
    movq %rax, -40(%rbp)
.Lm1005_0:
    movq -40(%rbp), %rax
    leaq __c_Nil_0(%rip), %rcx
    cmpq %rcx, %rax
    jne .Lm1005_1
    movq -16(%rbp), %rax
    jmp .Lm1005_end
.Lm1005_1:
    movq -40(%rbp), %rax
    testb $7, %al
    jnz .Lm1005_2
    leaq __c_Cons_2(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm1005_2
    movq -40(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -24(%rbp)
    movq -40(%rbp), %rax
    movq 16(%rax), %rax
    movq %rax, -32(%rbp)
    movq $24, %rdi
    call alloc
    leaq __c_Cons_2(%rip), %rcx
    movq %rcx, (%rax)
    movq -24(%rbp), %rcx
    movq %rcx, 8(%rax)
    movq -16(%rbp), %rcx
    movq %rcx, 16(%rax)
    movq %rax, %rsi
    movq -32(%rbp), %rdi
    jmp .Ltail_lconc_rev_acc
    jmp .Lm1005_end
.Lm1005_2:
    jmp __rt_no_match
.Lm1005_end:
    movq %rbp, %rsp
    popq %rbp
    ret
lconc_rev:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_lconc_rev:
    movq %rdi, -8(%rbp)
.Lloop_lconc_rev:
    movq -8(%rbp), %rdi
    leaq __c_Nil_0(%rip), %rsi
    call lconc_rev_acc
    movq %rbp, %rsp
    popq %rbp
    ret
lconc_app:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_lconc_app:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop_lconc_app:
    movq -8(%rbp), %rdi
    call lconc_rev
    movq %rax, %rdi
    movq -16(%rbp), %rsi
    call lconc_rev_acc
    movq %rbp, %rsp
    popq %rbp
    ret
lconc_len:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
.Ltail_lconc_len:
    movq %rdi, -8(%rbp)
.Lloop_lconc_len:
    movq -8(%rbp), %rax
    movq %rax, -32(%rbp)
.Lm1229_0:
    movq -32(%rbp), %rax
    leaq __c_Nil_0(%rip), %rcx
    cmpq %rcx, %rax
    jne .Lm1229_1
    movq $1, %rax
    jmp .Lm1229_end
.Lm1229_1:
    movq -32(%rbp), %rax
    testb $7, %al
    jnz .Lm1229_2
    leaq __c_Cons_2(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm1229_2
    movq -32(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -16(%rbp)
    movq -32(%rbp), %rax
    movq 16(%rax), %rax
    movq %rax, -24(%rbp)
    movq -24(%rbp), %rdi
    call lconc_len
    movq %rax, %rsi
    movq $3, %rdi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb1230
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc1230
.Lb1230:
    call addv
.Lc1230:
    jmp .Lm1229_end
.Lm1229_2:
    jmp __rt_no_match
.Lm1229_end:
    movq %rbp, %rsp
    popq %rbp
    ret
lconc_mem_int:
    pushq %rbp
    movq %rsp, %rbp
    subq $48, %rsp
.Ltail_lconc_mem_int:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop_lconc_mem_int:
    movq -16(%rbp), %rax
    movq %rax, -40(%rbp)
.Lm1105_0:
    movq -40(%rbp), %rax
    leaq __c_Nil_0(%rip), %rcx
    cmpq %rcx, %rax
    jne .Lm1105_1
    movq $1, %rax
    jmp .Lm1105_end
.Lm1105_1:
    movq -40(%rbp), %rax
    testb $7, %al
    jnz .Lm1105_2
    leaq __c_Cons_2(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm1105_2
    movq -40(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -24(%rbp)
    movq -40(%rbp), %rax
    movq 16(%rax), %rax
    movq %rax, -32(%rbp)
    movq -24(%rbp), %rdi
    movq -8(%rbp), %rsi
    call eqv
    cmpq $1, %rax
    jne .Le1106
    movq $3, %rax
    jmp .Lx1106
.Le1106:
    movq -32(%rbp), %rax
    movq %rax, -16(%rbp)
    jmp .Lloop_lconc_mem_int
.Lx1106:
    jmp .Lm1105_end
.Lm1105_2:
    jmp __rt_no_match
.Lm1105_end:
    movq %rbp, %rsp
    popq %rbp
    ret
lconc_trim_nl:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_lconc_trim_nl:
    movq %rdi, -8(%rbp)
.Lloop_lconc_trim_nl:
    movq -8(%rbp), %rdi
    call count
    movq %rax, -16(%rbp)
    movq -16(%rbp), %rax
    testb $1, %al
    jz .Lb1145
    cmpq $1, %rax
    jmp .Lc1145
.Lb1145:
    movq %rax, %rdi
    movq $1, %rsi
    call cmpv
    cmpq $0, %rax
.Lc1145:
    jle .Le1144
    movq -16(%rbp), %rax
    testb $1, %al
    jz .Lb1146
    subq $2, %rax
    jno .Lc1146
    addq $2, %rax
.Lb1146:
    movq %rax, %rdi
    movq $3, %rsi
    call __rt_sub
.Lc1146:
    movq %rax, %rsi
    movq -8(%rbp), %rdi
    call at
    cmpq $2570, %rax
    jne .Le1144
    movq -16(%rbp), %rax
    testb $1, %al
    jz .Lb1147
    subq $2, %rax
    jno .Lc1147
    addq $2, %rax
.Lb1147:
    movq %rax, %rdi
    movq $3, %rsi
    call __rt_sub
.Lc1147:
    movq %rax, %rdx
    movq -8(%rbp), %rdi
    movq $1, %rsi
    call slice
    jmp .Lx1144
.Le1144:
    movq -8(%rbp), %rax
.Lx1144:
    movq %rbp, %rsp
    popq %rbp
    ret
spsc_ring_new:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_spsc_ring_new:
    movq %rdi, -8(%rbp)
.Lloop_spsc_ring_new:
    movq -8(%rbp), %rax
    testb $1, %al
    jz .Lb1007
    cmpq $5, %rax
    jmp .Lc1007
.Lb1007:
    movq %rax, %rdi
    movq $5, %rsi
    call cmpv
    cmpq $0, %rax
.Lc1007:
    jge .Le1006
    movq $5, %rax
    jmp .Lx1006
.Le1006:
    movq -8(%rbp), %rax
.Lx1006:
    movq %rax, -16(%rbp)
    movq $40, %rdi
    call alloc
    leaq __r_20_528405474_1711856090(%rip), %rcx
    movq %rcx, (%rax)
    movq $1, %rcx
    movq %rcx, 8(%rax)
    movq $1, %rcx
    movq %rcx, 16(%rax)
    movq -16(%rbp), %rcx
    movq %rcx, 24(%rax)
    leaq __c_Nil_0(%rip), %rcx
    movq %rcx, 32(%rax)
    movq %rbp, %rsp
    popq %rbp
    ret
spsc_ring_push:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_spsc_ring_push:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop_spsc_ring_push:
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs1011
    testq %rdi, %rdi
    jz .Lfs1011
    movq (%rdi), %rax
    cmpq __ic1010_head(%rip), %rax
    jne .Lfs1011
    movq __ic1010_head+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx1011
.Lfs1011:
    leaq __k_head(%rip), %rsi
    leaq __ic1010_head(%rip), %rdx
    call __rt_recget_ic
.Lfx1011:
    pushq %rax
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs1013
    testq %rdi, %rdi
    jz .Lfs1013
    movq (%rdi), %rax
    cmpq __ic1012_tail(%rip), %rax
    jne .Lfs1013
    movq __ic1012_tail+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx1013
.Lfs1013:
    leaq __k_tail(%rip), %rsi
    leaq __ic1012_tail(%rip), %rdx
    call __rt_recget_ic
.Lfx1013:
    pushq %rax
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs1015
    testq %rdi, %rdi
    jz .Lfs1015
    movq (%rdi), %rax
    cmpq __ic1014_cap(%rip), %rax
    jne .Lfs1015
    movq __ic1014_cap+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx1015
.Lfs1015:
    leaq __k_cap(%rip), %rsi
    leaq __ic1014_cap(%rip), %rdx
    call __rt_recget_ic
.Lfx1015:
    movq %rax, %rdx
    popq %rsi
    popq %rdi
    call spsc_ring_can_push
    movq $1, %rsi
    cmpq %rsi, %rax
    je .Lc1009
    testb $1, %al
    jnz .Lc1009
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc1009:
    jne .Le1008
    movq $24, %rdi
    call alloc
    leaq __r_8_674045619_387872335(%rip), %rcx
    movq %rcx, (%rax)
    movq $1, %rcx
    movq %rcx, 8(%rax)
    movq -8(%rbp), %rcx
    movq %rcx, 16(%rax)
    jmp .Lx1008
.Le1008:
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs1017
    testq %rdi, %rdi
    jz .Lfs1017
    movq (%rdi), %rax
    cmpq __ic1016_head(%rip), %rax
    jne .Lfs1017
    movq __ic1016_head+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx1017
.Lfs1017:
    leaq __k_head(%rip), %rsi
    leaq __ic1016_head(%rip), %rdx
    call __rt_recget_ic
.Lfx1017:
    pushq %rax
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs1019
    testq %rdi, %rdi
    jz .Lfs1019
    movq (%rdi), %rax
    cmpq __ic1018_tail(%rip), %rax
    jne .Lfs1019
    movq __ic1018_tail+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx1019
.Lfs1019:
    leaq __k_tail(%rip), %rsi
    leaq __ic1018_tail(%rip), %rdx
    call __rt_recget_ic
.Lfx1019:
    pushq %rax
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs1021
    testq %rdi, %rdi
    jz .Lfs1021
    movq (%rdi), %rax
    cmpq __ic1020_cap(%rip), %rax
    jne .Lfs1021
    movq __ic1020_cap+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx1021
.Lfs1021:
    leaq __k_cap(%rip), %rsi
    leaq __ic1020_cap(%rip), %rdx
    call __rt_recget_ic
.Lfx1021:
    movq %rax, %rsi
    popq %rdi
    call spsc_ring_advance_slot
    pushq %rax
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs1023
    testq %rdi, %rdi
    jz .Lfs1023
    movq (%rdi), %rax
    cmpq __ic1022_cap(%rip), %rax
    jne .Lfs1023
    movq __ic1022_cap+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx1023
.Lfs1023:
    leaq __k_cap(%rip), %rsi
    leaq __ic1022_cap(%rip), %rdx
    call __rt_recget_ic
.Lfx1023:
    pushq %rax
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs1025
    testq %rdi, %rdi
    jz .Lfs1025
    movq (%rdi), %rax
    cmpq __ic1024_items(%rip), %rax
    jne .Lfs1025
    movq __ic1024_items+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx1025
.Lfs1025:
    leaq __k_items(%rip), %rsi
    leaq __ic1024_items(%rip), %rdx
    call __rt_recget_ic
.Lfx1025:
    pushq %rax
    movq $24, %rdi
    call alloc
    leaq __c_Cons_2(%rip), %rcx
    movq %rcx, (%rax)
    movq -16(%rbp), %rcx
    movq %rcx, 8(%rax)
    leaq __c_Nil_0(%rip), %rcx
    movq %rcx, 16(%rax)
    movq %rax, %rsi
    popq %rdi
    call lconc_app
    pushq %rax
    movq $40, %rdi
    call alloc
    leaq __r_20_528405474_1711856090(%rip), %rcx
    movq %rcx, (%rax)
    popq %rcx
    movq %rcx, 32(%rax)
    popq %rcx
    movq %rcx, 24(%rax)
    popq %rcx
    movq %rcx, 16(%rax)
    popq %rcx
    movq %rcx, 8(%rax)
    pushq %rax
    movq $24, %rdi
    call alloc
    leaq __r_8_674045619_387872335(%rip), %rcx
    movq %rcx, (%rax)
    popq %rcx
    movq %rcx, 16(%rax)
    movq $3, %rcx
    movq %rcx, 8(%rax)
.Lx1008:
    movq %rbp, %rsp
    popq %rbp
    ret
