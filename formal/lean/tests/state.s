    .data
.Ls_16_451677315_896276426:
    .quad 4097
    .asciz "0123456789abcdef"
    .balign 8
.Ls_19_347028035_478075924:
    .quad 4865
    .asciz "illegal_instruction"
    .balign 8
__r_18_848493063_2102250383:
    .quad __r_18_848493063_2102250383
    .quad 1284
    .quad __k_st
    .quad __k_cause
    .quad __k_pc
    .quad __k_x
    .quad __k_ram
    .balign 8
    .text
lconc_wait_exit:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_lconc_wait_exit:
    movq %rdi, -8(%rbp)
.Lloop_lconc_wait_exit:
    movq -8(%rbp), %rax
    testb $1, %al
    jz .Lb1248
    cmpq $1, %rax
    jmp .Lc1248
.Lb1248:
    movq %rax, %rdi
    movq $1, %rsi
    call cmpv
    cmpq $0, %rax
.Lc1248:
    jl .Lsk1247
    movq -8(%rbp), %rax
    testb $1, %al
    jz .Lb1250
    sarq $1, %rax
    movq %rax, %rcx
    sarq $63, %rax
    andq $255, %rax
    addq %rcx, %rax
    sarq $8, %rax
    salq $8, %rax
    subq %rax, %rcx
    movq %rcx, %rax
    leaq 1(%rax,%rax), %rax
    jmp .Lc1250
.Lb1250:
    movq %rax, %rdi
    movq $513, %rsi
    call __rt_mod
.Lc1250:
    movq $255, %rsi
    cmpq %rsi, %rax
    je .Lc1249
    testb $1, %al
    jnz .Lc1249
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc1249:
    jne .Le1246
.Lsk1247:
    movq $3, %rax
    jmp .Lx1246
.Le1246:
    movq -8(%rbp), %rax
    testb $1, %al
    jz .Lb1253
    sarq $1, %rax
    movq %rax, %rcx
    sarq $63, %rax
    andq $255, %rax
    addq %rcx, %rax
    sarq $8, %rax
    salq $8, %rax
    subq %rax, %rcx
    movq %rcx, %rax
    leaq 1(%rax,%rax), %rax
    jmp .Lc1253
.Lb1253:
    movq %rax, %rdi
    movq $513, %rsi
    call __rt_mod
.Lc1253:
    movq $1, %rsi
    cmpq %rsi, %rax
    je .Lc1252
    testb $1, %al
    jnz .Lc1252
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc1252:
    jne .Le1251
    movq -8(%rbp), %rax
    testb $1, %al
    jz .Lb1254
    sarq $1, %rax
    movq %rax, %rcx
    sarq $63, %rax
    andq $255, %rax
    addq %rcx, %rax
    sarq $8, %rax
    leaq 1(%rax,%rax), %rax
    jmp .Lc1254
.Lb1254:
    movq %rax, %rdi
    movq $513, %rsi
    call __rt_div
.Lc1254:
    jmp .Lx1251
.Le1251:
    movq -8(%rbp), %rax
    testb $1, %al
    jz .Lb1256
    sarq $1, %rax
    movq %rax, %rcx
    sarq $63, %rax
    andq $127, %rax
    addq %rcx, %rax
    sarq $7, %rax
    salq $7, %rax
    subq %rax, %rcx
    movq %rcx, %rax
    leaq 1(%rax,%rax), %rax
    jmp .Lc1256
.Lb1256:
    movq %rax, %rdi
    movq $257, %rsi
    call __rt_mod
.Lc1256:
    movq %rax, %rsi
    movq $257, %rdi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb1255
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc1255
.Lb1255:
    call addv
.Lc1255:
.Lx1251:
.Lx1246:
    movq %rbp, %rsp
    popq %rbp
    ret
lconc_spawn_all:
    pushq %rbp
    movq %rsp, %rbp
    subq $64, %rsp
.Ltail_lconc_spawn_all:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
    movq %rcx, -32(%rbp)
.Lloop_lconc_spawn_all:
    movq -24(%rbp), %rax
    movq %rax, -64(%rbp)
.Lm1158_0:
    movq -64(%rbp), %rax
    leaq __c_Nil_0(%rip), %rcx
    cmpq %rcx, %rax
    jne .Lm1158_1
    leaq __c_Nil_0(%rip), %rax
    jmp .Lm1158_end
.Lm1158_1:
    movq -64(%rbp), %rax
    testb $7, %al
    jnz .Lm1158_2
    leaq __c_Cons_2(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm1158_2
    movq -64(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -40(%rbp)
    movq -64(%rbp), %rax
    movq 16(%rax), %rax
    movq %rax, -48(%rbp)
    movq -40(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs1160
    testq %rdi, %rdi
    jz .Lfs1160
    movq (%rdi), %rax
    cmpq __ic1159_lo(%rip), %rax
    jne .Lfs1160
    movq __ic1159_lo+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx1160
.Lfs1160:
    leaq __k_lo(%rip), %rsi
    leaq __ic1159_lo(%rip), %rdx
    call __rt_recget_ic
.Lfx1160:
    movq %rax, %rdi
    call str
    pushq %rax
    movq -40(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs1162
    testq %rdi, %rdi
    jz .Lfs1162
    movq (%rdi), %rax
    cmpq __ic1161_hi(%rip), %rax
    jne .Lfs1162
    movq __ic1161_hi+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx1162
.Lfs1162:
    leaq __k_hi(%rip), %rsi
    leaq __ic1161_hi(%rip), %rdx
    call __rt_recget_ic
.Lfx1162:
    movq %rax, %rdi
    call str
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
    movq -8(%rbp), %rdi
    movq $7810834, %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb1165
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc1165
.Lb1165:
    call addv
.Lc1165:
    pushq %rax
    movq -32(%rbp), %rdi
    call str
    movq %rax, %rsi
    popq %rdi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb1164
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc1164
.Lb1164:
    call addv
.Lc1164:
    movq %rax, %rdi
    movq $500186426914, %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb1163
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc1163
.Lb1163:
    call addv
.Lc1163:
    pushq %rax
    movq -8(%rbp), %rdi
    movq $7810834, %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb1168
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc1168
.Lb1168:
    call addv
.Lc1168:
    pushq %rax
    movq -32(%rbp), %rdi
    call str
    movq %rax, %rsi
    popq %rdi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb1167
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc1167
.Lb1167:
    call addv
.Lc1167:
    movq %rax, %rdi
    movq $491545505314, %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb1166
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc1166
.Lb1166:
    call addv
.Lc1166:
    movq %rax, %rcx
    popq %rdx
    popq %rsi
    movq -16(%rbp), %rdi
    call os_spawn_capture
    movq %rax, -56(%rbp)
    movq -32(%rbp), %rax
    testb $1, %al
    jz .Lb1169
    addq $2, %rax
    jno .Lc1169
    subq $2, %rax
.Lb1169:
    movq %rax, %rdi
    movq $3, %rsi
    call addv
.Lc1169:
    movq %rax, %rcx
    movq -8(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq -48(%rbp), %rdx
    call lconc_spawn_all
    pushq %rax
    movq $24, %rdi
    call alloc
    leaq __c_Cons_2(%rip), %rcx
    movq %rcx, (%rax)
    popq %rcx
    movq %rcx, 16(%rax)
    movq -56(%rbp), %rcx
    movq %rcx, 8(%rax)
    jmp .Lm1158_end
.Lm1158_2:
    jmp __rt_no_match
.Lm1158_end:
    movq %rbp, %rsp
    popq %rbp
    ret
lconc_parse_int_neg:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
    subq $32, %rsp
    movq %r14, -40(%rbp)
    movq %r13, -48(%rbp)
    movq %r12, -56(%rbp)
    movq %rbx, -64(%rbp)
.Lguard_lconc_parse_int_neg:
    movq %rsi, %rax
    andq %rdx, %rax
    andq %rcx, %rax
    testb $1, %al
    jz .Lgen_lconc_parse_int_neg
.Ltail_lconc_parse_int_neg:
    movq %rdi, -8(%rbp)
    movq %rdi, %r13
    movq %rsi, -16(%rbp)
    movq %rsi, %rbx
    movq %rdx, -24(%rbp)
    movq %rdx, %r14
    movq %rcx, -32(%rbp)
    movq %rcx, %r12
.Lloop_lconc_parse_int_neg:
    movq %rbx, %rdi
    movq %r14, %rsi
    cmpq %rsi, %rdi
    jge .LtZq1148
    movq %rbx, %rax
    addq $2, %rax
    jo .LoZq1150
    pushq %rax
    movq %r12, %rdi
    movq $21, %rsi
    movq %rdi, %rax
    sarq $1, %rax
    leaq -1(%rsi), %rcx
    imulq %rcx, %rax
    jo .LbZq1152
    incq %rax
    pushq %rax
    movq %r13, %rdi
    movq %rbx, %rsi
    call ord_at
    testb $1, %al
    jz .LbZq1153
    subq $96, %rax
    jo .LoZq1153
    movq %rax, %rsi
    popq %rdi
    leaq -1(%rsi), %rcx
    movq %rdi, %rax
    subq %rcx, %rax
    jo .LbZq1151
    movq %rax, -32(%rbp)
    movq %rax, %r12
    popq %rax
    movq %rax, -16(%rbp)
    movq %rax, %rbx
    jmp .Lloop_lconc_parse_int_neg
    jmp .LxZq1148
.LtZq1148:
    movq %r12, %rax
.LxZq1148:
    movq -40(%rbp), %r14
    movq -48(%rbp), %r13
    movq -56(%rbp), %r12
    movq -64(%rbp), %rbx
    movq %rbp, %rsp
    popq %rbp
    ret
.LoZq1150:
    subq $2, %rax
.LbZq1150:
    movq %rax, %rdi
    movq $3, %rsi
    call addv
    jmp .Lc1150
.LbZq1152:
    call __rt_mul
    jmp .Lc1152
.LoZq1153:
    addq $96, %rax
.LbZq1153:
    movq %rax, %rdi
    movq $97, %rsi
    call __rt_sub
    jmp .Lc1153
.LbZq1151:
    call __rt_sub
    jmp .Lc1151
.Lreload_lconc_parse_int_neg:
    movq %r13, %rdi
    movq %rbx, %rsi
    movq %r14, %rdx
    movq %r12, %rcx
    jmp .Lguard_lconc_parse_int_neg
.Lgen_lconc_parse_int_neg:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
    movq %rcx, -32(%rbp)
.Lgloop_lconc_parse_int_neg:
    movq -16(%rbp), %rdi
    movq -24(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb1149
    cmpq %rsi, %rdi
    jmp .Lc1149
.Lb1149:
    call cmpv
    cmpq $0, %rax
.Lc1149:
    jl .Le1148
    movq -32(%rbp), %rax
    jmp .Lx1148
.Le1148:
    movq -16(%rbp), %rax
    testb $1, %al
    jz .Lb1150
    addq $2, %rax
    jno .Lc1150
    subq $2, %rax
.Lb1150:
    movq %rax, %rdi
    movq $3, %rsi
    call addv
.Lc1150:
    pushq %rax
    movq -32(%rbp), %rdi
    movq $21, %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb1152
    movq %rdi, %rax
    sarq $1, %rax
    leaq -1(%rsi), %rcx
    imulq %rcx, %rax
    jo .Lb1152
    incq %rax
    jmp .Lc1152
.Lb1152:
    call __rt_mul
.Lc1152:
    pushq %rax
    movq -8(%rbp), %rdi
    movq -16(%rbp), %rsi
    call ord_at
    testb $1, %al
    jz .Lb1153
    subq $96, %rax
    jno .Lc1153
    addq $96, %rax
.Lb1153:
    movq %rax, %rdi
    movq $97, %rsi
    call __rt_sub
.Lc1153:
    movq %rax, %rsi
    popq %rdi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb1151
    leaq -1(%rsi), %rcx
    movq %rdi, %rax
    subq %rcx, %rax
    jno .Lc1151
.Lb1151:
    call __rt_sub
.Lc1151:
    movq %rax, -32(%rbp)
    popq %rax
    movq %rax, -16(%rbp)
    jmp .Lgloop_lconc_parse_int_neg
.Lx1148:
    movq -40(%rbp), %r14
    movq -48(%rbp), %r13
    movq -56(%rbp), %r12
    movq -64(%rbp), %rbx
    movq %rbp, %rsp
    popq %rbp
    ret
lconc_reach:
    pushq %rbp
    movq %rsp, %rbp
    subq $64, %rsp
.Ltail_lconc_reach:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
    movq %rcx, -32(%rbp)
.Lloop_lconc_reach:
    movq -8(%rbp), %rax
    movq %rax, -56(%rbp)
.Lm1113_0:
    movq -56(%rbp), %rax
    leaq __c_Nil_0(%rip), %rcx
    cmpq %rcx, %rax
    jne .Lm1113_1
    movq $1, %rax
    jmp .Lm1113_end
.Lm1113_1:
    movq -56(%rbp), %rax
    testb $7, %al
    jnz .Lm1113_2
    leaq __c_Cons_2(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm1113_2
    movq -56(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -40(%rbp)
    movq -56(%rbp), %rax
    movq 16(%rax), %rax
    movq %rax, -48(%rbp)
    movq -40(%rbp), %rdi
    movq -16(%rbp), %rsi
    call eqv
    cmpq $1, %rax
    jne .Le1114
    movq $3, %rax
    jmp .Lx1114
.Le1114:
    movq -40(%rbp), %rdi
    movq -32(%rbp), %rsi
    call lconc_mem_int
    movq $3, %rsi
    cmpq %rsi, %rax
    je .Lc1116
    testb $1, %al
    jnz .Lc1116
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc1116:
    jne .Le1115
    movq -48(%rbp), %rax
    movq %rax, -8(%rbp)
    jmp .Lloop_lconc_reach
    jmp .Lx1115
.Le1115:
    movq -40(%rbp), %rdi
    movq -24(%rbp), %rsi
    leaq __c_Nil_0(%rip), %rdx
    call lconc_succ
    movq %rax, %rdi
    movq -48(%rbp), %rsi
    call lconc_app
    pushq %rax
    movq $24, %rdi
    call alloc
    leaq __c_Cons_2(%rip), %rcx
    movq %rcx, (%rax)
    movq -40(%rbp), %rcx
    movq %rcx, 8(%rax)
    movq -32(%rbp), %rcx
    movq %rcx, 16(%rax)
    movq %rax, -32(%rbp)
    popq %rax
    movq %rax, -8(%rbp)
    jmp .Lloop_lconc_reach
.Lx1115:
.Lx1114:
    jmp .Lm1113_end
.Lm1113_2:
    jmp __rt_no_match
.Lm1113_end:
    movq %rbp, %rsp
    popq %rbp
    ret
lconc_succ:
    pushq %rbp
    movq %rsp, %rbp
    subq $48, %rsp
.Ltail_lconc_succ:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
.Lloop_lconc_succ:
    movq -16(%rbp), %rax
    movq %rax, -48(%rbp)
.Lm1107_0:
    movq -48(%rbp), %rax
    leaq __c_Nil_0(%rip), %rcx
    cmpq %rcx, %rax
    jne .Lm1107_1
    movq -24(%rbp), %rax
    jmp .Lm1107_end
.Lm1107_1:
    movq -48(%rbp), %rax
    testb $7, %al
    jnz .Lm1107_2
    leaq __c_Cons_2(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm1107_2
    movq -48(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -32(%rbp)
    movq -48(%rbp), %rax
    movq 16(%rax), %rax
    movq %rax, -40(%rbp)
    movq -40(%rbp), %rax
    pushq %rax
    movq -32(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs1110
    testq %rdi, %rdi
    jz .Lfs1110
    movq (%rdi), %rax
    cmpq __ic1109_a(%rip), %rax
    jne .Lfs1110
    movq __ic1109_a+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx1110
.Lfs1110:
    leaq __k_a(%rip), %rsi
    leaq __ic1109_a(%rip), %rdx
    call __rt_recget_ic
.Lfx1110:
    movq %rax, %rdi
    movq -8(%rbp), %rsi
    call eqv
    cmpq $1, %rax
    jne .Le1108
    movq -32(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs1112
    testq %rdi, %rdi
    jz .Lfs1112
    movq (%rdi), %rax
    cmpq __ic1111_b(%rip), %rax
    jne .Lfs1112
    movq __ic1111_b+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx1112
.Lfs1112:
    leaq __k_b(%rip), %rsi
    leaq __ic1111_b(%rip), %rdx
    call __rt_recget_ic
.Lfx1112:
    pushq %rax
    movq $24, %rdi
    call alloc
    leaq __c_Cons_2(%rip), %rcx
    movq %rcx, (%rax)
    popq %rcx
    movq %rcx, 8(%rax)
    movq -24(%rbp), %rcx
    movq %rcx, 16(%rax)
    jmp .Lx1108
.Le1108:
    movq -24(%rbp), %rax
.Lx1108:
    movq %rax, -24(%rbp)
    popq %rax
    movq %rax, -16(%rbp)
    jmp .Lloop_lconc_succ
    jmp .Lm1107_end
.Lm1107_2:
    jmp __rt_no_match
.Lm1107_end:
    movq %rbp, %rsp
    popq %rbp
    ret
los_skipws:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
    subq $32, %rsp
    movq %r13, -40(%rbp)
    movq %r12, -48(%rbp)
    movq %rbx, -56(%rbp)
.Lguard_los_skipws:
    movq %rsi, %rax
    andq %rdx, %rax
    testb $1, %al
    jz .Lgen_los_skipws
.Ltail_los_skipws:
    movq %rdi, -8(%rbp)
    movq %rdi, %r12
    movq %rsi, -16(%rbp)
    movq %rsi, %rbx
    movq %rdx, -24(%rbp)
    movq %rdx, %r13
.Lloop_los_skipws:
    movq %rbx, %rdi
    movq %r13, %rsi
    cmpq %rsi, %rdi
    jge .LtZq2
    movq %r12, %rdi
    movq %rbx, %rsi
    call at
    movq %rax, %rdi
    call los_isws
    testb $1, %al
    jnz .LvZq5
    call __rt_cond
.LvZq5:
    cmpq $1, %rax
    je .LeZq4
    movq %rbx, %rax
    addq $2, %rax
    jo .LoZq6
    movq %rax, -16(%rbp)
    movq %rax, %rbx
    jmp .Lloop_los_skipws
    jmp .LxZq4
.LeZq4:
    movq %rbx, %rax
.LxZq4:
    jmp .LxZq2
.LtZq2:
    movq %rbx, %rax
.LxZq2:
    movq -40(%rbp), %r13
    movq -48(%rbp), %r12
    movq -56(%rbp), %rbx
    movq %rbp, %rsp
    popq %rbp
    ret
.LoZq6:
    subq $2, %rax
.LbZq6:
    movq %rax, %rdi
    movq $3, %rsi
    call addv
    jmp .Lc6
.Lreload_los_skipws:
    movq %r12, %rdi
    movq %rbx, %rsi
    movq %r13, %rdx
    jmp .Lguard_los_skipws
.Lgen_los_skipws:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
.Lgloop_los_skipws:
    movq -16(%rbp), %rdi
    movq -24(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb3
    cmpq %rsi, %rdi
    jmp .Lc3
.Lb3:
    call cmpv
    cmpq $0, %rax
.Lc3:
    jl .Le2
    movq -16(%rbp), %rax
    jmp .Lx2
.Le2:
    movq -8(%rbp), %rdi
    movq -16(%rbp), %rsi
    call at
    movq %rax, %rdi
    call los_isws
    testb $1, %al
    jnz .Lv5
    call __rt_cond
.Lv5:
    cmpq $1, %rax
    je .Le4
    movq -16(%rbp), %rax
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
    jmp .Lgloop_los_skipws
    jmp .Lx4
.Le4:
    movq -16(%rbp), %rax
.Lx4:
.Lx2:
    movq -40(%rbp), %r13
    movq -48(%rbp), %r12
    movq -56(%rbp), %rbx
    movq %rbp, %rsp
    popq %rbp
    ret
los_find_ch:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
    subq $32, %rsp
    movq %r14, -40(%rbp)
    movq %r13, -48(%rbp)
    movq %r12, -56(%rbp)
    movq %rbx, -64(%rbp)
.Lguard_los_find_ch:
    movq %rdx, %rax
    andq %rcx, %rax
    testb $1, %al
    jz .Lgen_los_find_ch
.Ltail_los_find_ch:
    movq %rdi, -8(%rbp)
    movq %rdi, %r12
    movq %rsi, -16(%rbp)
    movq %rsi, %r13
    movq %rdx, -24(%rbp)
    movq %rdx, %rbx
    movq %rcx, -32(%rbp)
    movq %rcx, %r14
.Lloop_los_find_ch:
    movq %rbx, %rdi
    movq %r14, %rsi
    cmpq %rsi, %rdi
    jge .LtZq19
    movq %r12, %rdi
    movq %rbx, %rsi
    call at
    movq %rax, %rdi
    movq %r13, %rsi
    call eqv
    cmpq $1, %rax
    je .LtZq21
    movq %rbx, %rax
    addq $2, %rax
    jo .LoZq22
    movq %rax, -24(%rbp)
    movq %rax, %rbx
    jmp .Lloop_los_find_ch
    jmp .LxZq21
.LtZq21:
    movq %rbx, %rax
.LxZq21:
    jmp .LxZq19
.LtZq19:
    movq $-1, %rax
.LxZq19:
    movq -40(%rbp), %r14
    movq -48(%rbp), %r13
    movq -56(%rbp), %r12
    movq -64(%rbp), %rbx
    movq %rbp, %rsp
    popq %rbp
    ret
.LoZq22:
    subq $2, %rax
.LbZq22:
    movq %rax, %rdi
    movq $3, %rsi
    call addv
    jmp .Lc22
.Lreload_los_find_ch:
    movq %r12, %rdi
    movq %r13, %rsi
    movq %rbx, %rdx
    movq %r14, %rcx
    jmp .Lguard_los_find_ch
.Lgen_los_find_ch:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
    movq %rcx, -32(%rbp)
.Lgloop_los_find_ch:
    movq -24(%rbp), %rdi
    movq -32(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb20
    cmpq %rsi, %rdi
    jmp .Lc20
.Lb20:
    call cmpv
    cmpq $0, %rax
.Lc20:
    jl .Le19
    movq $-1, %rax
    jmp .Lx19
.Le19:
    movq -8(%rbp), %rdi
    movq -24(%rbp), %rsi
    call at
    movq %rax, %rdi
    movq -16(%rbp), %rsi
    call eqv
    cmpq $1, %rax
    jne .Le21
    movq -24(%rbp), %rax
    jmp .Lx21
.Le21:
    movq -24(%rbp), %rax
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
    movq %rax, -24(%rbp)
    jmp .Lgloop_los_find_ch
.Lx21:
.Lx19:
    movq -40(%rbp), %r14
    movq -48(%rbp), %r13
    movq -56(%rbp), %r12
    movq -64(%rbp), %rbx
    movq %rbp, %rsp
    popq %rbp
    ret
los_contains_str:
    pushq %rbp
    movq %rsp, %rbp
    subq $48, %rsp
    subq $32, %rsp
    movq %r14, -56(%rbp)
    movq %r13, -64(%rbp)
    movq %r12, -72(%rbp)
    movq %rbx, -80(%rbp)
.Lguard_los_contains_str:
    movq %rdx, %rax
    andq %rcx, %rax
    testb $1, %al
    jz .Lgen_los_contains_str
.Ltail_los_contains_str:
    movq %rdi, -8(%rbp)
    movq %rdi, %r13
    movq %rsi, -16(%rbp)
    movq %rsi, %r12
    movq %rdx, -24(%rbp)
    movq %rdx, %rbx
    movq %rcx, -32(%rbp)
    movq %rcx, %r14
.Lloop_los_contains_str:
    movq %r12, %rdi
    call count
    movq %rax, -40(%rbp)
    movq -40(%rbp), %rax
    movq $1, %rsi
    cmpq %rsi, %rax
    je .LcZq24
    testb $1, %al
    jnz .LcZq24
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.LcZq24:
    je .LtZq23
    movq %rbx, %rdi
    movq -40(%rbp), %rsi
    movq %rsi, %rax
    testb $1, %al
    jz .LbZq27
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jo .LbZq27
    movq %rax, %rdi
    movq %r14, %rsi
    cmpq %rsi, %rdi
    jg .LtZq25
    movq %rbx, %rdi
    movq -40(%rbp), %rsi
    movq %rsi, %rax
    testb $1, %al
    jz .LbZq29
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jo .LbZq29
    movq %rax, %rdx
    movq %r13, %rdi
    movq %rbx, %rsi
    call slice
    movq %rax, %rdi
    movq %r12, %rsi
    call eqv
    cmpq $1, %rax
    je .LtZq28
    movq %rbx, %rax
    addq $2, %rax
    jo .LoZq30
    movq %rax, -24(%rbp)
    movq %rax, %rbx
    jmp .Lloop_los_contains_str
    jmp .LxZq28
.LtZq28:
    movq $3, %rax
.LxZq28:
    jmp .LxZq25
.LtZq25:
    movq $1, %rax
.LxZq25:
    jmp .LxZq23
.LtZq23:
    movq $3, %rax
.LxZq23:
    movq -56(%rbp), %r14
    movq -64(%rbp), %r13
    movq -72(%rbp), %r12
    movq -80(%rbp), %rbx
    movq %rbp, %rsp
    popq %rbp
    ret
.LbZq27:
    call addv
    jmp .Lc27
.LbZq29:
    call addv
    jmp .Lc29
.LoZq30:
    subq $2, %rax
.LbZq30:
    movq %rax, %rdi
    movq $3, %rsi
    call addv
    jmp .Lc30
.Lreload_los_contains_str:
    movq %r13, %rdi
    movq %r12, %rsi
    movq %rbx, %rdx
    movq %r14, %rcx
    jmp .Lguard_los_contains_str
.Lgen_los_contains_str:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
    movq %rcx, -32(%rbp)
.Lgloop_los_contains_str:
    movq -16(%rbp), %rdi
    call count
    movq %rax, -40(%rbp)
    movq -40(%rbp), %rax
    movq $1, %rsi
    cmpq %rsi, %rax
    je .Lc24
    testb $1, %al
    jnz .Lc24
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc24:
    jne .Le23
    movq $3, %rax
    jmp .Lx23
.Le23:
    movq -24(%rbp), %rdi
    movq -40(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb27
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc27
.Lb27:
    call addv
.Lc27:
    movq %rax, %rdi
    movq -32(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb26
    cmpq %rsi, %rdi
    jmp .Lc26
.Lb26:
    call cmpv
    cmpq $0, %rax
.Lc26:
    jle .Le25
    movq $1, %rax
    jmp .Lx25
.Le25:
    movq -24(%rbp), %rdi
    movq -40(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb29
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc29
.Lb29:
    call addv
.Lc29:
    movq %rax, %rdx
    movq -8(%rbp), %rdi
    movq -24(%rbp), %rsi
    call slice
    movq %rax, %rdi
    movq -16(%rbp), %rsi
    call eqv
    cmpq $1, %rax
    jne .Le28
    movq $3, %rax
    jmp .Lx28
.Le28:
    movq -24(%rbp), %rax
    testb $1, %al
    jz .Lb30
    addq $2, %rax
    jno .Lc30
    subq $2, %rax
.Lb30:
    movq %rax, %rdi
    movq $3, %rsi
    call addv
.Lc30:
    movq %rax, -24(%rbp)
    jmp .Lgloop_los_contains_str
.Lx28:
.Lx25:
.Lx23:
    movq -56(%rbp), %r14
    movq -64(%rbp), %r13
    movq -72(%rbp), %r12
    movq -80(%rbp), %rbx
    movq %rbp, %rsp
    popq %rbp
    ret
fx_lerp:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
.Ltail_fx_lerp:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
.Lloop_fx_lerp:
    movq -16(%rbp), %rdi
    movq -8(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb12
    leaq -1(%rsi), %rcx
    movq %rdi, %rax
    subq %rcx, %rax
    jno .Lc12
.Lb12:
    call __rt_sub
.Lc12:
    movq %rax, %rdi
    movq -24(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb11
    movq %rdi, %rax
    sarq $1, %rax
    leaq -1(%rsi), %rcx
    imulq %rcx, %rax
    jo .Lb11
    incq %rax
    jmp .Lc11
.Lb11:
    call __rt_mul
.Lc11:
    testb $1, %al
    jz .Lb10
    sarq $1, %rax
    movq %rax, %rcx
    sarq $63, %rcx
    xorq %rcx, %rax
    subq %rcx, %rax
    pushq %rcx
    movq $-9002011107970261188, %rcx
    mulq %rcx
    movq %rdx, %rax
    shrq $9, %rax
    popq %rcx
    xorq %rcx, %rax
    subq %rcx, %rax
    leaq 1(%rax,%rax), %rax
    jmp .Lc10
.Lb10:
    movq %rax, %rdi
    movq $2001, %rsi
    call __rt_div
.Lc10:
    movq %rax, %rsi
    movq -8(%rbp), %rdi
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
    movq %rbp, %rsp
    popq %rbp
    ret
gfx_hex_nib:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_gfx_hex_nib:
    movq %rdi, -8(%rbp)
.Lloop_gfx_hex_nib:
    movq -8(%rbp), %rax
    testb $1, %al
    jz .Lb97
    sarq $1, %rax
    movq %rax, %rcx
    sarq $63, %rax
    andq $15, %rax
    addq %rcx, %rax
    sarq $4, %rax
    salq $4, %rax
    subq %rax, %rcx
    movq %rcx, %rax
    leaq 1(%rax,%rax), %rax
    jmp .Lc97
.Lb97:
    movq %rax, %rdi
    movq $33, %rsi
    call __rt_mod
.Lc97:
    testb $1, %al
    jz .Lb96
    addq $32, %rax
    jno .Lc96
    subq $32, %rax
.Lb96:
    movq %rax, %rdi
    movq $33, %rsi
    call addv
.Lc96:
    testb $1, %al
    jz .Lb95
    sarq $1, %rax
    movq %rax, %rcx
    sarq $63, %rax
    andq $15, %rax
    addq %rcx, %rax
    sarq $4, %rax
    salq $4, %rax
    subq %rax, %rcx
    movq %rcx, %rax
    leaq 1(%rax,%rax), %rax
    jmp .Lc95
.Lb95:
    movq %rax, %rdi
    movq $33, %rsi
    call __rt_mod
.Lc95:
    movq %rax, -16(%rbp)
    movq -16(%rbp), %rax
    testb $1, %al
    jz .Lb98
    addq $2, %rax
    jno .Lc98
    subq $2, %rax
.Lb98:
    movq %rax, %rdi
    movq $3, %rsi
    call addv
.Lc98:
    movq %rax, %rdx
    leaq .Ls_16_451677315_896276426(%rip), %rdi
    movq -16(%rbp), %rsi
    call slice
    movq %rbp, %rsp
    popq %rbp
    ret
gfx_hex_u8:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_gfx_hex_u8:
    movq %rdi, -8(%rbp)
.Lloop_gfx_hex_u8:
    movq -8(%rbp), %rax
    testb $1, %al
    jz .Lb101
    sarq $1, %rax
    movq %rax, %rcx
    sarq $63, %rax
    andq $255, %rax
    addq %rcx, %rax
    sarq $8, %rax
    salq $8, %rax
    subq %rax, %rcx
    movq %rcx, %rax
    leaq 1(%rax,%rax), %rax
    jmp .Lc101
.Lb101:
    movq %rax, %rdi
    movq $513, %rsi
    call __rt_mod
.Lc101:
    testb $1, %al
    jz .Lb100
    addq $512, %rax
    jno .Lc100
    subq $512, %rax
.Lb100:
    movq %rax, %rdi
    movq $513, %rsi
    call addv
.Lc100:
    testb $1, %al
    jz .Lb99
    sarq $1, %rax
    movq %rax, %rcx
    sarq $63, %rax
    andq $255, %rax
    addq %rcx, %rax
    sarq $8, %rax
    salq $8, %rax
    subq %rax, %rcx
    movq %rcx, %rax
    leaq 1(%rax,%rax), %rax
    jmp .Lc99
.Lb99:
    movq %rax, %rdi
    movq $513, %rsi
    call __rt_mod
.Lc99:
    movq %rax, -16(%rbp)
    movq -16(%rbp), %rax
    testb $1, %al
    jz .Lb103
    sarq $1, %rax
    movq %rax, %rcx
    sarq $63, %rax
    andq $15, %rax
    addq %rcx, %rax
    sarq $4, %rax
    leaq 1(%rax,%rax), %rax
    jmp .Lc103
.Lb103:
    movq %rax, %rdi
    movq $33, %rsi
    call __rt_div
.Lc103:
    movq %rax, %rdi
    call gfx_hex_nib
    pushq %rax
    movq -16(%rbp), %rax
    testb $1, %al
    jz .Lb104
    sarq $1, %rax
    movq %rax, %rcx
    sarq $63, %rax
    andq $15, %rax
    addq %rcx, %rax
    sarq $4, %rax
    salq $4, %rax
    subq %rax, %rcx
    movq %rcx, %rax
    leaq 1(%rax,%rax), %rax
    jmp .Lc104
.Lb104:
    movq %rax, %rdi
    movq $33, %rsi
    call __rt_mod
.Lc104:
    movq %rax, %rdi
    call gfx_hex_nib
    movq %rax, %rsi
    popq %rdi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb102
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc102
.Lb102:
    call addv
.Lc102:
    movq %rbp, %rsp
    popq %rbp
    ret
rgba_to_hex:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_rgba_to_hex:
    movq %rdi, -8(%rbp)
.Lloop_rgba_to_hex:
    movq -8(%rbp), %rdi
    call rgba_r
    movq %rax, %rdi
    call gfx_hex_u8
    movq %rax, %rsi
    movq $8970, %rdi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb118
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc118
.Lb118:
    call addv
.Lc118:
    pushq %rax
    movq -8(%rbp), %rdi
    call rgba_g
    movq %rax, %rdi
    call gfx_hex_u8
    movq %rax, %rsi
    popq %rdi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb117
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc117
.Lb117:
    call addv
.Lc117:
    pushq %rax
    movq -8(%rbp), %rdi
    call rgba_b
    movq %rax, %rdi
    call gfx_hex_u8
    movq %rax, %rsi
    popq %rdi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb116
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc116
.Lb116:
    call addv
.Lc116:
    movq %rbp, %rsp
    popq %rbp
    ret
rv_stop:
    pushq %rbp
    movq %rsp, %rbp
    subq $48, %rsp
.Ltail_rv_stop:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
    movq %rcx, -32(%rbp)
    movq %r8, -40(%rbp)
.Lloop_rv_stop:
    movq $48, %rdi
    call alloc
    leaq __r_18_848493063_2102250383(%rip), %rcx
    movq %rcx, (%rax)
    movq -8(%rbp), %rcx
    movq %rcx, 8(%rax)
    movq -16(%rbp), %rcx
    movq %rcx, 16(%rax)
    movq -24(%rbp), %rcx
    movq %rcx, 24(%rax)
    movq -32(%rbp), %rcx
    movq %rcx, 32(%rax)
    movq -40(%rbp), %rcx
    movq %rcx, 40(%rax)
    movq %rbp, %rsp
    popq %rbp
    ret
rv_ill:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
.Ltail_rv_ill:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
.Lloop_rv_ill:
    leaq .Ls_19_347028035_478075924(%rip), %rax
    movq %rax, -32(%rbp)
    movq $48, %rdi
    call alloc
    leaq __r_18_848493063_2102250383(%rip), %rcx
    movq %rcx, (%rax)
    movq $5, %rcx
    movq %rcx, 8(%rax)
    movq -32(%rbp), %rcx
    movq %rcx, 16(%rax)
    movq -8(%rbp), %rcx
    movq %rcx, 24(%rax)
    movq -16(%rbp), %rcx
    movq %rcx, 32(%rax)
    movq -24(%rbp), %rcx
    movq %rcx, 40(%rax)
    movq %rbp, %rsp
    popq %rbp
    ret
rv_ok:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
.Ltail_rv_ok:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
.Lloop_rv_ok:
    movq $48, %rdi
    call alloc
    leaq __r_18_848493063_2102250383(%rip), %rcx
    movq %rcx, (%rax)
    movq $1, %rcx
    movq %rcx, 8(%rax)
    movq $2, %rcx
    movq %rcx, 16(%rax)
    movq -8(%rbp), %rcx
    movq %rcx, 24(%rax)
    movq -16(%rbp), %rcx
    movq %rcx, 32(%rax)
    movq -24(%rbp), %rcx
    movq %rcx, 40(%rax)
    movq %rbp, %rsp
    popq %rbp
    ret
rv_wr:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
.Ltail_rv_wr:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
.Lloop_rv_wr:
    movq -16(%rbp), %rax
    movq $1, %rsi
    cmpq %rsi, %rax
    je .Lc4434
    testb $1, %al
    jnz .Lc4434
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc4434:
    jne .Le4433
    movq -8(%rbp), %rax
    jmp .Lx4433
.Le4433:
    movq -8(%rbp), %rdi
    movq $33, %rsi
    movq -16(%rbp), %rdx
    movq -24(%rbp), %rcx
    call rv_tset
.Lx4433:
    movq %rbp, %rsp
    popq %rbp
    ret
rv_x_op:
    pushq %rbp
    movq %rsp, %rbp
    subq $96, %rsp
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
    movq %rcx, -32(%rbp)
    movq %r8, -40(%rbp)
    movq %r9, -48(%rbp)
    movq 16(%rbp), %rax
    movq %rax, -56(%rbp)
    movq 24(%rbp), %rax
    movq %rax, -64(%rbp)
.Ltail_rv_x_op:
    movq -64(%rbp), %rdi
    movq -40(%rbp), %rsi
    movq -48(%rbp), %rdx
    movq -56(%rbp), %rcx
    call rv_alu
    movq %rax, -72(%rbp)
    movq -72(%rbp), %rax
    testb $1, %al
    jz .Lb4436
    cmpq $1, %rax
    jmp .Lc4436
.Lb4436:
    movq %rax, %rdi
    movq $1, %rsi
    call cmpv
    cmpq $0, %rax
.Lc4436:
    jge .Le4435
    movq -8(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq -24(%rbp), %rdx
    call rv_ill
    jmp .Lx4435
.Le4435:
    movq -8(%rbp), %rax
    testb $1, %al
    jz .Lb4437
    addq $8, %rax
    jno .Lc4437
    subq $8, %rax
.Lb4437:
    movq %rax, %rdi
    movq $9, %rsi
    call addv
.Lc4437:
    movq %rax, -80(%rbp)
    movq -16(%rbp), %rdi
    movq -32(%rbp), %rsi
    movq -72(%rbp), %rdx
    call rv_wr
    movq %rax, -88(%rbp)
    movq $48, %rdi
    call alloc
    leaq __r_18_848493063_2102250383(%rip), %rcx
    movq %rcx, (%rax)
    movq $1, %rcx
    movq %rcx, 8(%rax)
    movq $2, %rcx
    movq %rcx, 16(%rax)
    movq -80(%rbp), %rcx
    movq %rcx, 24(%rax)
    movq -88(%rbp), %rcx
    movq %rcx, 32(%rax)
    movq -24(%rbp), %rcx
    movq %rcx, 40(%rax)
.Lx4435:
    movq %rbp, %rsp
    popq %rbp
    ret
rv_tget:
    pushq %rbp
    movq %rsp, %rbp
    subq $64, %rsp
.Ltail_rv_tget:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
.Lloop_rv_tget:
    movq -8(%rbp), %rax
    movq %rax, -56(%rbp)
.Lm4279_0:
    movq -56(%rbp), %rax
    testb $7, %al
    jnz .Lm4279_1
    leaq __c_RvL_1(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm4279_1
    movq -56(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -32(%rbp)
    movq -32(%rbp), %rax
    jmp .Lm4279_end
.Lm4279_1:
    movq -56(%rbp), %rax
    testb $7, %al
    jnz .Lm4279_2
    leaq __c_RvT_2(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm4279_2
    movq -56(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -40(%rbp)
    movq -56(%rbp), %rax
    movq 16(%rax), %rax
    movq %rax, -48(%rbp)
    movq -24(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb4281
    cmpq %rsi, %rdi
    jmp .Lc4281
.Lb4281:
    call cmpv
    cmpq $0, %rax
.Lc4281:
    jge .Le4280
    movq -40(%rbp), %rax
    pushq %rax
    movq -16(%rbp), %rax
    testb $1, %al
    jz .Lb4282
    sarq $1, %rax
    movq %rax, %rcx
    sarq $63, %rax
    andq $1, %rax
    addq %rcx, %rax
    sarq $1, %rax
    leaq 1(%rax,%rax), %rax
    jmp .Lc4282
.Lb4282:
    movq %rax, %rdi
    movq $5, %rsi
    call __rt_div
.Lc4282:
    movq %rax, -16(%rbp)
    popq %rax
    movq %rax, -8(%rbp)
    jmp .Lloop_rv_tget
    jmp .Lx4280
.Le4280:
    movq -16(%rbp), %rax
    testb $1, %al
    jz .Lb4283
    sarq $1, %rax
    movq %rax, %rcx
    sarq $63, %rax
    andq $1, %rax
    addq %rcx, %rax
    sarq $1, %rax
    leaq 1(%rax,%rax), %rax
    jmp .Lc4283
.Lb4283:
    movq %rax, %rdi
    movq $5, %rsi
    call __rt_div
.Lc4283:
    pushq %rax
    movq -24(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb4284
    leaq -1(%rsi), %rcx
    movq %rdi, %rax
    subq %rcx, %rax
    jno .Lc4284
.Lb4284:
    call __rt_sub
.Lc4284:
    movq %rax, %rdx
    popq %rsi
    movq -48(%rbp), %rdi
    jmp .Ltail_rv_tget
.Lx4280:
    jmp .Lm4279_end
.Lm4279_2:
    jmp __rt_no_match
.Lm4279_end:
    movq %rbp, %rsp
    popq %rbp
    ret
rv_tset:
    pushq %rbp
    movq %rsp, %rbp
    subq $64, %rsp
.Ltail_rv_tset:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
    movq %rcx, -32(%rbp)
.Lloop_rv_tset:
    movq -8(%rbp), %rax
    movq %rax, -64(%rbp)
.Lm4285_0:
    movq -64(%rbp), %rax
    testb $7, %al
    jnz .Lm4285_1
    leaq __c_RvL_1(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm4285_1
    movq -64(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -40(%rbp)
    movq $16, %rdi
    call alloc
    leaq __c_RvL_1(%rip), %rcx
    movq %rcx, (%rax)
    movq -32(%rbp), %rcx
    movq %rcx, 8(%rax)
    jmp .Lm4285_end
.Lm4285_1:
    movq -64(%rbp), %rax
    testb $7, %al
    jnz .Lm4285_2
    leaq __c_RvT_2(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm4285_2
    movq -64(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -48(%rbp)
    movq -64(%rbp), %rax
    movq 16(%rax), %rax
    movq %rax, -56(%rbp)
    movq -24(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb4287
    cmpq %rsi, %rdi
    jmp .Lc4287
.Lb4287:
    call cmpv
    cmpq $0, %rax
.Lc4287:
    jge .Le4286
    movq -16(%rbp), %rax
    testb $1, %al
    jz .Lb4288
    sarq $1, %rax
    movq %rax, %rcx
    sarq $63, %rax
    andq $1, %rax
    addq %rcx, %rax
    sarq $1, %rax
    leaq 1(%rax,%rax), %rax
    jmp .Lc4288
.Lb4288:
    movq %rax, %rdi
    movq $5, %rsi
    call __rt_div
.Lc4288:
    movq %rax, %rsi
    movq -48(%rbp), %rdi
    movq -24(%rbp), %rdx
    movq -32(%rbp), %rcx
    call rv_tset
    pushq %rax
    movq $24, %rdi
    call alloc
    leaq __c_RvT_2(%rip), %rcx
    movq %rcx, (%rax)
    popq %rcx
    movq %rcx, 8(%rax)
    movq -56(%rbp), %rcx
    movq %rcx, 16(%rax)
    jmp .Lx4286
.Le4286:
    movq -16(%rbp), %rax
    testb $1, %al
    jz .Lb4289
    sarq $1, %rax
    movq %rax, %rcx
    sarq $63, %rax
    andq $1, %rax
    addq %rcx, %rax
    sarq $1, %rax
    leaq 1(%rax,%rax), %rax
    jmp .Lc4289
.Lb4289:
    movq %rax, %rdi
    movq $5, %rsi
    call __rt_div
.Lc4289:
    pushq %rax
    movq -24(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb4290
    leaq -1(%rsi), %rcx
    movq %rdi, %rax
    subq %rcx, %rax
    jno .Lc4290
.Lb4290:
    call __rt_sub
.Lc4290:
    movq %rax, %rdx
    popq %rsi
    movq -56(%rbp), %rdi
    movq -32(%rbp), %rcx
    call rv_tset
    pushq %rax
    movq $24, %rdi
    call alloc
    leaq __c_RvT_2(%rip), %rcx
    movq %rcx, (%rax)
    popq %rcx
    movq %rcx, 16(%rax)
    movq -48(%rbp), %rcx
    movq %rcx, 8(%rax)
.Lx4286:
    jmp .Lm4285_end
.Lm4285_2:
    jmp __rt_no_match
.Lm4285_end:
    movq %rbp, %rsp
    popq %rbp
    ret
