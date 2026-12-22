add3:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_add3:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop_add3:
    movq -16(%rbp), %rdi
    movq $7, %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb2
    movq %rdi, %rax
    sarq $1, %rax
    leaq -1(%rsi), %rcx
    imulq %rcx, %rax
    jo .Lb2
    incq %rax
    jmp .Lc2
.Lb2:
    call __rt_mul
.Lc2:
    movq %rax, %rsi
    movq -8(%rbp), %rdi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb1
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc1
.Lb1:
    call addv
.Lc1:
    testb $1, %al
    jz .Lb0
    subq $14, %rax
    jno .Lc0
    addq $14, %rax
.Lb0:
    movq %rax, %rdi
    movq $15, %rsi
    call __rt_sub
.Lc0:
    movq %rbp, %rsp
    popq %rbp
    ret
mx:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_mx:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop_mx:
    movq -8(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb4
    cmpq %rsi, %rdi
    jmp .Lc4
.Lb4:
    call cmpv
    cmpq $0, %rax
.Lc4:
    jle .Le3
    movq -8(%rbp), %rax
    jmp .Lx3
.Le3:
    movq -16(%rbp), %rax
.Lx3:
    movq %rbp, %rsp
    popq %rbp
    ret
dv:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_dv:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop_dv:
    movq -8(%rbp), %rdi
    movq -16(%rbp), %rsi
    call __rt_div
    movq %rbp, %rsp
    popq %rbp
    ret
md7:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_md7:
    movq %rdi, -8(%rbp)
.Lloop_md7:
    movq -8(%rbp), %rax
    testb $1, %al
    jz .Lb6
    sarq $1, %rax
    pushq %rax
    movq %rax, %rcx
    sarq $63, %rcx
    xorq %rcx, %rax
    subq %rcx, %rax
    pushq %rcx
    movq $-7905747460161236406, %rcx
    mulq %rcx
    movq %rdx, %rax
    shrq $2, %rax
    popq %rcx
    xorq %rcx, %rax
    subq %rcx, %rax
    movq $7, %rcx
    imulq %rcx, %rax
    popq %rcx
    subq %rax, %rcx
    movq %rcx, %rax
    leaq 1(%rax,%rax), %rax
    jmp .Lc6
.Lb6:
    movq %rax, %rdi
    movq $15, %rsi
    call __rt_mod
.Lc6:
    movq %rbp, %rsp
    popq %rbp
    ret
bits:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_bits:
    movq %rdi, -8(%rbp)
.Lloop_bits:
    movq -8(%rbp), %rax
    movq $511, %rcx
    movq %rax, %rdx
    andq %rcx, %rdx
    testb $1, %dl
    jz .Lbv8
    sarq $1, %rax
    sarq $1, %rcx
    andq %rcx, %rax
    movq %rax, %rdi
    call mkint
    jmp .Lbd8
.Lbv8:
    call __rt_un2
    andq %rcx, %rax
    movq %rax, %rdi
    call mkint
.Lbd8:
    movq $35, %rcx
    movq %rax, %rdx
    andq %rcx, %rdx
    testb $1, %dl
    jz .Lbv7
    sarq $1, %rax
    sarq $1, %rcx
    xorq %rcx, %rax
    movq %rax, %rdi
    call mkint
    jmp .Lbd7
.Lbv7:
    call __rt_un2
    xorq %rcx, %rax
    movq %rax, %rdi
    call mkint
.Lbd7:
    movq %rbp, %rsp
    popq %rbp
    ret
clamp:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
.Ltail_clamp:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
.Lloop_clamp:
    movq -16(%rbp), %rdi
    movq -24(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb10
    cmpq %rsi, %rdi
    jmp .Lc10
.Lb10:
    call cmpv
    cmpq $0, %rax
.Lc10:
    jg .Le9
    movq $3, %rax
    jmp .Lx9
.Le9:
    leaq .Ls_55_1791378540_1101066324(%rip), %rdi
    call ctfail
.Lx9:
    movq %rax, -32(%rbp)
    movq -8(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb12
    cmpq %rsi, %rdi
    jmp .Lc12
.Lb12:
    call cmpv
    cmpq $0, %rax
.Lc12:
    jge .Le11
    movq -16(%rbp), %rax
    jmp .Lx11
.Le11:
    movq -8(%rbp), %rdi
    movq -24(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb14
    cmpq %rsi, %rdi
    jmp .Lc14
.Lb14:
    call cmpv
    cmpq $0, %rax
.Lc14:
    jle .Le13
    movq -24(%rbp), %rax
    jmp .Lx13
.Le13:
    movq -8(%rbp), %rax
.Lx13:
.Lx11:
    movq %rbp, %rsp
    popq %rbp
    ret
sum:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_sum:
    movq %rdi, -8(%rbp)
.Lloop_sum:
    movq -8(%rbp), %rax
    testb $1, %al
    jz .Lb16
    cmpq $1, %rax
    jmp .Lc16
.Lb16:
    movq %rax, %rdi
    movq $1, %rsi
    call cmpv
    cmpq $0, %rax
.Lc16:
    jg .Le15
    movq $1, %rax
    jmp .Lx15
.Le15:
    movq -8(%rbp), %rax
    testb $1, %al
    jz .Lb18
    subq $2, %rax
    jno .Lc18
    addq $2, %rax
.Lb18:
    movq %rax, %rdi
    movq $3, %rsi
    call __rt_sub
.Lc18:
    movq %rax, %rdi
    call sum
    movq %rax, %rsi
    movq -8(%rbp), %rdi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb17
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc17
.Lb17:
    call addv
.Lc17:
.Lx15:
    movq %rbp, %rsp
    popq %rbp
    ret
small:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
.Ltail_small:
    movq %rdi, -8(%rbp)
.Lloop_small:
    movq -8(%rbp), %rax
    testb $1, %al
    jz .Lb20
    cmpq $1, %rax
    jmp .Lc20
.Lb20:
    movq %rax, %rdi
    movq $1, %rsi
    call cmpv
    cmpq $0, %rax
.Lc20:
    jl .Le19
    movq -8(%rbp), %rax
    testb $1, %al
    jz .Lb21
    cmpq $201, %rax
    jmp .Lc21
.Lb21:
    movq %rax, %rdi
    movq $201, %rsi
    call cmpv
    cmpq $0, %rax
.Lc21:
    jg .Le19
    movq $3, %rax
    jmp .Lx19
.Le19:
    leaq .Ls_55_827426521_329498831(%rip), %rdi
    call ctfail
.Lx19:
    movq %rax, -16(%rbp)
    movq -8(%rbp), %rdi
    movq -8(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb22
    movq %rdi, %rax
    sarq $1, %rax
    leaq -1(%rsi), %rcx
    imulq %rcx, %rax
    jo .Lb22
    incq %rax
    jmp .Lc22
.Lb22:
    call __rt_mul
.Lc22:
    movq %rax, -24(%rbp)
    movq -24(%rbp), %rax
    testb $1, %al
    jz .Lb24
    sarq $1, %rax
    movq %rax, %rcx
    sarq $63, %rcx
    xorq %rcx, %rax
    subq %rcx, %rax
    pushq %rcx
    movq $-6148914691236517205, %rcx
    mulq %rcx
    movq %rdx, %rax
    shrq $1, %rax
    popq %rcx
    xorq %rcx, %rax
    subq %rcx, %rax
    leaq 1(%rax,%rax), %rax
    jmp .Lc24
.Lb24:
    movq %rax, %rdi
    movq $7, %rsi
    call __rt_div
.Lc24:
    movq %rax, %rsi
    movq -24(%rbp), %rdi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb23
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc23
.Lb23:
    call addv
.Lc23:
    movq %rbp, %rsp
    popq %rbp
    ret
