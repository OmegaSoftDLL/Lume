    .text
lk_app:
    pushq %rbp
    movq %rsp, %rbp
    subq $48, %rsp
    .p2align 5
.Ltail_lk_app:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop_lk_app:
    movq -8(%rbp), %rax
    movq %rax, -40(%rbp)
.Lm3_0:
    movq -40(%rbp), %rax
    leaq __c_Nil_0(%rip), %rcx
    cmpq %rcx, %rax
    jne .Lm3_1
    movq -16(%rbp), %rax
    jmp .Lm3_end
.Lm3_1:
.Lln2:
    movq -40(%rbp), %rax
    testb $7, %al
    jnz .Lm3_2
    leaq __c_Cons_2(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm3_2
    movq -40(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -24(%rbp)
    movq -40(%rbp), %rax
    movq 16(%rax), %rax
    movq %rax, -32(%rbp)
    movq -32(%rbp), %rdi
    movq -16(%rbp), %rsi
    call lk_app
    pushq %rax
    movq $24, %rdi
    call alloc
    leaq __c_Cons_2(%rip), %rcx
    movq %rcx, (%rax)
    popq %rcx
    movq %rcx, 16(%rax)
    movq -24(%rbp), %rcx
    movq %rcx, 8(%rax)
    jmp .Lm3_end
.Lln3:
.Lm3_2:
    jmp __rt_no_match
.Lm3_end:
    movq %rbp, %rsp
    popq %rbp
    ret
    .p2align 5
lk_stl:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
    .p2align 5
.Ltail_lk_stl:
    movq %rdi, -8(%rbp)
.Lloop_lk_stl:
    movq -8(%rbp), %rax
    movq %rax, -32(%rbp)
.Lm794_0:
    movq -32(%rbp), %rax
    leaq __c_Nil_0(%rip), %rcx
    cmpq %rcx, %rax
    jne .Lm794_1
    leaq __c_Nil_0(%rip), %rax
    jmp .Lm794_end
.Lm794_1:
    movq -32(%rbp), %rax
    testb $7, %al
    jnz .Lm794_2
    leaq __c_SList_1(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm794_2
    movq -32(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -16(%rbp)
    movq -32(%rbp), %rax
    movq 16(%rax), %rax
    movq %rax, -24(%rbp)
    movq -24(%rbp), %rax
    jmp .Lm794_end
.Lm794_2:
    jmp __rt_no_match
.Lm794_end:
    movq %rbp, %rsp
    popq %rbp
    ret
    .p2align 5
sha_shr:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
    .p2align 5
.Ltail_sha_shr:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop_sha_shr:
    movq -8(%rbp), %rax
    movq -16(%rbp), %rcx
    movq %rax, %rdx
    andq %rcx, %rdx
    testb $1, %dl
    jz .Lbv96
    sarq $1, %rax
    sarq $1, %rcx
    cmpq $63, %rcx
    jg __rt_shc
    cmpq $0, %rcx
    jl __rt_shc
    sarq %cl, %rax
    movq %rax, %rdi
    call mkint
    jmp .Lbd96
.Lbv96:
    call __rt_un2
    cmpq $63, %rcx
    jg __rt_shc
    cmpq $0, %rcx
    jl __rt_shc
    sarq %cl, %rax
    movq %rax, %rdi
    call mkint
.Lbd96:
    movq %rbp, %rsp
    popq %rbp
    ret
    .p2align 5
