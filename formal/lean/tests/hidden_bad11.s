lct_k_byte1:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
    movq %rdi, -8(%rbp)
    movq -8(%rbp), %rax
    andq $1, %rax
    decq %rax
    orq %rsp, %rax
    movq (%rax), %rax
    movq -8(%rbp), %rax
    sarq $8, %rax
    orq $1, %rax
    movq $511, %rcx
    andq %rcx, %rax
    movq %rbp, %rsp
    popq %rbp
    ret
lct_k_add32:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq -8(%rbp), %rax
    movq -16(%rbp), %rcx
    andq %rcx, %rax
    andq $1, %rax
    decq %rax
    orq %rsp, %rax
    movq (%rax), %rax
    movq -8(%rbp), %rax
    movq $8589934591, %rcx
    andq %rcx, %rax
    pushq %rax
    movq -16(%rbp), %rax
    movq $8589934591, %rcx
    andq %rcx, %rax
    movq %rax, %rcx
    popq %rax
    decq %rax
    addq %rcx, %rax
    movq $8589934591, %rcx
    andq %rcx, %rax
    movq %rbp, %rsp
    popq %rbp
    ret
lct_k_xrotl16:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq -8(%rbp), %rax
    movq -16(%rbp), %rcx
    andq %rcx, %rax
    andq $1, %rax
    decq %rax
    orq %rsp, %rax
    movq (%rax), %rax
    movq -8(%rbp), %rax
    movq $8589934591, %rcx
    andq %rcx, %rax
    pushq %rax
    movq -16(%rbp), %rax
    movq $8589934591, %rcx
    andq %rcx, %rax
    movq %rax, %rcx
    popq %rax
    xorq %rcx, %rax
    orq $1, %rax
    movq %rax, -24(%rbp)
    movq -24(%rbp), %rax
    decq %rax
    salq $16, %rax
    incq %rax
    movq $8589934591, %rcx
    andq %rcx, %rax
    pushq %rax
    movq -24(%rbp), %rax
    sarq $16, %rax
    orq $1, %rax
    movq %rax, %rcx
    popq %rax
    orq %rcx, %rax
    movq %rbp, %rsp
    popq %rbp
    ret
lct_k_nonzero:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
    movq %rdi, -8(%rbp)
    movq -8(%rbp), %rax
    andq $1, %rax
    decq %rax
    orq %rsp, %rax
    movq (%rax), %rax
    movq -8(%rbp), %rax
    movq $1, %rcx
    xorq %rcx, %rax
    movq %rax, %rcx
    negq %rcx
    orq %rcx, %rax
    shrq $63, %rax
    xorq $1, %rax
    leaq 1(%rax,%rax), %rax
    movq %rax, %rcx
    movq $3, %rax
    subq %rcx, %rax
    incq %rax
    movq %rbp, %rsp
    popq %rbp
    ret
lct_k_sel:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
    movq -8(%rbp), %rax
    movq -16(%rbp), %rcx
    andq %rcx, %rax
    movq -24(%rbp), %rcx
    andq %rcx, %rax
    andq $1, %rax
    decq %rax
    orq %rsp, %rax
    movq (%rax), %rax
    movq -16(%rbp), %rax
    movq -24(%rbp), %rcx
    xorq %rcx, %rax
    orq $1, %rax
    movq %rax, %rcx
    movq -8(%rbp), %rax
    andq %rcx, %rax
    movq %rax, %rcx
    movq -16(%rbp), %rax
    xorq %rcx, %rax
    orq $1, %rax
    movq %rbp, %rsp
    popq %rbp
    ret
lct_k_p_f0:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq -8(%rbp), %rax
    movq -16(%rbp), %rcx
    andq %rcx, %rax
    andq $1, %rax
    decq %rax
    orq %rsp, %rax
    movq (%rax), %rax
    movq -8(%rbp), %rax
    movq $134217727, %rcx
    andq %rcx, %rax
    pushq %rax
    movq -16(%rbp), %rax
    movq $4611686018427387903, %rcx
    andq %rcx, %rax
    sarq $26, %rax
    orq $1, %rax
    movq $11, %rcx
    sarq $1, %rax
    decq %rcx
    imulq %rcx, %rax
    incq %rax
    movq %rax, %rcx
    popq %rax
    decq %rax
    addq %rcx, %rax
    movq %rbp, %rsp
    popq %rbp
    ret
lct_k_p_pick4:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
    movq -8(%rbp), %rax
    movq -16(%rbp), %rcx
    andq %rcx, %rax
    movq -24(%rbp), %rcx
    andq %rcx, %rax
    andq $1, %rax
    decq %rax
    orq %rsp, %rax
    movq (%rax), %rax
    movq -24(%rbp), %rax
    movq -16(%rbp), %rcx
    movq -16(%rbp), %rdx
    xorq %rax, %rcx
    andq %rdx, %rcx
    xorq %rcx, %rax
    movq %rbp, %rsp
    popq %rbp
    ret
