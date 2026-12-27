simpler:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
.Ltail_simpler:
    movq %rdi, -8(%rbp)
.Lloop_simpler:
    movq -8(%rbp), %rdi
    call __lume_bool
    movq %rax, -32(%rbp)
.Lm0_0:
    movq -32(%rbp), %rax
    testb $7, %al
    jnz .Lm0_1
    leaq __c_Bin_3(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm0_1
    movq -32(%rbp), %rax
    movq 8(%rax), %rax
    cmpq $11018, %rax
    jne .Lm0_1
    movq -32(%rbp), %rax
    movq 24(%rax), %rax
    testb $7, %al
    jnz .Lm0_1
    leaq __c_Num_1(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm0_1
    movq -32(%rbp), %rax
    movq 24(%rax), %rax
    movq 8(%rax), %rax
    cmpq $1, %rax
    je .Lpi1
    testb $1, %al
    jnz .Lm0_1
    movq %rax, %rdi
    movq $1, %rsi
    call eqv
    testq %rax, %rax
    jz .Lm0_1
.Lpi1:
    movq -32(%rbp), %rax
    movq 16(%rax), %rax
    movq %rax, -16(%rbp)
    movq -16(%rbp), %rax
    jmp .Lm0_end
.Lm0_1:
    movq -32(%rbp), %rax
    testb $7, %al
    jnz .Lm0_2
    leaq __c_Bin_3(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm0_2
    movq -32(%rbp), %rax
    movq 8(%rax), %rax
    cmpq $10762, %rax
    jne .Lm0_2
    movq -32(%rbp), %rax
    movq 24(%rax), %rax
    testb $7, %al
    jnz .Lm0_2
    leaq __c_Num_1(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm0_2
    movq -32(%rbp), %rax
    movq 24(%rax), %rax
    movq 8(%rax), %rax
    cmpq $3, %rax
    je .Lpi2
    testb $1, %al
    jnz .Lm0_2
    movq %rax, %rdi
    movq $3, %rsi
    call eqv
    testq %rax, %rax
    jz .Lm0_2
.Lpi2:
    movq -32(%rbp), %rax
    movq 16(%rax), %rax
    movq %rax, -16(%rbp)
    movq -16(%rbp), %rax
    jmp .Lm0_end
.Lm0_2:
    movq -8(%rbp), %rdi
    call __lume_bool
    jmp .Lm0_end
.Lm0_3:
    jmp __rt_no_match
.Lm0_end:
    movq %rbp, %rsp
    popq %rbp
    ret
last_of:
    pushq %rbp
    movq %rsp, %rbp
    subq $48, %rsp
.Ltail_last_of:
    movq %rdi, -8(%rbp)
.Lloop_last_of:
    movq -8(%rbp), %rax
    movq %rax, -40(%rbp)
.Lm3_0:
    movq -40(%rbp), %rax
    testb $7, %al
    jnz .Lm3_1
    leaq __c_Cons_2(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm3_1
    movq -40(%rbp), %rax
    movq 16(%rax), %rax
    leaq __c_Nil_0(%rip), %rcx
    cmpq %rcx, %rax
    jne .Lm3_1
    movq -40(%rbp), %rax
    movq 16(%rax), %rax
    movq %rax, -16(%rbp)
    movq -16(%rbp), %rax
    jmp .Lm3_end
.Lm3_1:
    movq -40(%rbp), %rax
    testb $7, %al
    jnz .Lm3_2
    leaq __c_Cons_2(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm3_2
    movq -40(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -16(%rbp)
    movq -40(%rbp), %rax
    movq 16(%rax), %rax
    movq %rax, -32(%rbp)
    movq -32(%rbp), %rdi
    jmp .Ltail_last_of
    jmp .Lm3_end
.Lm3_2:
    movq -40(%rbp), %rax
    leaq __c_Nil_0(%rip), %rcx
    cmpq %rcx, %rax
    jne .Lm3_3
    movq $1, %rax
    jmp .Lm3_end
.Lm3_3:
    jmp __rt_no_match
.Lm3_end:
    movq %rbp, %rsp
    popq %rbp
    ret
clamp_low:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_clamp_low:
    movq %rdi, -8(%rbp)
.Lloop_clamp_low:
    movq -8(%rbp), %rax
    testb $1, %al
    jz .Lb5
    cmpq $-253, %rax
    jmp .Lc5
.Lb5:
    movq %rax, %rdi
    movq $-253, %rsi
    call cmpv
    cmpq $0, %rax
.Lc5:
    jge .Le4
    movq $-253, %rax
    jmp .Lx4
.Le4:
    movq -8(%rbp), %rax
    testb $1, %al
    jz .Lb6
    addq $2, %rax
    jno .Lc6
    subq $2, %rax
.Lb6:
    movq %rax, %rdi
    movq $3, %rsi
    call addv
.Lc6:
    movq %rax, -16(%rbp)
    movq -16(%rbp), %rax
.Lx4:
    movq %rbp, %rsp
    popq %rbp
    ret
bump:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
.Ltail_bump:
    movq %rdi, -8(%rbp)
.Lloop_bump:
    movq -8(%rbp), %rdi
    call __lume_rc_get
    movq %rax, -16(%rbp)
    movq -8(%rbp), %rdi
    call __lume_bool
    pushq %rax
    movq -16(%rbp), %rax
    testb $1, %al
    jz .Lb7
    addq $2, %rax
    jno .Lc7
    subq $2, %rax
.Lb7:
    movq %rax, %rdi
    movq $3, %rsi
    call addv
.Lc7:
    movq %rax, %rsi
    popq %rdi
    call __lume_signal_set
    movq %rax, -24(%rbp)
    movq -16(%rbp), %rax
    movq %rbp, %rsp
    popq %rbp
    ret
find_byte:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
    subq $32, %rsp
    movq %r14, -40(%rbp)
    movq %r13, -48(%rbp)
    movq %r12, -56(%rbp)
    movq %rbx, -64(%rbp)
.Lguard_find_byte:
    movq %rsi, %rax
    andq %rdx, %rax
    testb $1, %al
    jz .Lgen_find_byte
    movq %rdi, %rax
    testq %rax, %rax
    jz .Lgen_find_byte
    testb $7, %al
    jnz .Lgen_find_byte
    cmpb $15, (%rax)
    jne .Lgen_find_byte
.Ltail_find_byte:
    movq %rdi, -8(%rbp)
    movq %rdi, %r12
    movq %rsi, -16(%rbp)
    movq %rsi, %rbx
    movq %rdx, -24(%rbp)
    movq %rdx, %r13
    movq %rcx, -32(%rbp)
    movq %rcx, %r14
.Lloop_find_byte:
    movq %rbx, %rdi
    movq %r13, %rsi
    cmpq %rsi, %rdi
    jge .LtZq8
    movq %r12, %rdi
    movq %rbx, %rsi
    movq %rsi, %rax
    sarq $1, %rax
    js .LbZq11
    movq (%rdi), %rcx
    shrq $8, %rcx
    cmpq %rcx, %rax
    jge .LbZq11
    movzbq 8(%rdi,%rax), %rax
    leaq 1(%rax,%rax), %rax
.LcZq11:
    movq %rax, %rdi
    movq %r14, %rsi
    call eqv
    cmpq $1, %rax
    je .LtZq10
    movq %rbx, %rax
    addq $2, %rax
    jo .LoZq12
    movq %rax, -16(%rbp)
    movq %rax, %rbx
    jmp .Lloop_find_byte
    jmp .LxZq10
.LtZq10:
    movq %rbx, %rax
.LxZq10:
    jmp .LxZq8
.LtZq8:
    movq $-1, %rax
.LxZq8:
    movq -40(%rbp), %r14
    movq -48(%rbp), %r13
    movq -56(%rbp), %r12
    movq -64(%rbp), %rbx
    movq %rbp, %rsp
    popq %rbp
    ret
.LbZq11:
    call buf_get
    jmp .LcZq11
.LoZq12:
    subq $2, %rax
.LbZq12:
    movq %rax, %rdi
    movq $3, %rsi
    call addv
    jmp .Lc12
.Lreload_find_byte:
    movq %r12, %rdi
    movq %rbx, %rsi
    movq %r13, %rdx
    movq %r14, %rcx
    jmp .Lguard_find_byte
.Lgen_find_byte:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
    movq %rcx, -32(%rbp)
.Lgloop_find_byte:
    movq -16(%rbp), %rdi
    movq -24(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb9
    cmpq %rsi, %rdi
    jmp .Lc9
.Lb9:
    call cmpv
    cmpq $0, %rax
.Lc9:
    jl .Le8
    movq $-1, %rax
    jmp .Lx8
.Le8:
    movq -8(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq %rsi, %rax
    testb $1, %al
    jz .Lb11
    sarq $1, %rax
    js .Lb11
    testq %rdi, %rdi
    jz .Lb11
    testq $7, %rdi
    jnz .Lb11
    cmpb $15, (%rdi)
    jne .Lb11
    movq (%rdi), %rcx
    shrq $8, %rcx
    cmpq %rcx, %rax
    jge .Lb11
    movzbq 8(%rdi,%rax), %rax
    leaq 1(%rax,%rax), %rax
    jmp .Lc11
.Lb11:
    call buf_get
.Lc11:
    movq %rax, %rdi
    movq -32(%rbp), %rsi
    call eqv
    cmpq $1, %rax
    jne .Le10
    movq -16(%rbp), %rax
    jmp .Lx10
.Le10:
    movq -16(%rbp), %rax
    testb $1, %al
    jz .Lb12
    addq $2, %rax
    jno .Lc12
    subq $2, %rax
.Lb12:
    movq %rax, %rdi
    movq $3, %rsi
    call addv
.Lc12:
    movq %rax, -16(%rbp)
    jmp .Lgloop_find_byte
.Lx10:
.Lx8:
    movq -40(%rbp), %r14
    movq -48(%rbp), %r13
    movq -56(%rbp), %r12
    movq -64(%rbp), %rbx
    movq %rbp, %rsp
    popq %rbp
    ret
close_it:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_close_it:
    movq %rdi, -8(%rbp)
.Lloop_close_it:
    movq $1, %rax
    movq %rax, -16(%rbp)
    movq $7, %rax
    pushq %rax
    movq -8(%rbp), %rax
    pushq %rax
    movq $1, %rax
    pushq %rax
    movq $1, %rax
    pushq %rax
    movq $1, %rax
    pushq %rax
    movq $1, %rax
    movq %rax, %r9
    popq %r8
    popq %rcx
    popq %rdx
    popq %rsi
    popq %rdi
    movq %rdi, %rax
    andq %rsi, %rax
    andq %rdx, %rax
    andq %rcx, %rax
    andq %r8, %rax
    andq %r9, %rax
    andq $1, %rax
    testq %rax, %rax
    jz __rt_need_int
    sarq $1, %rdi
    sarq $1, %rsi
    sarq $1, %rdx
    sarq $1, %rcx
    sarq $1, %r8
    sarq $1, %r9
    cmpq $57, %rdi
    je .Lsx13
    cmpq $58, %rdi
    jne .Lsy13
.Lsx13:
    movq %rdi, %rax
    movq %rsi, %rdi
    movq %rdx, %rsi
    movq %rcx, %rdx
    movq %r8, %r10
    movq %r9, %r8
    xorq %r9, %r9
    syscall
    jmp .Lsz13
.Lsy13:
    call __rt_sysc
.Lsz13:
    movq %rax, %rdi
    call mkint
    movq %rbp, %rsp
    popq %rbp
    ret
    .section .rodata
__c_Bin_3:
    .quad __c_Bin_3
    .quad 770
    .asciz "Bin"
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
    .balign 8
__c_Num_1:
    .quad __c_Num_1
    .quad 258
    .asciz "Num"
    .balign 8
