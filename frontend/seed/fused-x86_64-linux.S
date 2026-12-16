/* SPDX-License-Identifier: Apache-2.0 */
/* Experimental closed pure source -> compact ELF (x86-64 and AArch64 targets). No hosted runtime or dynamic storage. */
.intel_syntax noprefix
.text
image:
.byte 0x7f,0x45,0x4c,0x46,2,1,1,0
.zero 8
.short 2,62
.long 1
.quad 0x400000+entry-image,64,0
.long 0
.short 64,56,1,0,0,0
.long 1,5
.quad 0,0x400000,0x400000,end-image,end-image,4096
entry:
    cmp qword ptr [rsp],2
    jne invalid
    mov rax,[rsp+16]
    movzx r14d,byte ptr [rax]
    cmp r14d,'x'
    je setup
    cmp r14d,'a'
    jne invalid
setup:
    cmp byte ptr [rax+1],0
    jne invalid
    sub rsp,8192
    mov r15,rsp
    lea r12,[rsp+4097]
read_more:
    xor eax,eax
    xor edi,edi
    mov rsi,r15
    mov rdx,r12
    sub rdx,r15
    syscall
    cmp rax,-4
    je read_more
    test rax,rax
    js io_error
    jz parse
    add r15,rax
    cmp r15,r12
    je limit
    jmp read_more
parse:
    mov rsi,rsp
    lea rdi,[rip+t_flow]
    call expect_word
    lea rdi,[rip+t_main]
    call expect_word
    lea rdi,[rip+t_open]
    call match
    lea rdi,[rip+t_close]
    call match
    lea rdi,[rip+t_arrow]
    call match
    lea rdi,[rip+t_type]
    call expect_word
    lea rdi,[rip+t_pure]
    call expect_word
    lea rdi,[rip+t_brace]
    call match
    lea rdi,[rip+t_yield]
    call expect_word
    call decimal
    mov rbx,rax
expression:
    call skip
    cmp rsi,r15
    je invalid
    mov al,[rsi]
    inc rsi
    cmp al,';'
    je finish_expression
    mov r13b,2
    cmp al,'+'
    je operand
    inc r13b
    cmp al,'-'
    jne invalid
operand:
    call decimal
    cmp r13b,2
    je plus
    neg rax
plus:
    add rbx,rax
    jmp expression
finish_expression:
    lea rdi,[rip+t_end]
    call match
    call skip
    cmp rsi,r15
    jne invalid
    cmp r14b,'a'
    je arm_output
    lea rsi,[rip+output_image]
    mov rdi,r12
    mov ecx,output_end-output_image
    rep movsb
    mov [r12+output_value-output_image],rbx
    jmp output_ready
arm_output:
    lea rsi,[rip+arm_image]
    mov rdi,r12
    mov ecx,arm_end-arm_image
    rep movsb
    mov [r12+arm_value-arm_image],rbx
output_ready:
    mov rbx,rdi
    mov rsi,r12
write_more:
    mov rdx,rbx
    sub rdx,rsi
    jz ok
    mov eax,1
    mov edi,1
    syscall
    cmp rax,-4
    je write_more
    test rax,rax
    jle io_error
    add rsi,rax
    jmp write_more
# skip ASCII whitespace and // line comments; never read past r15
skip:
    cmp rsi,r15
    je skipped
    mov al,[rsi]
    cmp al,32
    je skip_one
    sub al,9
    cmp al,4
    jbe skip_one
    cmp byte ptr [rsi],'/'
    jne skipped
    lea rax,[rsi+1]
    cmp rax,r15
    jae skipped
    cmp byte ptr [rax],'/'
    jne skipped
    add rsi,2
comment:
    cmp rsi,r15
    je skipped
    cmp byte ptr [rsi],10
    je skip_one
    inc rsi
    jmp comment
skip_one:
    inc rsi
    jmp skip
skipped:
    ret
# match literal punctuation or keyword; exact EOF checked by caller
match:
    call skip
match_loop:
    mov al,[rdi]
    test al,al
    jz matched
    cmp rsi,r15
    je invalid
    cmp al,[rsi]
    jne invalid
    inc rsi
    inc rdi
    jmp match_loop
matched:
    ret
# Reject a keyword prefix followed by an identifier continuation.
expect_word:
    call match
    cmp rsi,r15
    je matched
    mov al,[rsi]
    cmp al,'_'
    je invalid
    sub al,'0'
    cmp al,9
    jbe invalid
    mov al,[rsi]
    or al,32
    sub al,'a'
    cmp al,25
    jbe invalid
    ret
decimal:
    call skip
    cmp rsi,r15
    je invalid
    movzx ecx,byte ptr [rsi]
    sub ecx,'0'
    cmp ecx,9
    ja invalid
    xor eax,eax
    mov r8d,10
digit_loop:
    mul r8
    test rdx,rdx
    jnz invalid
    add rax,rcx
    jc invalid
    inc rsi
    cmp rsi,r15
    je digit_done
    movzx ecx,byte ptr [rsi]
    sub ecx,'0'
    cmp ecx,9
    jbe digit_loop
digit_done:
    ret
ok:
    xor edi,edi
    jmp exit
io_error:
    mov edi,1
    jmp exit
invalid:
    mov edi,2
    jmp exit
limit:
    mov edi,3
exit:
    mov eax,60
    syscall
t_flow: .asciz "flow"
t_main: .asciz "main"
t_open: .asciz "("
t_close: .asciz ")"
t_arrow: .asciz "->"
t_type: .asciz "u64"
t_pure: .asciz "pure"
t_brace: .asciz "{"
t_yield: .asciz "yield"
t_end: .asciz "}"
output_image:
.byte 0x7f,0x45,0x4c,0x46,2,1,1,0
.zero 8
.short 2,62
.long 1
.quad 0x400000+output_entry-output_image,64,0
.long 0
.short 64,56,1,0,0,0
.long 1,5
.quad 0,0x400000,0x400000,output_end-output_image,output_end-output_image,4096
output_entry:
.byte 0x48,0xbf
output_value: .quad 0
mov eax,60
syscall
output_end:
arm_image:
.byte 0x7f,0x45,0x4c,0x46,2,1,1,0
.zero 8
.short 2,183
.long 1
.quad 0x400000+arm_entry-arm_image,64,0
.long 0
.short 64,56,1,0,0,0
.long 1,5
.quad 0,0x400000,0x400000,arm_end-arm_image,arm_end-arm_image,4096
arm_entry:
.long 0x58000080,0xd2800ba8,0xd4000001,0xd503201f
arm_value: .quad 0
arm_end:
end:
