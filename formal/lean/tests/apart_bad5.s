    .data
__r_39_888928689_704150116:
    .quad __r_39_888928689_704150116
    .quad 1028
    .quad __k_hit
    .quad __k_prefix_len
    .quad __k_next_hop_ip
    .quad __k_egress_port
    .balign 8
    .text
sw_lpm_scan:
    pushq %rbp
    movq %rsp, %rbp
    subq $48, %rsp
.Ltail_sw_lpm_scan:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
.Lloop_sw_lpm_scan:
    movq -24(%rbp), %rax
    testb $7, %al
    jnz .Lrsf2702
    testq %rax, %rax
    jz .Lrsf2702
    leaq __r_39_888928689_704150116(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lrsf2702
    movq $3, %rax
    jmp .Lrsx2702
.Lrsf2702:
    movq $1, %rax
.Lrsx2702:
    testb $1, %al
    jnz .Lv2701
    call __rt_cond
.Lv2701:
    cmpq $1, %rax
    je .Le2700
    movq -24(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs2704
    testq %rdi, %rdi
    jz .Lfs2704
    movq (%rdi), %rax
    cmpq __ic2703_hit(%rip), %rax
    jne .Lfs2704
    movq __ic2703_hit+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx2704
.Lfs2704:
    leaq __k_hit(%rip), %rsi
    leaq __ic2703_hit(%rip), %rdx
    call __rt_recget_ic
.Lfx2704:
    pushq %rax
    movq -24(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs2706
    testq %rdi, %rdi
    jz .Lfs2706
    movq (%rdi), %rax
    cmpq __ic2705_prefix_len(%rip), %rax
    jne .Lfs2706
    movq __ic2705_prefix_len+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx2706
.Lfs2706:
    leaq __k_prefix_len(%rip), %rsi
    leaq __ic2705_prefix_len(%rip), %rdx
    call __rt_recget_ic
.Lfx2706:
    pushq %rax
    movq -24(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs2708
    testq %rdi, %rdi
    jz .Lfs2708
    movq (%rdi), %rax
    cmpq __ic2707_next_hop_ip(%rip), %rax
    jne .Lfs2708
    movq __ic2707_next_hop_ip+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx2708
.Lfs2708:
    leaq __k_next_hop_ip(%rip), %rsi
    leaq __ic2707_next_hop_ip(%rip), %rdx
    call __rt_recget_ic
.Lfx2708:
    pushq %rax
    movq -24(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs2710
    testq %rdi, %rdi
    jz .Lfs2710
    movq (%rdi), %rax
    cmpq __ic2709_egress_port(%rip), %rax
    jne .Lfs2710
    movq __ic2709_egress_port+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx2710
.Lfs2710:
    leaq __k_egress_port(%rip), %rsi
    leaq __ic2709_egress_port(%rip), %rdx
    call __rt_recget_ic
.Lfx2710:
    movq %rax, %r9
    popq %r8
    popq %rcx
    popq %rdx
    movq -8(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq %rbp, %rsp
    popq %rbp
    jmp __rsr_sw_lpm_scan
    jmp .Lx2700
.Le2700:
    movq -8(%rbp), %rax
    movq %rax, -48(%rbp)
.Lm2711_0:
    movq -48(%rbp), %rax
    leaq __c_Nil_0(%rip), %rcx
    cmpq %rcx, %rax
    jne .Lm2711_1
    movq -24(%rbp), %rax
    jmp .Lm2711_end
.Lm2711_1:
    movq -48(%rbp), %rax
    testb $7, %al
    jnz .Lm2711_2
    leaq __c_Cons_2(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm2711_2
    movq -48(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -32(%rbp)
    movq -48(%rbp), %rax
    movq 16(%rax), %rax
    movq %rax, -40(%rbp)
    movq -32(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs2715
    testq %rdi, %rdi
    jz .Lfs2715
    movq (%rdi), %rax
    cmpq __ic2714_prefix_ip(%rip), %rax
    jne .Lfs2715
    movq __ic2714_prefix_ip+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx2715
.Lfs2715:
    leaq __k_prefix_ip(%rip), %rsi
    leaq __ic2714_prefix_ip(%rip), %rdx
    call __rt_recget_ic
.Lfx2715:
    pushq %rax
    movq -32(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs2717
    testq %rdi, %rdi
    jz .Lfs2717
    movq (%rdi), %rax
    cmpq __ic2716_prefix_len(%rip), %rax
    jne .Lfs2717
    movq __ic2716_prefix_len+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx2717
.Lfs2717:
    leaq __k_prefix_len(%rip), %rsi
    leaq __ic2716_prefix_len(%rip), %rdx
    call __rt_recget_ic
.Lfx2717:
    movq %rax, %rdx
    popq %rsi
    movq -16(%rbp), %rdi
    call ipv4_in_subnet
    movq $3, %rsi
    cmpq %rsi, %rax
    je .Lc2713
    testb $1, %al
    jnz .Lc2713
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc2713:
    jne .Le2712
    movq -32(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs2720
    testq %rdi, %rdi
    jz .Lfs2720
    movq (%rdi), %rax
    cmpq __ic2719_prefix_len(%rip), %rax
    jne .Lfs2720
    movq __ic2719_prefix_len+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx2720
.Lfs2720:
    leaq __k_prefix_len(%rip), %rsi
    leaq __ic2719_prefix_len(%rip), %rdx
    call __rt_recget_ic
.Lfx2720:
    pushq %rax
    movq -24(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs2722
    testq %rdi, %rdi
    jz .Lfs2722
    movq (%rdi), %rax
    cmpq __ic2721_prefix_len(%rip), %rax
    jne .Lfs2722
    movq __ic2721_prefix_len+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx2722
.Lfs2722:
    leaq __k_prefix_len(%rip), %rsi
    leaq __ic2721_prefix_len(%rip), %rdx
    call __rt_recget_ic
.Lfx2722:
    movq %rax, %rsi
    popq %rdi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb2718
    cmpq %rsi, %rdi
    jmp .Lc2718
.Lb2718:
    call cmpv
    cmpq $0, %rax
.Lc2718:
    jle .Le2712
    movq -40(%rbp), %rax
    pushq %rax
    movq -32(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs2724
    testq %rdi, %rdi
    jz .Lfs2724
    movq (%rdi), %rax
    cmpq __ic2723_prefix_len(%rip), %rax
    jne .Lfs2724
    movq __ic2723_prefix_len+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx2724
.Lfs2724:
    leaq __k_prefix_len(%rip), %rsi
    leaq __ic2723_prefix_len(%rip), %rdx
    call __rt_recget_ic
.Lfx2724:
    pushq %rax
    movq -32(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs2726
    testq %rdi, %rdi
    jz .Lfs2726
    movq (%rdi), %rax
    cmpq __ic2725_next_hop_ip(%rip), %rax
    jne .Lfs2726
    movq __ic2725_next_hop_ip+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx2726
.Lfs2726:
    leaq __k_next_hop_ip(%rip), %rsi
    leaq __ic2725_next_hop_ip(%rip), %rdx
    call __rt_recget_ic
.Lfx2726:
    pushq %rax
    movq -32(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs2728
    testq %rdi, %rdi
    jz .Lfs2728
    movq (%rdi), %rax
    cmpq __ic2727_egress_port(%rip), %rax
    jne .Lfs2728
    movq __ic2727_egress_port+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx2728
.Lfs2728:
    leaq __k_egress_port(%rip), %rsi
    leaq __ic2727_egress_port(%rip), %rdx
    call __rt_recget_ic
.Lfx2728:
    pushq %rax
    movq $40, %rdi
    call alloc
    leaq __r_39_888928689_704150116(%rip), %rcx
    movq %rcx, (%rax)
    popq %rcx
    movq %rcx, 32(%rax)
    popq %rcx
    movq %rcx, 24(%rax)
    popq %rcx
    movq %rcx, 16(%rax)
    movq $3, %rcx
    movq %rcx, 8(%rax)
    movq %rax, -24(%rbp)
    popq %rax
    movq %rax, -8(%rbp)
    jmp .Lloop_sw_lpm_scan
    jmp .Lx2712
.Le2712:
    movq -40(%rbp), %rax
    movq %rax, -8(%rbp)
    jmp .Lloop_sw_lpm_scan
.Lx2712:
    jmp .Lm2711_end
.Lm2711_2:
    jmp __rt_no_match
.Lm2711_end:
.Lx2700:
    movq %rbp, %rsp
    popq %rbp
    ret
__rsr_sw_lpm_scan:
    pushq %rbp
    movq %rsp, %rbp
    subq $80, %rsp
.Ltail___rsr_sw_lpm_scan:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
    movq %rcx, -32(%rbp)
    movq %r8, -40(%rbp)
    movq %r9, -48(%rbp)
.Lloop___rsr_sw_lpm_scan:
    movq -8(%rbp), %rax
    movq %rax, -72(%rbp)
.Lm2729_0:
    movq -72(%rbp), %rax
    leaq __c_Nil_0(%rip), %rcx
    cmpq %rcx, %rax
    jne .Lm2729_1
    movq $40, %rdi
    call alloc
    leaq __r_39_888928689_704150116(%rip), %rcx
    movq %rcx, (%rax)
    movq -24(%rbp), %rcx
    movq %rcx, 8(%rax)
    movq -32(%rbp), %rcx
    movq %rcx, 16(%rax)
    movq -40(%rbp), %rcx
    movq %rcx, 24(%rax)
    movq -48(%rbp), %rcx
    movq %rcx, 32(%rax)
    jmp .Lm2729_end
.Lm2729_1:
    movq -72(%rbp), %rax
    testb $7, %al
    jnz .Lm2729_2
    leaq __c_Cons_2(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm2729_2
    movq -72(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -56(%rbp)
    movq -72(%rbp), %rax
    movq 16(%rax), %rax
    movq %rax, -64(%rbp)
    movq -56(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs2733
    testq %rdi, %rdi
    jz .Lfs2733
    movq (%rdi), %rax
    cmpq __ic2732_prefix_ip(%rip), %rax
    jne .Lfs2733
    movq __ic2732_prefix_ip+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx2733
.Lfs2733:
    leaq __k_prefix_ip(%rip), %rsi
    leaq __ic2732_prefix_ip(%rip), %rdx
    call __rt_recget_ic
.Lfx2733:
    pushq %rax
    movq -56(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs2735
    testq %rdi, %rdi
    jz .Lfs2735
    movq (%rdi), %rax
    cmpq __ic2734_prefix_len(%rip), %rax
    jne .Lfs2735
    movq __ic2734_prefix_len+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx2735
.Lfs2735:
    leaq __k_prefix_len(%rip), %rsi
    leaq __ic2734_prefix_len(%rip), %rdx
    call __rt_recget_ic
.Lfx2735:
    movq %rax, %rdx
    popq %rsi
    movq -16(%rbp), %rdi
    call ipv4_in_subnet
    movq $3, %rsi
    cmpq %rsi, %rax
    je .Lc2731
    testb $1, %al
    jnz .Lc2731
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc2731:
    jne .Le2730
    movq -56(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs2738
    testq %rdi, %rdi
    jz .Lfs2738
    movq (%rdi), %rax
    cmpq __ic2737_prefix_len(%rip), %rax
    jne .Lfs2738
    movq __ic2737_prefix_len+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx2738
.Lfs2738:
    leaq __k_prefix_len(%rip), %rsi
    leaq __ic2737_prefix_len(%rip), %rdx
    call __rt_recget_ic
.Lfx2738:
    movq %rax, %rdi
    movq -32(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb2736
    cmpq %rsi, %rdi
    jmp .Lc2736
.Lb2736:
    call cmpv
    cmpq $0, %rax
.Lc2736:
    jle .Le2730
    movq -64(%rbp), %rax
    pushq %rax
    movq $3, %rax
    pushq %rax
    movq -56(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs2740
    testq %rdi, %rdi
    jz .Lfs2740
    movq (%rdi), %rax
    cmpq __ic2739_prefix_len(%rip), %rax
    jne .Lfs2740
    movq __ic2739_prefix_len+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx2740
.Lfs2740:
    leaq __k_prefix_len(%rip), %rsi
    leaq __ic2739_prefix_len(%rip), %rdx
    call __rt_recget_ic
.Lfx2740:
    pushq %rax
    movq -56(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs2742
    testq %rdi, %rdi
    jz .Lfs2742
    movq (%rdi), %rax
    cmpq __ic2741_next_hop_ip(%rip), %rax
    jne .Lfs2742
    movq __ic2741_next_hop_ip+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx2742
.Lfs2742:
    leaq __k_next_hop_ip(%rip), %rsi
    leaq __ic2741_next_hop_ip(%rip), %rdx
    call __rt_recget_ic
.Lfx2742:
    pushq %rax
    movq -56(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs2744
    testq %rdi, %rdi
    jz .Lfs2744
    movq (%rdi), %rax
    cmpq __ic2743_egress_port(%rip), %rax
    jne .Lfs2744
    movq __ic2743_egress_port+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx2744
.Lfs2744:
    leaq __k_egress_port(%rip), %rsi
    leaq __ic2743_egress_port(%rip), %rdx
    call __rt_recget_ic
.Lfx2744:
    movq %rax, -48(%rbp)
    popq %rax
    movq %rax, -40(%rbp)
    popq %rax
    movq %rax, -32(%rbp)
    popq %rax
    movq %rax, -24(%rbp)
    popq %rax
    movq %rax, -8(%rbp)
    jmp .Lloop___rsr_sw_lpm_scan
    jmp .Lx2730
.Le2730:
    movq -64(%rbp), %rax
    movq %rax, -8(%rbp)
    jmp .Lloop___rsr_sw_lpm_scan
.Lx2730:
    jmp .Lm2729_end
.Lm2729_2:
    jmp __rt_no_match
.Lm2729_end:
    movq %rbp, %rsp
    popq %rbp
    ret
sw_lpm_lookup:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_sw_lpm_lookup:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop_sw_lpm_lookup:
    movq -8(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq $1, %rdx
    movq $-1, %rcx
    movq $1, %r8
    movq $1, %r9
    call __rsr_sw_lpm_scan
    movq $1, %rbx
    movq %rbp, %rsp
    popq %rbp
    ret
