; ==============================================================================
; 64-bit x86 NASM Scientific Calculator (Modular Refactored)
; ==============================================================================

section .data
    menu db 10, "===== SCIENTIFIC CALCULATOR (ROBUST) =====", 10
         db "1. Addition", 10
         db "2. Subtraction", 10
         db "3. Multiplication", 10
         db "4. Division", 10
         db "5. Modulo", 10
         db "6. Power (x^y)", 10
         db "7. Factorial", 10
         db "8. Square Root", 10
         db "9. Log10", 10
         db "10. Exp (e^x)", 10
         db "11. Cube Root", 10
         db "12. Ln (Natural Log)", 10
         db "13. Log2", 10
         db "14. Expression Mode", 10
         db "0. Exit", 10
         db "Enter your choice: "
    menu_len equ $ - menu
    
    extern err_input, err_input_len

section .bss
    choice      resb 8

section .text
    global _start
    global menu_loop

    ; Externs from IO Module
    extern get_input
    
    ; Externs from Math Ops Module
    extern do_add, do_sub, do_mul, do_div, do_mod
    extern do_pow, do_fact, do_sqrt, do_cbrt
    extern do_log, do_ln, do_log2, do_exp
    ; Memory externs removed
    
    ; Externs from Expression Module
    extern do_expression

_start:
menu_loop:
    mov rax, 1
    mov rdi, 1
    mov rsi, menu
    mov rdx, menu_len
    syscall

    mov rax, 0
    mov rdi, 0
    mov rsi, choice
    mov rdx, 8
    syscall

    ; --- MENU PARSER (Scalable atoi) ---
    lea rsi, [choice]
    xor rax, rax        ; RAX = Result
    xor rcx, rcx        ; RCX = Digit
    
.parse_menu_loop:
    movzx rcx, byte [rsi]
    cmp rcx, 10         ; Newline?
    je process_choice
    cmp rcx, 13         ; CR?
    je process_choice
    cmp rcx, 0          ; Null?
    je process_choice
    cmp rcx, '0'
    jl invalid_choice   ; < '0' -> Error
    cmp rcx, '9'
    jg invalid_choice   ; > '9' -> Error
    
    sub rcx, '0'
    imul rax, 10
    add rax, rcx
    
    inc rsi
    jmp .parse_menu_loop

process_choice:
    cmp rax, 0
    je exit_prog
    cmp rax, 1
    je do_add
    cmp rax, 2
    je do_sub
    cmp rax, 3
    je do_mul
    cmp rax, 4
    je do_div
    cmp rax, 5
    je do_mod
    cmp rax, 6
    je do_pow
    cmp rax, 7
    je do_fact
    cmp rax, 8
    je do_sqrt
    cmp rax, 9
    je do_log
    cmp rax, 10
    je do_exp
    cmp rax, 11
    je do_cbrt
    cmp rax, 12
    je do_ln
    cmp rax, 13
    je do_log2
    cmp rax, 14
    je do_expression
    jmp invalid_choice

invalid_choice:
    mov rax, 1
    mov rdi, 1
    mov rsi, err_input
    mov rdx, err_input_len ; Fixed usage
    syscall
    jmp menu_loop

exit_prog:
    mov rax, 60
    xor rdi, rdi
    syscall
