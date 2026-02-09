; ==============================================================================
; IO MODULE (Input/Output & Shared Buffers)
; ==============================================================================
section .data
    global buffer, res_str, err_input, err_input_len, err_ovf, err_ovf_len, err_div, err_div_len, err_neg, err_neg_len
    global msg_num1, len_num1, msg_num2, len_num2
    global msg_dividend, len_dividend, msg_divisor, len_divisor
    global msg_base, len_base, msg_exp, len_exp
    global msg_single, len_single
    global msg_multiplicand, len_multiplicand, msg_multiplier, len_multiplier

    ; --- PROMPTS ---
    msg_num1     db 10, "Enter first number: "
    len_num1     equ $ - msg_num1
    msg_num2     db "Enter second number: "
    len_num2     equ $ - msg_num2
    msg_dividend db 10, "Enter dividend: "
    len_dividend equ $ - msg_dividend
    msg_divisor  db "Enter divisor: "
    len_divisor  equ $ - msg_divisor
    msg_base     db 10, "Enter base: "
    len_base     equ $ - msg_base
    msg_exp      db "Enter exponent: "
    len_exp      equ $ - msg_exp
    msg_single   db 10, "Enter number: "
    len_single   equ $ - msg_single
    msg_multiplicand db 10, "Enter multiplicand: "
    len_multiplicand equ $ - msg_multiplicand
    msg_multiplier   db "Enter multiplier: "
    len_multiplier   equ $ - msg_multiplier

    ; --- OUTPUTS ---
    res_msg     db "Result: "
    res_len     equ $ - res_msg
    dot         db "."
    newline     db 10
    minus       db "-"

    ; --- ERRORS ---
    err_div     db "Error: Division by zero!", 10
    err_div_len equ $ - err_div
    err_neg     db "Error: Negative input not allowed!", 10
    err_neg_len equ $ - err_neg
    err_ovf     db "Error: Overflow!", 10
    err_ovf_len equ $ - err_ovf
    err_input   db "Error: Invalid input! Try again.", 10
    err_input_len equ $ - err_input

section .bss
    buffer      resb 256
    res_str     resb 32

section .text
    global get_input
    global get_line
    global print_fraction
    global print_result_int
    global print_result_no_newline
    global print_result_header ; New export
    global print_newline
    global overflow_error
    global error_div_zero
    global error_neg

    extern menu_loop ; In main.asm

; ==============================================================================
; ROBUST INPUT SUBROUTINE
; ==============================================================================
get_input:
    push rsi
    push rdx
.retry_input:
    mov rax, 1
    mov rdi, 1
    mov rsi, [rsp+8]
    mov rdx, [rsp]
    syscall
    
    xor rbx, rbx ; Index for buffer
.read_char_loop:
    mov rax, 0
    mov rdi, 0
    lea rsi, [buffer + rbx]
    mov rdx, 1
    syscall
    
    cmp rax, 0 ; EOF
    je .read_done
    
    mov al, [buffer + rbx]
    cmp al, 10 ; Newline
    je .read_done
    
    inc rbx
    cmp rbx, 255
    jl .read_char_loop
.read_done:
    mov byte [buffer + rbx], 0
    
    lea rsi, [buffer]
    xor rax, rax
    xor r15, r15
    mov r8, 1
    
    cmp byte [rsi], '-'
    jne .parse_loop
    mov r8, -1
    inc rsi

.parse_loop:
    movzx rcx, byte [rsi]
    cmp rcx, 10
    je .parse_done
    cmp rcx, 13         ; Check for carriage return
    je .parse_done
    cmp rcx, 0
    je .parse_done
    
    cmp rcx, '0'
    jl .input_error
    cmp rcx, '9'
    jg .input_error
    
    sub rcx, '0'
    imul rax, 10
    jo .input_error
    add rax, rcx
    jo .input_error
    
    inc rsi
    jmp .parse_loop

.input_error:
    mov rax, 1
    mov rdi, 1
    mov rsi, err_input
    mov rdx, err_input_len ; Fixed: use equ constant
    syscall
    jmp .retry_input

.parse_done:
    imul rax, r8
    pop rdx
    pop rsi
    ret

; ==============================================================================
; RAW STRING INPUT SUBROUTINE (for Expressions)
; ==============================================================================
get_line:
    push rsi
    push rdx
    
    ; Print Prompt
    mov rax, 1
    mov rdi, 1
    ; RSI points to message, RDX has length (passed by caller)
    syscall
    
    ; Read Input into buffer
    mov rax, 0
    mov rdi, 0
    mov rsi, buffer
    mov rdx, 256
    syscall
    
    ; Null terminate (replace newline with 0)
    lea rsi, [buffer]
.find_nl:
    cmp byte [rsi], 10
    je .retry_nl
    cmp byte [rsi], 13  ; Check for Carriage Return
    je .retry_nl
    cmp byte [rsi], 0
    je .done_nl
    inc rsi
    jmp .find_nl
.retry_nl:
    mov byte [rsi], 0
    inc rsi             ; Move past the first terminator
    ; If we found \r, next might be \n, but we just 0-terminate at first.
    ; Ideally we shouldn't care about what follows as we process string up to 0.
    ; But if the buffer has \r\n, we replace \r with 0.
    ; Then string is valid.
    ; The \n remains in buffer but we don't read it?
    ; get_line reads 256 bytes.
    ; If we process "123\r\n", we get "123\0\n...".
    ; parse_loop stops at 0.
    ; Correct.
    jmp .done_nl
.done_nl:
    pop rdx
    pop rsi
    ret

; ==============================================================================
; OUTPUT HELPERS
; ==============================================================================
print_fraction:
    push rax
    mov rax, 1
    mov rdi, 1
    mov rsi, dot
    mov rdx, 1
    syscall
    pop rax
    cmp rax, 10
    jl .pad_two
    cmp rax, 100
    jl .pad_one
    jmp .print_f_val
.pad_two:
    push rax
    call print_zero
    call print_zero
    pop rax
    jmp .print_f_val
.pad_one:
    push rax
    call print_zero
    pop rax
.print_f_val:
    call print_number
    ret

print_zero:
    lea rsi, [buffer]
    mov byte [rsi], '0'
    mov rax, 1
    mov rdi, 1
    mov rdx, 1
    syscall
    ret

print_result_int:
    call print_result_no_newline
    call print_newline
    ret

print_result_no_newline:
    push rax
    mov rax, 1
    mov rdi, 1
    mov rsi, res_msg
    mov rdx, res_len ; Fixed usage
    syscall
    pop rax
    call print_number
    ret

print_result_header:
    mov rax, 1
    mov rdi, 1
    mov rsi, res_msg
    mov rdx, res_len
    syscall
    ret

print_number:
    test rax, rax
    jns .pn_pos
    push rax
    mov rax, 1
    mov rdi, 1
    mov rsi, minus
    mov rdx, 1
    syscall
    pop rax
    neg rax
.pn_pos:
    lea rdi, [res_str + 31]
    mov byte [rdi], 0
    mov rbx, 10
    cmp rax, 0
    jne .pn_loop
    dec rdi
    mov byte [rdi], '0'
    jmp .pn_write
.pn_loop:
    xor rdx, rdx
    div rbx
    add dl, '0'
    dec rdi
    mov [rdi], dl
    test rax, rax
    jnz .pn_loop
.pn_write:
    mov rsi, rdi
    lea rdx, [res_str + 31]
    sub rdx, rsi
    mov rax, 1
    mov rdi, 1
    syscall
    ret

print_newline:
    mov rax, 1
    mov rdi, 1
    mov rsi, newline
    mov rdx, 1
    syscall
    ret

overflow_error:
    mov rsi, err_ovf
    mov rdx, err_ovf_len
    jmp print_err
error_div_zero:
    mov rsi, err_div
    mov rdx, err_div_len
    jmp print_err
error_neg:
    mov rsi, err_neg
    mov rdx, err_neg_len
    jmp print_err

print_err:
    mov rax, 1
    mov rdi, 1
    syscall
    jmp menu_loop
