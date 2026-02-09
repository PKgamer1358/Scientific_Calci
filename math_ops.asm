; ==============================================================================
; MATH OPS MODULE (Arithmetic, Scientific, Memory)
; ==============================================================================
section .data
    ; External IO Data
    extern msg_num1, len_num1, msg_num2, len_num2
    extern msg_dividend, len_dividend, msg_divisor, len_divisor
    extern msg_base, len_base, msg_exp, len_exp
    extern msg_single, len_single
    extern msg_multiplicand, len_multiplicand, msg_multiplier, len_multiplier
    extern buffer

    ; Data Local to Math Ops
    log_table   dq 0, 0, 301, 477, 602, 699, 778, 845, 903, 954
    

section .bss
    ; (No local BSS needed)

section .text
    ; External IO Functions
    extern get_input
    extern print_result_int
    extern print_result_no_newline
    extern print_fraction
    extern print_newline
    extern overflow_error
    extern error_div_zero
    extern error_neg
    extern menu_loop
    extern print_result_header ; New import

    ; Global Functions Exported
    global do_add, do_sub, do_mul, do_div, do_mod
    global do_pow, do_fact, do_sqrt, do_cbrt
    global do_log, do_ln, do_log2, do_exp
    global calc_log10_scaled 

; ==============================================================================
; ARITHMETIC OPERATIONS
; ==============================================================================
do_add:
    mov rsi, msg_num1
    mov rdx, len_num1
    call get_input
    push rax

    mov rsi, msg_num2
    mov rdx, len_num2
    call get_input
    mov rbx, rax
    pop rax
    add rax, rbx
    jo overflow_error
    call print_result_int
    jmp menu_loop

do_sub:
    mov rsi, msg_num1
    mov rdx, len_num1
    call get_input
    push rax

    mov rsi, msg_num2
    mov rdx, len_num2
    call get_input
    mov rbx, rax
    pop rax
    sub rax, rbx
    jo overflow_error
    call print_result_int
    jmp menu_loop

do_mul:
    mov rsi, msg_multiplicand
    mov rdx, len_multiplicand
    call get_input
    push rax

    mov rsi, msg_multiplier
    mov rdx, len_multiplier
    call get_input
    mov rbx, rax
    pop rax

    imul rax, rbx
    jo overflow_error
    call print_result_int
    jmp menu_loop

do_div:
    mov rsi, msg_dividend
    mov rdx, len_dividend
    call get_input
    push rax

    mov rsi, msg_divisor
    mov rdx, len_divisor
    call get_input
    mov rbx, rax
    pop rax

    cmp rbx, 0
    je error_div_zero
    
    mov r12, rbx
    cqo
    idiv rbx
    
    push rdx
    call print_result_no_newline
    pop rdx
    
    mov rax, rdx
    imul rax, 1000
    cqo
    idiv r12
    cmp rax, 0
    jge .div_print_frac
    neg rax
.div_print_frac:
    call print_fraction
    call print_newline
    jmp menu_loop

do_mod:
    mov rsi, msg_dividend
    mov rdx, len_dividend
    call get_input
    push rax

    mov rsi, msg_divisor
    mov rdx, len_divisor
    call get_input
    mov rbx, rax
    pop rax

    cmp rbx, 0
    je error_div_zero
    cqo
    idiv rbx
    mov rax, rdx
    call print_result_int
    jmp menu_loop

do_pow:
    mov rsi, msg_base
    mov rdx, len_base
    call get_input
    push rax

    mov rsi, msg_exp
    mov rdx, len_exp
    call get_input
    mov rcx, rax
    pop rbx
    
    mov rax, 1
    cmp rcx, 0
    jl error_neg
    je .pow_done
.pow_loop:
    imul rax, rbx
    jo overflow_error
    dec rcx
    jnz .pow_loop
.pow_done:
    call print_result_int
    jmp menu_loop

do_fact:
    mov rsi, msg_single
    mov rdx, len_single
    call get_input
    mov rcx, rax
    mov rax, 1
    cmp rcx, 0
    jl error_neg
    cmp rcx, 20
    jg overflow_error
    cmp rcx, 0
    je .fact_done
.fact_loop:
    imul rax, rcx
    dec rcx
    jnz .fact_loop
.fact_done:
    call print_result_int
    jmp menu_loop

do_sqrt:
    mov rsi, msg_single
    mov rdx, len_single
    call get_input
    cmp rax, 0
    jl error_neg
    
    mov rbx, 9000000000000
    cmp rax, rbx
    jg .sqrt_fallback

    imul rax, 1000000
    mov rbx, rax
    xor rcx, rcx
.sqrt_loop:
    mov rax, rcx
    imul rax, rcx
    cmp rax, rbx
    jg .sqrt_found
    inc rcx
    jmp .sqrt_loop
.sqrt_found:
    dec rcx
    mov rax, rcx
    xor rdx, rdx
    mov rbx, 1000
    div rbx
    push rdx
    call print_result_no_newline
    pop rax
    call print_fraction
    call print_newline
    jmp menu_loop
.sqrt_fallback:
    xor rcx, rcx
.sqrt_fb_loop:
    mov rax, rcx
    imul rax, rcx
    cmp rax, rbx
    jg .sqrt_fb_found
    inc rcx
    jmp .sqrt_fb_loop
.sqrt_fb_found:
    dec rcx
    mov rax, rcx
    call print_result_int
    jmp menu_loop

do_cbrt:
    mov rsi, msg_single
    mov rdx, len_single
    call get_input
    
    xor r12, r12
    cmp rax, 0
    jge .cbrt_check_limit
    neg rax
    mov r12, 1

.cbrt_check_limit:
    mov rbx, 9000000000
    cmp rax, rbx
    jg .cbrt_fallback

    mov rbx, 1000000000
    imul rax, rbx
    mov rbx, rax
    xor rcx, rcx

.cbrt_scaled_loop:
    mov rax, rcx
    imul rax, rcx
    imul rax, rcx
    cmp rax, rbx
    jg .cbrt_scaled_found
    inc rcx
    jmp .cbrt_scaled_loop

.cbrt_scaled_found:
    dec rcx
    
    cmp r12, 1
    jne .cbrt_print
    neg rcx

.cbrt_print:
    mov rax, rcx
    xor rdx, rdx
    mov rbx, 1000
    cqo
    idiv rbx
    
    push rdx
    call print_result_no_newline
    pop rdx
    
    mov rax, rdx
    cmp rax, 0
    jge .cbrt_print_frac
    neg rax

.cbrt_print_frac:
    call print_fraction
    call print_newline
    jmp menu_loop

.cbrt_fallback:
    mov rax, rbx
    cmp r12, 1
    jne .cbrt_fb_pos
    neg rax
.cbrt_fb_pos:
    mov rbx, rax
    xor rcx, rcx
    jmp menu_loop

; ==============================================================================
; LOGARITHMIC OPERATIONS
; ==============================================================================
do_log:
    mov rsi, msg_single
    mov rdx, len_single
    call get_input
    cmp rax, 0
    jle error_neg
    
    call calc_log10_scaled
    
    mov rbx, 1000
    xor rdx, rdx
    cqo
    idiv rbx
    push rdx
    call print_result_no_newline
    pop rax
    call print_fraction
    call print_newline
    jmp menu_loop

do_ln:
    mov rsi, msg_single
    mov rdx, len_single
    call get_input
    cmp rax, 0
    jle error_neg

    call calc_log10_scaled
    
    mov rbx, 2303
    imul rax, rbx
    mov rbx, 1000
    cqo
    idiv rbx
    
    mov rbx, 1000
    xor rdx, rdx
    cqo
    idiv rbx
    push rdx
    call print_result_no_newline
    pop rax
    call print_fraction
    call print_newline
    jmp menu_loop

do_log2:
    mov rsi, msg_single
    mov rdx, len_single
    call get_input
    cmp rax, 0
    jle error_neg

    call calc_log10_scaled
    
    mov rbx, 3322
    imul rax, rbx
    mov rbx, 1000
    cqo
    idiv rbx
    
    mov rbx, 1000
    xor rdx, rdx
    cqo
    idiv rbx
    push rdx
    call print_result_no_newline
    pop rax
    call print_fraction
    call print_newline
    jmp menu_loop

calc_log10_scaled:
    mov rbx, 10
    xor rcx, rcx
    mov r8, rax
    mov r9, 0
.reduce_loop:
    cmp r8, 10
    jl .reduce_done
    xor rdx, rdx
    mov rax, r8
    div rbx
    mov r9, rdx
    mov r8, rax
    inc rcx
    jmp .reduce_loop
.reduce_done:
    lea rsi, [log_table]
    mov r10, [rsi + r8*8]
    cmp r8, 9
    je .calc_log_9
    mov r11, [rsi + r8*8 + 8]
    sub r11, r10
    mov rax, r11
    imul rax, r9
    xor rdx, rdx
    mov rbx, 10
    div rbx
    add r10, rax
    jmp .combine_res
.calc_log_9:
    mov rax, 46
    imul rax, r9
    xor rdx, rdx
    mov rbx, 10
    div rbx
    add r10, rax
.combine_res:
    mov rax, rcx
    imul rax, 1000
    add rax, r10
    ret

do_exp:
    mov rsi, msg_single
    mov rdx, len_single
    call get_input
    cmp rax, 13
    jg overflow_error
    mov rcx, rax
    mov rbx, 1000
    mov rsi, 1000
    mov r8, 1
.exp_loop_series:
    mov rax, rbx
    imul rax, rcx
    xor rdx, rdx
    div r8
    mov rbx, rax
    add rsi, rbx
    inc r8
    cmp r8, 15
    jl .exp_loop_series
    mov rax, rsi
    xor rdx, rdx
    mov rbx, 1000
    div rbx
    push rdx
    call print_result_no_newline
    pop rax
    call print_fraction
    call print_newline
    jmp menu_loop

