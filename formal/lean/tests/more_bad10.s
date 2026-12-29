at_place:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_at_place:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop_at_place:
    movq -8(%rbp), %rdi
    movq -16(%rbp), %rsi
    call lidx
    movq %rbp, %rsp
    popq %rbp
    ret
sum_from:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_sum_from:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop_sum_from:
    movq -8(%rbp), %rdi
    call count
    movq %rax, %rsi
    movq -16(%rbp), %rdi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb8
    cmpq %rsi, %rdi
    jmp .Lc8
.Lb8:
    call cmpv
    cmpq $0, %rax
.Lc8:
    jl .Le7
    movq $1, %rax
    jmp .Lx7
.Le7:
    movq -8(%rbp), %rdi
    movq -16(%rbp), %rsi
    call lidx
    pushq %rax
    movq -16(%rbp), %rax
    testb $1, %al
    jz .Lb10
    addq $2, %rax
    jno .Lc10
    subq $2, %rax
.Lb10:
    movq %rax, %rdi
    movq $3, %rsi
    call addv
.Lc10:
    movq %rax, %rsi
    movq -8(%rbp), %rdi
    call sum_from
    movq %rax, %rsi
    popq %rdi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb9
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc9
.Lb9:
    call addv
.Lc9:
.Lx7:
    movq %rbp, %rsp
    popq %rbp
    ret
hello:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_hello:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop_hello:
    movq -8(%rbp), %rdi
    call __lume_text
    movq %rax, %rsi
    movq $9129710720477234, %rdi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb14
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc14
.Lb14:
    call addv
.Lc14:
    movq %rax, %rdi
    leaq .Ls_9_197612362_22546494(%rip), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb13
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc13
.Lb13:
    call addv
.Lc13:
    pushq %rax
    movq -16(%rbp), %rdi
    call __lume_text
    movq %rax, %rsi
    popq %rdi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb12
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc12
.Lb12:
    call addv
.Lc12:
    movq %rax, %rdi
    movq $8458, %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb11
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc11
.Lb11:
    call addv
.Lc11:
    movq %rbp, %rsp
    popq %rbp
    ret
braces:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_braces:
    movq %rdi, -8(%rbp)
.Lloop_braces:
    movq -8(%rbp), %rax
    cmpq $31498, %rax
    je .Lsk16
    movq -8(%rbp), %rax
    cmpq $32010, %rax
    jne .Le15
.Lsk16:
    movq $3, %rax
    jmp .Lx15
.Le15:
    movq $1, %rax
.Lx15:
    movq %rbp, %rsp
    popq %rbp
    ret
ask:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_ask:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop_ask:
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs18
    testq %rdi, %rdi
    jz .Lfs18
    movq (%rdi), %rax
    cmpq __ic17_ask(%rip), %rax
    jne .Lfs18
    movq __ic17_ask+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx18
.Lfs18:
    leaq __k_ask(%rip), %rsi
    leaq __ic17_ask(%rip), %rdx
    call __rt_recget_ic
.Lfx18:
    movq %rax, %rdi
    movq -16(%rbp), %rsi
    movq $5, %rdx
    call __closure_call_2
    movq %rbp, %rsp
    popq %rbp
    ret
__rsr_ask:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail___rsr_ask:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop___rsr_ask:
    movq -8(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq $5, %rdx
    call __closure_call_2
    movq %rbp, %rsp
    popq %rbp
    ret
next_line:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_next_line:
    movq %rdi, -8(%rbp)
.Lloop_next_line:
    movq -8(%rbp), %rdi
    call __lume_bool
    pushq %rax
    movq -8(%rbp), %rdi
    call __lume_bool
    movq %rax, %rdi
    testq $7, %rdi
    jnz .Lfs21
    testq %rdi, %rdi
    jz .Lfs21
    movq (%rdi), %rax
    cmpq __ic20_line(%rip), %rax
    jne .Lfs21
    movq __ic20_line+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx21
.Lfs21:
    leaq __k_line(%rip), %rsi
    leaq __ic20_line(%rip), %rdx
    call __rt_recget_ic
.Lfx21:
    testb $1, %al
    jz .Lb19
    addq $2, %rax
    jno .Lc19
    subq $2, %rax
.Lb19:
    movq %rax, %rdi
    movq $3, %rsi
    call addv
.Lc19:
    pushq %rax
    movq $16, %rdi
    call alloc
    leaq __r_5_1452658985_113616866(%rip), %rcx
    movq %rcx, (%rax)
    popq %rcx
    movq %rcx, 8(%rax)
    movq %rax, %rsi
    popq %rdi
    call __lume_rec_update
    movq %rbp, %rsp
    popq %rbp
    ret
get_byte:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_get_byte:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop_get_byte:
    movq -8(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq %rsi, %rax
    testb $1, %al
    jz .Lb23
    sarq $1, %rax
    js .Lb23
    testq %rdi, %rdi
    jz .Lb23
    testq $7, %rdi
    jnz .Lb23
    cmpb $15, (%rdi)
    jne .Lb23
    movq (%rdi), %rcx
    shrq $8, %rcx
    cmpq %rcx, %rax
    jge .Lb23
    movzbq 8(%rdi,%rax), %rax
    leaq 1(%rax,%rax), %rax
    jmp .Lc23
.Lb23:
    call buf_get
.Lc23:
    testb $1, %al
    jz .Lb22
    addq $2, %rax
    jno .Lc22
    subq $2, %rax
.Lb22:
    movq %rax, %rdi
    movq $3, %rsi
    call addv
.Lc22:
    movq %rbp, %rsp
    popq %rbp
    ret
put_byte:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
.Ltail_put_byte:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
.Lloop_put_byte:
    movq -24(%rbp), %rax
    testb $1, %al
    jz .Lb24
    addq $2, %rax
    jno .Lc24
    subq $2, %rax
.Lb24:
    movq %rax, %rdi
    movq $3, %rsi
    call addv
.Lc24:
    movq %rax, %rdx
    movq -8(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq %rsi, %rax
    testb $1, %al
    jz .Lb25
    sarq $1, %rax
    js .Lb25
    testq %rdi, %rdi
    jz .Lb25
    testq $7, %rdi
    jnz .Lb25
    cmpb $15, (%rdi)
    jne .Lb25
    movq (%rdi), %rcx
    shrq $8, %rcx
    cmpq %rcx, %rax
    jge .Lb25
    movq %rdx, %r11
    sarq $1, %r11
    jnc .Lb25
    testq %r11, %r11
    js .Lb25
    cmpq $255, %r11
    jg .Lb25
    movq %rax, %rcx
    movq %r11, %rax
    movb %al, 8(%rdi,%rcx)
    movq %rdi, %rax
    jmp .Lc25
.Lb25:
    call buf_set
.Lc25:
    movq %rbp, %rsp
    popq %rbp
    ret
both:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_both:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop_both:
    movq -8(%rbp), %rax
    testb $1, %al
    jnz .Lv27
    call __rt_cond
.Lv27:
    cmpq $1, %rax
    je .Lsc_f26
    movq -16(%rbp), %rax
    testb $1, %al
    jnz .Lv28
    call __rt_cond
.Lv28:
    cmpq $1, %rax
    je .Lsc_f26
    movq -16(%rbp), %rax
    jmp .Lsc_x26
.Lsc_f26:
    movq $1, %rax
.Lsc_x26:
    movq %rbp, %rsp
    popq %rbp
    ret
neither:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_neither:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop_neither:
    movq -8(%rbp), %rax
    movq $1, %rsi
    cmpq %rsi, %rax
    je .Lc30
    testb $1, %al
    jnz .Lc30
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc30:
    jne .Lsc_f29
    movq -16(%rbp), %rax
    movq $1, %rsi
    cmpq %rsi, %rax
    je .Lc31
    testb $1, %al
    jnz .Lc31
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc31:
    jne .Lsc_f29
    movq $3, %rax
    jmp .Lsc_x29
.Lsc_f29:
    movq $1, %rax
.Lsc_x29:
    movq %rbp, %rsp
    popq %rbp
    ret
either_of:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_either_of:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop_either_of:
    movq -8(%rbp), %rax
    testb $1, %al
    jnz .Lv34
    call __rt_cond
.Lv34:
    cmpq $1, %rax
    jne .Lsk33
    movq -16(%rbp), %rax
    testb $1, %al
    jnz .Lv35
    call __rt_cond
.Lv35:
    cmpq $1, %rax
    je .Lsc_f32
.Lsk33:
    movq $3, %rax
    jmp .Lsc_x32
.Lsc_f32:
    movq $1, %rax
.Lsc_x32:
    movq %rbp, %rsp
    popq %rbp
    ret
half:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
    subq $16, %rsp
    movq %r12, -24(%rbp)
    movq %rbx, -32(%rbp)
.Lguard_half:
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lgen_half
.Ltail_half:
    movq %rdi, -8(%rbp)
    movq %rdi, %rbx
    movq %rsi, -16(%rbp)
    movq %rsi, %r12
.Lloop_half:
    movq %rbx, %rdi
    movq %r12, %rsi
    cmpq %rsi, %rdi
    jge .LtZq36
    movq %rbx, %rdi
    movq %r12, %rsi
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jo .LbZq40
    sarq $1, %rax
    movq %rax, %rcx
    sarq $63, %rax
    andq $1, %rax
    addq %rcx, %rax
    sarq $1, %rax
    leaq 1(%rax,%rax), %rax
    subq $2, %rax
    jo .LoZq38
    movq %rax, -16(%rbp)
    movq %rax, %r12
    jmp .Lloop_half
    jmp .LxZq36
.LtZq36:
    movq %rbx, %rax
.LxZq36:
    movq -24(%rbp), %r12
    movq -32(%rbp), %rbx
    movq %rbp, %rsp
    popq %rbp
    ret
.LbZq40:
    call addv
    jmp .Lc40
.LoZq38:
    addq $2, %rax
.LbZq38:
    movq %rax, %rdi
    movq $3, %rsi
    call __rt_sub
    jmp .Lc38
.Lreload_half:
    movq %rbx, %rdi
    movq %r12, %rsi
    jmp .Lguard_half
.Lgen_half:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lgloop_half:
    movq -8(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb37
    cmpq %rsi, %rdi
    jmp .Lc37
.Lb37:
    call cmpv
    cmpq $0, %rax
.Lc37:
    jl .Le36
    movq -8(%rbp), %rax
    jmp .Lx36
.Le36:
    movq -8(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb40
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc40
.Lb40:
    call addv
.Lc40:
    testb $1, %al
    jz .Lb39
    sarq $1, %rax
    movq %rax, %rcx
    sarq $63, %rax
    andq $1, %rax
    addq %rcx, %rax
    sarq $1, %rax
    leaq 1(%rax,%rax), %rax
    jmp .Lc39
.Lb39:
    movq %rax, %rdi
    movq $5, %rsi
    call __rt_div
.Lc39:
    testb $1, %al
    jz .Lb38
    subq $2, %rax
    jno .Lc38
    addq $2, %rax
.Lb38:
    movq %rax, %rdi
    movq $3, %rsi
    call __rt_sub
.Lc38:
    movq %rax, -16(%rbp)
    jmp .Lgloop_half
.Lx36:
    movq -24(%rbp), %r12
    movq -32(%rbp), %rbx
    movq %rbp, %rsp
    popq %rbp
    ret
    .section .rodata
.Ls_9_197612362_22546494:
    .quad 2305
    .asciz ", {n} is "
    .balign 8
__k_ask:
    .asciz "ask"
    .balign 8
__k_line:
    .asciz "line"
    .balign 8
__r_5_1452658985_113616866:
    .quad __r_5_1452658985_113616866
    .quad 260
    .quad __k_line
    .section .text
