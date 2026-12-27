tz_num:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_tz_num:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop_tz_num:
    movq -8(%rbp), %rax
    cmpq $842229274, %rax
    jne .Le6951
    movq -16(%rbp), %rdi
    call tz_f32
    jmp .Lx6951
.Le6951:
    movq -8(%rbp), %rax
    movq $465726038562, %rcx
    cmpq %rcx, %rax
    jne .Le6952
    movq -16(%rbp), %rax
    movq $1, %rsi
    cmpq %rsi, %rax
    je .Lc6954
    testb $1, %al
    jnz .Lc6954
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc6954:
    jne .Le6953
    movq $111546413966890, %rax
    jmp .Lx6953
.Le6953:
    movq $435762132002, %rax
.Lx6953:
    jmp .Lx6952
.Le6952:
    movq -16(%rbp), %rdi
    call __tr_show
.Lx6952:
.Lx6951:
    movq %rbp, %rsp
    popq %rbp
    ret
tz_unb:
    pushq %rbp
    movq %rsp, %rbp
    subq $48, %rsp
.Ltail_tz_unb:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
    movq %rcx, -32(%rbp)
.Lloop_tz_unb:
    movq -8(%rbp), %rax
    movq $35, %rsi
    cmpq %rsi, %rax
    je .Lc5903
    testb $1, %al
    jnz .Lc5903
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc5903:
    jne .Le5902
    movq -16(%rbp), %rdi
    call __impl_Tensor_neg
    jmp .Lx5902
.Le5902:
    movq -8(%rbp), %rax
    movq $37, %rsi
    cmpq %rsi, %rax
    je .Lc5905
    testb $1, %al
    jnz .Lc5905
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc5905:
    jne .Le5904
    movq $57, %rdi
    movq -24(%rbp), %rsi
    call tz_un
    movq %rax, %rsi
    movq -16(%rbp), %rdi
    call __impl_Tensor_mul
    jmp .Lx5904
.Le5904:
    movq -8(%rbp), %rax
    movq $39, %rsi
    cmpq %rsi, %rax
    je .Lc5907
    testb $1, %al
    jnz .Lc5907
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc5907:
    jne .Le5906
    leaq __cr_38_1252011879_626009732(%rip), %rax
    movq %rax, %rsi
    movq -32(%rbp), %rdi
    call __impl_Tensor_mul
    movq %rax, %rsi
    movq -16(%rbp), %rdi
    call __impl_Tensor_div
    jmp .Lx5906
.Le5906:
    movq -8(%rbp), %rax
    movq $41, %rsi
    cmpq %rsi, %rax
    je .Lc5909
    testb $1, %al
    jnz .Lc5909
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc5909:
    jne .Le5908
    movq $25, %rdi
    movq -24(%rbp), %rsi
    movq $1, %rdx
    call tz_cmp
    movq %rax, %rsi
    movq -16(%rbp), %rdi
    call __impl_Tensor_mul
    jmp .Lx5908
.Le5908:
    movq -8(%rbp), %rax
    movq $43, %rsi
    cmpq %rsi, %rax
    je .Lc5911
    testb $1, %al
    jnz .Lc5911
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc5911:
    jne .Le5910
    movq -16(%rbp), %rdi
    movq -32(%rbp), %rsi
    call __impl_Tensor_mul
    jmp .Lx5910
.Le5910:
    movq -8(%rbp), %rax
    movq $45, %rsi
    cmpq %rsi, %rax
    je .Lc5913
    testb $1, %al
    jnz .Lc5913
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc5913:
    jne .Le5912
    movq -16(%rbp), %rdi
    movq -24(%rbp), %rsi
    call __impl_Tensor_div
    jmp .Lx5912
.Le5912:
    movq -8(%rbp), %rax
    movq $47, %rsi
    cmpq %rsi, %rax
    je .Lc5915
    testb $1, %al
    jnz .Lc5915
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc5915:
    jne .Le5914
    movq $49, %rdi
    movq -24(%rbp), %rsi
    call tz_un
    movq %rax, %rsi
    movq -16(%rbp), %rdi
    call __impl_Tensor_mul
    jmp .Lx5914
.Le5914:
    movq -8(%rbp), %rax
    movq $49, %rsi
    cmpq %rsi, %rax
    je .Lc5917
    testb $1, %al
    jnz .Lc5917
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc5917:
    jne .Le5916
    movq $47, %rdi
    movq -24(%rbp), %rsi
    call tz_un
    movq %rax, %rsi
    movq -16(%rbp), %rdi
    call __impl_Tensor_mul
    movq %rax, %rdi
    call __tr_neg
    jmp .Lx5916
.Le5916:
    movq -8(%rbp), %rax
    movq $51, %rsi
    cmpq %rsi, %rax
    je .Lc5919
    testb $1, %al
    jnz .Lc5919
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc5919:
    jne .Le5918
    leaq __cr_38_791062644_2059980698(%rip), %rax
    pushq %rax
    movq -32(%rbp), %rdi
    movq -32(%rbp), %rsi
    call __impl_Tensor_mul
    movq %rax, %rsi
    popq %rdi
    call __tr_sub
    movq %rax, %rsi
    movq -16(%rbp), %rdi
    call __impl_Tensor_mul
    jmp .Lx5918
.Le5918:
    movq -8(%rbp), %rax
    movq $53, %rsi
    cmpq %rsi, %rax
    je .Lc5921
    testb $1, %al
    jnz .Lc5921
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc5921:
    jne .Le5920
    movq -16(%rbp), %rdi
    movq -32(%rbp), %rsi
    call __impl_Tensor_mul
    pushq %rax
    leaq __cr_38_791062644_2059980698(%rip), %rax
    movq %rax, %rdi
    movq -32(%rbp), %rsi
    call __tr_sub
    movq %rax, %rsi
    popq %rdi
    call __tr_mul
    jmp .Lx5920
.Le5920:
    movq -24(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs5923
    testq %rdi, %rdi
    jz .Lfs5923
    movq (%rdi), %rax
    cmpq __ic5922_shape(%rip), %rax
    jne .Lfs5923
    movq __ic5922_shape+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx5923
.Lfs5923:
    leaq __k_shape(%rip), %rsi
    leaq __ic5922_shape(%rip), %rdx
    call __rt_recget_ic
.Lfx5923:
    pushq %rax
    movq -16(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs5925
    testq %rdi, %rdi
    jz .Lfs5925
    movq (%rdi), %rax
    cmpq __ic5924_dtype(%rip), %rax
    jne .Lfs5925
    movq __ic5924_dtype+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx5925
.Lfs5925:
    leaq __k_dtype(%rip), %rsi
    leaq __ic5924_dtype(%rip), %rdx
    call __rt_recget_ic
.Lfx5925:
    movq %rax, %rdx
    popq %rdi
    movq $1, %rsi
    call nda_full
    movq %rax, -40(%rbp)
    movq -40(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs5927
    testq %rdi, %rdi
    jz .Lfs5927
    movq (%rdi), %rax
    cmpq __ic5926_dtype(%rip), %rax
    jne .Lfs5927
    movq __ic5926_dtype+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx5927
.Lfs5927:
    leaq __k_dtype(%rip), %rsi
    leaq __ic5926_dtype(%rip), %rdx
    call __rt_recget_ic
.Lfx5927:
    pushq %rax
    movq -40(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs5929
    testq %rdi, %rdi
    jz .Lfs5929
    movq (%rdi), %rax
    cmpq __ic5928_shape(%rip), %rax
    jne .Lfs5929
    movq __ic5928_shape+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx5929
.Lfs5929:
    leaq __k_shape(%rip), %rsi
    leaq __ic5928_shape(%rip), %rdx
    call __rt_recget_ic
.Lfx5929:
    pushq %rax
    movq -40(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs5931
    testq %rdi, %rdi
    jz .Lfs5931
    movq (%rdi), %rax
    cmpq __ic5930_strides(%rip), %rax
    jne .Lfs5931
    movq __ic5930_strides+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx5931
.Lfs5931:
    leaq __k_strides(%rip), %rsi
    leaq __ic5930_strides(%rip), %rdx
    call __rt_recget_ic
.Lfx5931:
    pushq %rax
    movq -40(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs5933
    testq %rdi, %rdi
    jz .Lfs5933
    movq (%rdi), %rax
    cmpq __ic5932_offset(%rip), %rax
    jne .Lfs5933
    movq __ic5932_offset+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx5933
.Lfs5933:
    leaq __k_offset(%rip), %rsi
    leaq __ic5932_offset(%rip), %rdx
    call __rt_recget_ic
.Lfx5933:
    pushq %rax
    movq -40(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs5935
    testq %rdi, %rdi
    jz .Lfs5935
    movq (%rdi), %rax
    cmpq __ic5934_buf(%rip), %rax
    jne .Lfs5935
    movq __ic5934_buf+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx5935
.Lfs5935:
    leaq __k_buf(%rip), %rsi
    leaq __ic5934_buf(%rip), %rdx
    call __rt_recget_ic
.Lfx5935:
    pushq %rax
    movq $56, %rdi
    call alloc
    leaq __r_36_788546245_61827188(%rip), %rcx
    movq %rcx, (%rax)
    popq %rcx
    movq %rcx, 40(%rax)
    popq %rcx
    movq %rcx, 32(%rax)
    popq %rcx
    movq %rcx, 24(%rax)
    popq %rcx
    movq %rcx, 16(%rax)
    popq %rcx
    movq %rcx, 8(%rax)
    movq $1, %rcx
    movq %rcx, 48(%rax)
.Lx5920:
.Lx5918:
.Lx5916:
.Lx5914:
.Lx5912:
.Lx5910:
.Lx5908:
.Lx5906:
.Lx5904:
.Lx5902:
    movq %rbp, %rsp
    popq %rbp
    ret
tz_most:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
.Ltail_tz_most:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
.Lloop_tz_most:
    movq -16(%rbp), %rdi
    call tz_off
    pushq %rax
    movq -24(%rbp), %rdi
    call tz_off
    movq %rax, %rdx
    popq %rsi
    movq $21, %rdi
    call tz_cmp
    pushq %rax
    movq -8(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs6541
    testq %rdi, %rdi
    jz .Lfs6541
    movq (%rdi), %rax
    cmpq __ic6540_dtype(%rip), %rax
    jne .Lfs6541
    movq __ic6540_dtype+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx6541
.Lfs6541:
    leaq __k_dtype(%rip), %rsi
    leaq __ic6540_dtype(%rip), %rdx
    call __rt_recget_ic
.Lfx6541:
    movq %rax, %rsi
    popq %rdi
    call tz_cast
    movq %rax, -32(%rbp)
    movq -24(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs6543
    testq %rdi, %rdi
    jz .Lfs6543
    movq (%rdi), %rax
    cmpq __ic6542_shape(%rip), %rax
    jne .Lfs6543
    movq __ic6542_shape+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx6543
.Lfs6543:
    leaq __k_shape(%rip), %rsi
    leaq __ic6542_shape(%rip), %rdx
    call __rt_recget_ic
.Lfx6543:
    movq %rax, %rsi
    movq -32(%rbp), %rdi
    call tz_foldto
    movq %rax, %rsi
    movq -32(%rbp), %rdi
    call __impl_Tensor_div
    movq %rax, %rsi
    movq -8(%rbp), %rdi
    call __impl_Tensor_mul
    movq %rbp, %rsp
    popq %rbp
    ret
tz_build:
    pushq %rbp
    movq %rsp, %rbp
    subq $80, %rsp
.Ltail_tz_build:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
    movq %rcx, -32(%rbp)
    movq %r8, -40(%rbp)
    movq %r9, -48(%rbp)
.Lloop_tz_build:
    movq -32(%rbp), %rax
    movq %rax, -80(%rbp)
.Lm5797_0:
    movq -80(%rbp), %rax
    leaq __c_Nil_0(%rip), %rcx
    cmpq %rcx, %rax
    jne .Lm5797_1
    movq -24(%rbp), %rdi
    call __lume_bool
    pushq %rax
    movq -40(%rbp), %rdi
    call nda_rev
    movq %rax, %rsi
    popq %rdi
    call __closure_call_1
    movq %rax, %rcx
    movq -8(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq -48(%rbp), %rdx
    call nda_buf_write_val
    movq %rax, -56(%rbp)
    movq -48(%rbp), %rax
    testb $1, %al
    jz .Lb5798
    addq $2, %rax
    jno .Lc5798
    subq $2, %rax
.Lb5798:
    movq %rax, %rdi
    movq $3, %rsi
    call addv
.Lc5798:
    jmp .Lm5797_end
.Lm5797_1:
    movq -80(%rbp), %rax
    testb $7, %al
    jnz .Lm5797_2
    leaq __c_Cons_2(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm5797_2
    movq -80(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -64(%rbp)
    movq -80(%rbp), %rax
    movq 16(%rax), %rax
    movq %rax, -72(%rbp)
    subq $16, %rsp
    movq -8(%rbp), %rax
    pushq %rax
    movq -16(%rbp), %rax
    pushq %rax
    movq -24(%rbp), %rax
    pushq %rax
    movq -72(%rbp), %rax
    pushq %rax
    movq -40(%rbp), %rax
    pushq %rax
    movq -64(%rbp), %rax
    pushq %rax
    movq $1, %rax
    movq %rax, 48(%rsp)
    movq -48(%rbp), %rax
    movq %rax, 56(%rsp)
    popq %r9
    popq %r8
    popq %rcx
    popq %rdx
    popq %rsi
    popq %rdi
    call __rsr_tz_buildn
    addq $16, %rsp
    jmp .Lm5797_end
.Lm5797_2:
    jmp __rt_no_match
.Lm5797_end:
    movq %rbp, %rsp
    popq %rbp
    ret
tz_buildn:
    pushq %rbp
    movq %rsp, %rbp
    subq $48, %rsp
.Ltail_tz_buildn:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
    movq %rcx, -32(%rbp)
    movq %r8, -40(%rbp)
.Lloop_tz_buildn:
    movq -32(%rbp), %rax
    testb $7, %al
    jnz .Lrsf5801
    testq %rax, %rax
    jz .Lrsf5801
    leaq __r_10_2144508661_855365775(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lrsf5801
    movq $3, %rax
    jmp .Lrsx5801
.Lrsf5801:
    movq $1, %rax
.Lrsx5801:
    testb $1, %al
    jnz .Lv5800
    call __rt_cond
.Lv5800:
    cmpq $1, %rax
    je .Le5799
    subq $16, %rsp
    movq -8(%rbp), %rax
    pushq %rax
    movq -16(%rbp), %rax
    pushq %rax
    movq -24(%rbp), %rax
    pushq %rax
    movq -32(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs5803
    testq %rdi, %rdi
    jz .Lfs5803
    movq (%rdi), %rax
    cmpq __ic5802_sh(%rip), %rax
    jne .Lfs5803
    movq __ic5802_sh+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx5803
.Lfs5803:
    leaq __k_sh(%rip), %rsi
    leaq __ic5802_sh(%rip), %rdx
    call __rt_recget_ic
.Lfx5803:
    pushq %rax
    movq -32(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs5805
    testq %rdi, %rdi
    jz .Lfs5805
    movq (%rdi), %rax
    cmpq __ic5804_ix(%rip), %rax
    jne .Lfs5805
    movq __ic5804_ix+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx5805
.Lfs5805:
    leaq __k_ix(%rip), %rsi
    leaq __ic5804_ix(%rip), %rdx
    call __rt_recget_ic
.Lfx5805:
    pushq %rax
    movq -32(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs5807
    testq %rdi, %rdi
    jz .Lfs5807
    movq (%rdi), %rax
    cmpq __ic5806_n(%rip), %rax
    jne .Lfs5807
    movq __ic5806_n+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx5807
.Lfs5807:
    leaq __k_n(%rip), %rsi
    leaq __ic5806_n(%rip), %rdx
    call __rt_recget_ic
.Lfx5807:
    pushq %rax
    movq -32(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs5809
    testq %rdi, %rdi
    jz .Lfs5809
    movq (%rdi), %rax
    cmpq __ic5808_i(%rip), %rax
    jne .Lfs5809
    movq __ic5808_i+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx5809
.Lfs5809:
    leaq __k_i(%rip), %rsi
    leaq __ic5808_i(%rip), %rdx
    call __rt_recget_ic
.Lfx5809:
    movq %rax, 48(%rsp)
    movq -40(%rbp), %rax
    movq %rax, 56(%rsp)
    popq %r9
    popq %r8
    popq %rcx
    popq %rdx
    popq %rsi
    popq %rdi
    call __rsr_tz_buildn
    addq $16, %rsp
    jmp .Lx5799
.Le5799:
    movq -32(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs5813
    testq %rdi, %rdi
    jz .Lfs5813
    movq (%rdi), %rax
    cmpq __ic5812_i(%rip), %rax
    jne .Lfs5813
    movq __ic5812_i+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx5813
.Lfs5813:
    leaq __k_i(%rip), %rsi
    leaq __ic5812_i(%rip), %rdx
    call __rt_recget_ic
.Lfx5813:
    pushq %rax
    movq -32(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs5815
    testq %rdi, %rdi
    jz .Lfs5815
    movq (%rdi), %rax
    cmpq __ic5814_n(%rip), %rax
    jne .Lfs5815
    movq __ic5814_n+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx5815
.Lfs5815:
    leaq __k_n(%rip), %rsi
    leaq __ic5814_n(%rip), %rdx
    call __rt_recget_ic
.Lfx5815:
    movq %rax, %rsi
    popq %rdi
    call __tr_cmp
    testb $1, %al
    jz .Lb5811
    cmpq $1, %rax
    jmp .Lc5811
.Lb5811:
    movq %rax, %rdi
    movq $1, %rsi
    call cmpv
    cmpq $0, %rax
.Lc5811:
    jl .Le5810
    movq -40(%rbp), %rax
    jmp .Lx5810
.Le5810:
    movq -32(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs5817
    testq %rdi, %rdi
    jz .Lfs5817
    movq (%rdi), %rax
    cmpq __ic5816_sh(%rip), %rax
    jne .Lfs5817
    movq __ic5816_sh+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx5817
.Lfs5817:
    leaq __k_sh(%rip), %rsi
    leaq __ic5816_sh(%rip), %rdx
    call __rt_recget_ic
.Lfx5817:
    pushq %rax
    movq -32(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs5819
    testq %rdi, %rdi
    jz .Lfs5819
    movq (%rdi), %rax
    cmpq __ic5818_ix(%rip), %rax
    jne .Lfs5819
    movq __ic5818_ix+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx5819
.Lfs5819:
    leaq __k_ix(%rip), %rsi
    leaq __ic5818_ix(%rip), %rdx
    call __rt_recget_ic
.Lfx5819:
    pushq %rax
    movq -32(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs5821
    testq %rdi, %rdi
    jz .Lfs5821
    movq (%rdi), %rax
    cmpq __ic5820_n(%rip), %rax
    jne .Lfs5821
    movq __ic5820_n+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx5821
.Lfs5821:
    leaq __k_n(%rip), %rsi
    leaq __ic5820_n(%rip), %rdx
    call __rt_recget_ic
.Lfx5821:
    pushq %rax
    movq -32(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs5823
    testq %rdi, %rdi
    jz .Lfs5823
    movq (%rdi), %rax
    cmpq __ic5822_i(%rip), %rax
    jne .Lfs5823
    movq __ic5822_i+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx5823
.Lfs5823:
    leaq __k_i(%rip), %rsi
    leaq __ic5822_i(%rip), %rdx
    call __rt_recget_ic
.Lfx5823:
    movq %rax, %rdi
    movq $3, %rsi
    call __tr_add
    pushq %rax
    movq $40, %rdi
    call alloc
    leaq __r_10_2144508661_855365775(%rip), %rcx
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
    movq -32(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs5825
    testq %rdi, %rdi
    jz .Lfs5825
    movq (%rdi), %rax
    cmpq __ic5824_sh(%rip), %rax
    jne .Lfs5825
    movq __ic5824_sh+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx5825
.Lfs5825:
    leaq __k_sh(%rip), %rsi
    leaq __ic5824_sh(%rip), %rdx
    call __rt_recget_ic
.Lfx5825:
    pushq %rax
    movq -32(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs5827
    testq %rdi, %rdi
    jz .Lfs5827
    movq (%rdi), %rax
    cmpq __ic5826_i(%rip), %rax
    jne .Lfs5827
    movq __ic5826_i+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx5827
.Lfs5827:
    leaq __k_i(%rip), %rsi
    leaq __ic5826_i(%rip), %rdx
    call __rt_recget_ic
.Lfx5827:
    pushq %rax
    movq -32(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs5829
    testq %rdi, %rdi
    jz .Lfs5829
    movq (%rdi), %rax
    cmpq __ic5828_ix(%rip), %rax
    jne .Lfs5829
    movq __ic5828_ix+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx5829
.Lfs5829:
    leaq __k_ix(%rip), %rsi
    leaq __ic5828_ix(%rip), %rdx
    call __rt_recget_ic
.Lfx5829:
    pushq %rax
    movq $24, %rdi
    call alloc
    leaq __c_Cons_2(%rip), %rcx
    movq %rcx, (%rax)
    popq %rcx
    movq %rcx, 16(%rax)
    popq %rcx
    movq %rcx, 8(%rax)
    movq %rax, %r8
    popq %rcx
    movq -8(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq -24(%rbp), %rdx
    movq -40(%rbp), %r9
    call tz_build
    movq %rax, -40(%rbp)
    popq %rax
    movq %rax, -32(%rbp)
    jmp .Lloop_tz_buildn
.Lx5810:
.Lx5799:
    movq %rbp, %rsp
    popq %rbp
    ret
tz_begin:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_tz_begin:
.Lloop_tz_begin:
    movq $1, %rdi
    call __lume_global_get
    movq %rax, %rdi
    call __lume_cell_get
    movq %rax, %rdi
    movq $3, %rsi
    call __tr_add
    movq %rax, -8(%rbp)
    movq $1, %rdi
    call __lume_global_get
    movq %rax, %rdi
    movq -8(%rbp), %rsi
    call __lume_cell_set
    movq %rax, -16(%rbp)
    movq -8(%rbp), %rax
    movq %rbp, %rsp
    popq %rbp
    ret
tz_ediff:
    pushq %rbp
    movq %rsp, %rbp
    subq $48, %rsp
.Ltail_tz_ediff:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
    movq %rcx, -32(%rbp)
.Lloop_tz_ediff:
    movq $9994, %rdi
    movq -16(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb6730
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc6730
.Lb6730:
    call addv
.Lc6730:
    movq %rax, %rdi
    leaq .Ls_13_801125911_585545273(%rip), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb6729
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc6729
.Lb6729:
    call addv
.Lc6729:
    movq %rax, %rdi
    movq -8(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb6728
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc6728
.Lb6728:
    call addv
.Lc6728:
    movq %rax, %rdi
    movq $35680057042730, %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb6727
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc6727
.Lb6727:
    call addv
.Lc6727:
    pushq %rax
    movq -24(%rbp), %rdi
    call str
    movq %rax, %rsi
    popq %rdi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb6726
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc6726
.Lb6726:
    call addv
.Lc6726:
    movq %rax, %rdi
    movq $35615720677418, %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb6725
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc6725
.Lb6725:
    call addv
.Lc6725:
    pushq %rax
    movq -32(%rbp), %rdi
    call str
    movq %rax, %rsi
    popq %rdi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb6724
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc6724
.Lb6724:
    call addv
.Lc6724:
    movq %rax, -40(%rbp)
    leaq .Ls_34_2004633922_128615699(%rip), %rdi
    movq -40(%rbp), %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb6732
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc6732
.Lb6732:
    call addv
.Lc6732:
    movq %rax, %rdi
    movq $2570, %rsi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb6731
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc6731
.Lb6731:
    call addv
.Lc6731:
    movq %rax, %rdi
    movq $1, %rax
    movq %rbp, %rsp
    popq %rbp
    ret
nda_app:
    pushq %rbp
    movq %rsp, %rbp
    subq $48, %rsp
.Ltail_nda_app:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop_nda_app:
    movq -16(%rbp), %rax
    testb $7, %al
    jnz .Lrsf1933
    testq %rax, %rax
    jz .Lrsf1933
    leaq __c_Cons_2(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lrsf1933
    movq 16(%rax), %rax
    leaq __c_Nil_0(%rip), %rcx
    cmpq %rcx, %rax
    jne .Lrsf1933
    movq $3, %rax
    jmp .Lrsx1933
.Lrsf1933:
    movq $1, %rax
.Lrsx1933:
    testb $1, %al
    jnz .Lv1932
    call __rt_cond
.Lv1932:
    cmpq $1, %rax
    je .Le1931
    movq -16(%rbp), %rdi
    movq $1, %rsi
    call lidx
    movq %rax, %rsi
    movq -8(%rbp), %rdi
    movq %rbp, %rsp
    popq %rbp
    jmp __rsr_nda_app
    jmp .Lx1931
.Le1931:
    movq -8(%rbp), %rax
    movq %rax, -40(%rbp)
.Lm1934_0:
    movq -40(%rbp), %rax
    leaq __c_Nil_0(%rip), %rcx
    cmpq %rcx, %rax
    jne .Lm1934_1
    movq -16(%rbp), %rax
    jmp .Lm1934_end
.Lm1934_1:
    movq -40(%rbp), %rax
    testb $7, %al
    jnz .Lm1934_2
    leaq __c_Cons_2(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm1934_2
    movq -40(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -24(%rbp)
    movq -40(%rbp), %rax
    movq 16(%rax), %rax
    movq %rax, -32(%rbp)
    movq -32(%rbp), %rdi
    movq -16(%rbp), %rsi
    call nda_app
    pushq %rax
    movq $24, %rdi
    call alloc
    leaq __c_Cons_2(%rip), %rcx
    movq %rcx, (%rax)
    popq %rcx
    movq %rcx, 16(%rax)
    movq -24(%rbp), %rcx
    movq %rcx, 8(%rax)
    jmp .Lm1934_end
.Lm1934_2:
    jmp __rt_no_match
.Lm1934_end:
.Lx1931:
    movq %rbp, %rsp
    popq %rbp
    ret
t_catch_add:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
.Ltail_t_catch_add:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop_t_catch_add:
    movq __rt_try_n(%rip), %rcx
    movq %rcx, %r11
    salq $2, %rcx
    addq %r11, %rcx
    salq $3, %rcx
    leaq __rt_try_regs(%rip), %r11
    addq %r11, %rcx
    movq %rbx, (%rcx)
    movq %r12, 8(%rcx)
    movq %r13, 16(%rcx)
    movq %r14, 24(%rcx)
    movq %r15, 32(%rcx)
    call __lume_try_begin
    movq %rax, %rcx
    shrq $1, %rcx
    movq __rt_try_n(%rip), %r11
    addq %r11, %rcx
    subq $1, %rcx
    movq %rcx, %r11
    salq $2, %rcx
    addq %r11, %rcx
    salq $3, %rcx
    leaq __rt_try_regs(%rip), %r11
    addq %r11, %rcx
    movq (%rcx), %rbx
    movq 8(%rcx), %r12
    movq 16(%rcx), %r13
    movq 24(%rcx), %r14
    movq 32(%rcx), %r15
    cmpq $3, %rax
    jne .Lwt8929
    movq %rax, %rdi
    call __rt_wipe_keep
.Lwt8929:
    movq $1, %rsi
    cmpq %rsi, %rax
    je .Lc8928
    testb $1, %al
    jnz .Lc8928
    movq %rax, %rdi
    call eqv
    cmpq $1, %rax
.Lc8928:
    jne .Le8927
    movq -8(%rbp), %rdi
    movq -16(%rbp), %rsi
    call tensor_add
    movq %rax, -24(%rbp)
    call __lume_try_end
    movq %rax, -32(%rbp)
    movq $2, %rax
    jmp .Lx8927
.Le8927:
    call __lume_try_msg
.Lx8927:
    movq %rbp, %rsp
    popq %rbp
    ret
tz_gavep:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
    subq $32, %rsp
    movq %r14, -40(%rbp)
    movq %r13, -48(%rbp)
    movq %r12, -56(%rbp)
    movq %rbx, -64(%rbp)
.Lguard_tz_gavep:
    movq %rcx, %rax
    testb $1, %al
    jz .Lgen_tz_gavep
.Ltail_tz_gavep:
    movq %rdi, -8(%rbp)
    movq %rdi, %r13
    movq %rsi, -16(%rbp)
    movq %rsi, %r14
    movq %rdx, -24(%rbp)
    movq %rdx, %r12
    movq %rcx, -32(%rbp)
    movq %rcx, %rbx
.Lloop_tz_gavep:
    movq %rbx, %rax
    cmpq $1, %rax
    jl .LtZq7266
    movq %r13, %rdi
    movq %rbx, %rsi
    call __lume_part
    pushq %rax
    movq %r14, %rdi
    movq %rbx, %rsi
    call __lume_part
    movq %rax, %rsi
    popq %rdi
    call tz_gave
    movq %rax, %rdx
    movq %r12, %rdi
    movq %rbx, %rsi
    call __lume_setpart
    pushq %rax
    movq %rbx, %rax
    subq $2, %rax
    jo .LoZq7268
    movq %rax, -32(%rbp)
    movq %rax, %rbx
    popq %rax
    movq %rax, -24(%rbp)
    movq %rax, %r12
    jmp .Lloop_tz_gavep
    jmp .LxZq7266
.LtZq7266:
    movq %r12, %rax
.LxZq7266:
    movq -40(%rbp), %r14
    movq -48(%rbp), %r13
    movq -56(%rbp), %r12
    movq -64(%rbp), %rbx
    movq %rbp, %rsp
    popq %rbp
    ret
.LoZq7268:
    addq $2, %rax
.LbZq7268:
    movq %rax, %rdi
    movq $3, %rsi
    call __rt_sub
    jmp .Lc7268
.Lreload_tz_gavep:
    movq %r13, %rdi
    movq %r14, %rsi
    movq %r12, %rdx
    movq %rbx, %rcx
    jmp .Lguard_tz_gavep
.Lgen_tz_gavep:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
    movq %rdx, -24(%rbp)
    movq %rcx, -32(%rbp)
.Lgloop_tz_gavep:
    movq -32(%rbp), %rax
    testb $1, %al
    jz .Lb7267
    cmpq $1, %rax
    jmp .Lc7267
.Lb7267:
    movq %rax, %rdi
    movq $1, %rsi
    call cmpv
    cmpq $0, %rax
.Lc7267:
    jge .Le7266
    movq -24(%rbp), %rax
    jmp .Lx7266
.Le7266:
    movq -8(%rbp), %rdi
    movq -32(%rbp), %rsi
    call __lume_part
    pushq %rax
    movq -16(%rbp), %rdi
    movq -32(%rbp), %rsi
    call __lume_part
    movq %rax, %rsi
    popq %rdi
    call tz_gave
    movq %rax, %rdx
    movq -24(%rbp), %rdi
    movq -32(%rbp), %rsi
    call __lume_setpart
    pushq %rax
    movq -32(%rbp), %rax
    testb $1, %al
    jz .Lb7268
    subq $2, %rax
    jno .Lc7268
    addq $2, %rax
.Lb7268:
    movq %rax, %rdi
    movq $3, %rsi
    call __rt_sub
.Lc7268:
    movq %rax, -32(%rbp)
    popq %rax
    movq %rax, -24(%rbp)
    jmp .Lgloop_tz_gavep
.Lx7266:
    movq -40(%rbp), %r14
    movq -48(%rbp), %r13
    movq -56(%rbp), %r12
    movq -64(%rbp), %rbx
    movq %rbp, %rsp
    popq %rbp
    ret
tensor_order:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
.Ltail_tensor_order:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop_tensor_order:
    movq -8(%rbp), %rdi
    call __lume_bool
    movq %rax, %rdi
    call tz_single
    movq %rax, -24(%rbp)
    movq -16(%rbp), %rdi
    call __lume_bool
    movq %rax, %rdi
    call tz_single
    movq %rax, -32(%rbp)
    movq -24(%rbp), %rdi
    movq -32(%rbp), %rsi
    call __tr_cmp
    testb $1, %al
    jz .Lb7591
    cmpq $1, %rax
    jmp .Lc7591
.Lb7591:
    movq %rax, %rdi
    movq $1, %rsi
    call cmpv
    cmpq $0, %rax
.Lc7591:
    jge .Le7590
    movq $-1, %rax
    jmp .Lx7590
.Le7590:
    movq -24(%rbp), %rdi
    movq -32(%rbp), %rsi
    call __tr_cmp
    testb $1, %al
    jz .Lb7593
    cmpq $1, %rax
    jmp .Lc7593
.Lb7593:
    movq %rax, %rdi
    movq $1, %rsi
    call cmpv
    cmpq $0, %rax
.Lc7593:
    jle .Le7592
    movq $3, %rax
    jmp .Lx7592
.Le7592:
    movq $1, %rax
.Lx7592:
.Lx7590:
    movq %rbp, %rsp
    popq %rbp
    ret
tensor_matmul:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
.Ltail_tensor_matmul:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop_tensor_matmul:
    movq -8(%rbp), %rdi
    call __lume_bool
    pushq %rax
    movq -16(%rbp), %rdi
    call __lume_bool
    movq %rax, %rsi
    popq %rdi
    call __tr_matmul_a2
    movq %rbp, %rsp
    popq %rbp
    ret
tz_oxname2:
    pushq %rbp
    movq %rsp, %rbp
    subq $64, %rsp
.Ltail_tz_oxname2:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop_tz_oxname2:
    movq -8(%rbp), %rax
    movq %rax, -56(%rbp)
.Lm8295_0:
    movq -56(%rbp), %rax
    leaq __c_Nil_0(%rip), %rcx
    cmpq %rcx, %rax
    jne .Lm8295_1
    movq $1, %rax
    jmp .Lm8295_end
.Lm8295_1:
    movq -56(%rbp), %rax
    testb $7, %al
    jnz .Lm8295_2
    leaq __c_Cons_2(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm8295_2
    movq -56(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -24(%rbp)
    movq -56(%rbp), %rax
    movq 16(%rax), %rax
    movq %rax, -32(%rbp)
    movq -16(%rbp), %rdi
    call nda_hd
    movq %rax, -40(%rbp)
    movq -40(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs8297
    testq %rdi, %rdi
    jz .Lfs8297
    movq (%rdi), %rax
    cmpq __ic8296_node(%rip), %rax
    jne .Lfs8297
    movq __ic8296_node+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx8297
.Lfs8297:
    leaq __k_node(%rip), %rsi
    leaq __ic8296_node(%rip), %rdx
    call __rt_recget_ic
.Lfx8297:
    movq %rax, %rdi
    testq $7, %rdi
    jnz .Lfs8299
    testq %rdi, %rdi
    jz .Lfs8299
    movq (%rdi), %rax
    cmpq __ic8298_g(%rip), %rax
    jne .Lfs8299
    movq __ic8298_g+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx8299
.Lfs8299:
    leaq __k_g(%rip), %rsi
    leaq __ic8298_g(%rip), %rdx
    call __rt_recget_ic
.Lfx8299:
    pushq %rax
    movq -24(%rbp), %rdi
    testq $7, %rdi
    jnz .Lfs8302
    testq %rdi, %rdi
    jz .Lfs8302
    movq (%rdi), %rax
    cmpq __ic8301_name(%rip), %rax
    jne .Lfs8302
    movq __ic8301_name+8(%rip), %rax
    movq (%rdi,%rax), %rax
    jmp .Lfx8302
.Lfs8302:
    leaq __k_name(%rip), %rsi
    leaq __ic8301_name(%rip), %rdx
    call __rt_recget_ic
.Lfx8302:
    movq %rax, %rsi
    movq $32266, %rdi
    movq %rdi, %rax
    andq %rsi, %rax
    testb $1, %al
    jz .Lb8300
    leaq -1(%rdi), %rax
    addq %rsi, %rax
    jno .Lc8300
.Lb8300:
    call addv
.Lc8300:
    movq %rax, %rsi
    popq %rdi
    call __lume_cell_set
    movq %rax, -48(%rbp)
    movq -16(%rbp), %rdi
    call nda_tl
    movq %rax, %rsi
    movq -32(%rbp), %rdi
    jmp .Ltail_tz_oxname2
    jmp .Lm8295_end
.Lm8295_2:
    jmp __rt_no_match
.Lm8295_end:
    movq %rbp, %rsp
    popq %rbp
    ret
__rsr_nda_app:
    pushq %rbp
    movq %rsp, %rbp
    subq $48, %rsp
.Ltail___rsr_nda_app:
    movq %rdi, -8(%rbp)
    movq %rsi, -16(%rbp)
.Lloop___rsr_nda_app:
    movq -8(%rbp), %rax
    movq %rax, -40(%rbp)
.Lm1935_0:
    movq -40(%rbp), %rax
    leaq __c_Nil_0(%rip), %rcx
    cmpq %rcx, %rax
    jne .Lm1935_1
    movq $24, %rdi
    call alloc
    leaq __c_Cons_2(%rip), %rcx
    movq %rcx, (%rax)
    movq -16(%rbp), %rcx
    movq %rcx, 8(%rax)
    leaq __c_Nil_0(%rip), %rcx
    movq %rcx, 16(%rax)
    jmp .Lm1935_end
.Lm1935_1:
    movq -40(%rbp), %rax
    testb $7, %al
    jnz .Lm1935_2
    leaq __c_Cons_2(%rip), %rcx
    cmpq %rcx, (%rax)
    jne .Lm1935_2
    movq -40(%rbp), %rax
    movq 8(%rax), %rax
    movq %rax, -24(%rbp)
    movq -40(%rbp), %rax
    movq 16(%rax), %rax
    movq %rax, -32(%rbp)
    movq -32(%rbp), %rdi
    movq -16(%rbp), %rsi
    call __rsr_nda_app
    pushq %rax
    movq $24, %rdi
    call alloc
    leaq __c_Cons_2(%rip), %rcx
    movq %rcx, (%rax)
    popq %rcx
    movq %rcx, 16(%rax)
    movq -24(%rbp), %rcx
    movq %rcx, 8(%rax)
    jmp .Lm1935_end
.Lm1935_2:
    jmp __rt_no_match
.Lm1935_end:
    movq %rbp, %rsp
    popq %rbp
    ret
__rsr_tz_buildn:
    pushq %rbp
    movq %rsp, %rbp
    subq $64, %rsp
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
.Ltail___rsr_tz_buildn:
    movq -56(%rbp), %rdi
    movq -48(%rbp), %rsi
    call __tr_cmp
    testb $1, %al
    jz .Lb5831
    cmpq $1, %rax
    jmp .Lc5831
.Lb5831:
    movq %rax, %rdi
    movq $1, %rsi
    call cmpv
    cmpq $0, %rax
.Lc5831:
    jl .Le5830
    movq -64(%rbp), %rax
    jmp .Lx5830
.Le5830:
    movq -56(%rbp), %rdi
    movq $3, %rsi
    call __tr_add
    pushq %rax
    movq $24, %rdi
    call alloc
    leaq __c_Cons_2(%rip), %rcx
    movq %rcx, (%rax)
    movq -56(%rbp), %rcx
    movq %rcx, 8(%rax)
    movq -40(%rbp), %rcx
    movq %rcx, 16(%rax)
    movq %rax, %r8
    movq -8(%rbp), %rdi
    movq -16(%rbp), %rsi
    movq -24(%rbp), %rdx
    movq -32(%rbp), %rcx
    movq -64(%rbp), %r9
    call tz_build
    movq %rax, -64(%rbp)
    popq %rax
    movq %rax, -56(%rbp)
    jmp .Ltail___rsr_tz_buildn
.Lx5830:
    movq %rbp, %rsp
    popq %rbp
    ret
.Ls_13_801125911_585545273:
    .quad 3329
    .asciz "' of einsum '"
    .balign 8
.Ls_34_2004633922_128615699:
    .quad 8705
    .asciz "lume: tensor shape error [T0300]: "
    .balign 8
__cr_38_1252011879_626009732:
    .quad __r_28_204882192_1987356651
    .quad 41
    .quad 3
    .quad 1
    .balign 8
__r_28_204882192_1987356651:
    .quad __r_28_204882192_1987356651
    .quad 772
    .quad __k_coefficient
    .quad __k_scale
    .quad __k_precision
    .balign 8
__cr_38_791062644_2059980698:
    .quad __r_28_204882192_1987356651
    .quad 21
    .quad 3
    .quad 1
    .balign 8
__r_10_2144508661_855365775:
    .quad __r_10_2144508661_855365775
    .quad 1028
    .quad __k_sh
    .quad __k_ix
    .quad __k_n
    .quad __k_i
    .balign 8
__r_36_788546245_61827188:
    .quad __r_36_788546245_61827188
    .quad 1540
    .quad __k_dtype
    .quad __k_shape
    .quad __k_strides
    .quad __k_offset
    .quad __k_buf
    .quad __k_node
    .balign 8
