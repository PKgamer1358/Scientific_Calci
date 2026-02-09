; ==============================================================================
; EXPRESSION EVALUATOR MODULE (Enhanced)
; Supports: +, -, *, /, % (Mod), ^ (Pow), Unary Minus
; ==============================================================================
section .data
    extern buffer

    msg_expr_p      db 10, "Enter Expression (e.g. 2+3*4): "
    len_expr_p      equ $ - msg_expr_p

    err_stack_uf    db "Error: Expression Invalid (Stack Underflow)", 10
    len_stack_uf    equ $ - err_stack_uf

section .bss
    ; Expression Evaluator Stacks
    val_stack   resq 64         ; Stack for values
    op_stack    resb 64         ; Stack for operators
    val_top     resq 1          ; Current index
    op_top      resq 1          ; Current index
    last_was_op resb 1          ; Flag: 1 if last token was operator or start

section .text
    extern get_line
    extern print_result_int
    extern error_div_zero
    extern menu_loop
    extern print_err
    extern overflow_error
    extern err_input, err_input_len

    global do_expression

do_expression:
    mov rsi, msg_expr_p
    mov rdx, len_expr_p
    call get_line       ; Read raw string
    
    ; Initialize Stacks and Flag
    mov qword [val_top], 0
    mov qword [op_top], 0
    mov byte [last_was_op], 1   ; Expect start with number or unary
    
    lea rsi, [buffer]
    
.parse_loop:
    movzx rax, byte [rsi]
    cmp rax, 10
    je .finalize
    cmp rax, 0
    je .finalize
    
    ; Skip Spaces
    cmp rax, ' '
    je .next_char_skip
    
    ; Check for Digit
    cmp rax, '0'
    jae .check_digit_upper
    jmp .check_ops
.check_digit_upper:
    cmp rax, '9'
    jbe .is_digit

.check_ops:
    ; It's an operator or unary minus
    mov rbx, rax    ; Op in RBX
    
    ; Check Unary Minus: If char is '-' AND last_was_op is 1
    cmp rbx, '-'
    jne .is_binary_op
    cmp byte [last_was_op], 1
    jne .is_binary_op
    
    ; It is UNARY MINUS
    mov rbx, 'u'    ; Use 'u' as internal opcode
    jmp .push_u_stack

.is_binary_op:
    ; Normal Binary Operator logic ...
    
.op_check_loop:
    cmp qword [op_top], 0
    je .push_op                 ; Stack empty? Push.
    
    ; Peek Top Op
    mov rcx, [op_top]
    dec rcx
    lea rdi, [op_stack]
    movzx rdx, byte [rdi + rcx] ; RDX = Top Op
    
    ; Compare Precedence (RBX vs RDX)
    push rbx
    push rdx
    
    mov rax, rbx
    call get_precedence
    mov r8, rax     ; Current Prec
    
    pop rdx ; Restore Top Op
    mov rax, rdx
    call get_precedence
    mov r9, rax     ; Top Prec
    
    pop rbx ; Restore Current Op
    
    ; If Top < Curr, Push.
    cmp r9, r8
    jl .push_op
    
    ; If Top == Curr:
    ; For Left Associative (+, -, *, /, %), Pop.
    ; For Right Associative    ; If Top == Curr
    cmp r9, r8
    jne .do_pop     ; If Top > Curr, Pop.
    
    ; Top == Curr
    cmp r8, 4       ; Is Current Op '^'? (Prec 4)
    je .push_op     ; Right Assoc -> Push
    
    ; Else Left Assoc (Prec 1, 2) -> Pop
    
.do_pop:
    push rbx        ; Save Curr Op
    call apply_top_op
    pop rbx         ; Restore Curr Op
    jmp .op_check_loop

.push_op:
    ; Stack Overflow Check
    mov rcx, [op_top]
    cmp rcx, 64
    jge stack_overflow_err

    lea rdi, [op_stack]
    mov [rdi + rcx], bl
    inc qword [op_top]
    
    mov byte [last_was_op], 1
    jmp .next_char

.push_u_stack:
    ; Specialized push for unary to set flag correctly? 
    ; It's same as op push, sets last_was_op = 1 (expecting operand next).
    jmp .push_op

.is_digit:
    ; Parse Number
    call parse_number_expr
    
    ; Stack Overflow Check
    mov rcx, [val_top]
    cmp rcx, 64
    jge stack_overflow_err

    ; Push to Val Stack
    lea rdi, [val_stack]
    mov [rdi + rcx*8], rax
    inc qword [val_top]
    
    mov byte [last_was_op], 0
    
    ; RSI moved by parse_number, loop back
    jmp .parse_loop

.next_char:
    inc rsi
    jmp .parse_loop

.next_char_skip:
    inc rsi
    jmp .parse_loop

.finalize:
    ; Pop remaining ops
    cmp qword [op_top], 0
    je .print_final
    call apply_top_op
    jmp .finalize

.print_final:
    mov rax, [val_stack]
    call print_result_int
    jmp menu_loop

; --- Helper: Get Precedence ---
; ^: 4 (Highest)
; u: 3
; *, /, %: 2
; +, -: 1
get_precedence:
    cmp rax, '^'
    je .prec_4
    cmp rax, 'u'
    je .prec_3
    cmp rax, '*'
    je .prec_2
    cmp rax, '/'
    je .prec_2
    cmp rax, '%'
    je .prec_2
    cmp rax, '+'
    je .prec_1
    cmp rax, '-'
    je .prec_1
    mov rax, 0
    ret
.prec_4:
    mov rax, 4
    ret
.prec_3:
    mov rax, 3
    ret
.prec_2:
    mov rax, 2
    ret
.prec_1:
    mov rax, 1
    ret

; --- Helper: Apply Top Op ---
apply_top_op:
    ; Peek Op for Check
    mov rcx, [op_top]
    cmp rcx, 0
    je .ret_err ; Should not happen if logic is correct
    dec rcx
    lea rdi, [op_stack]
    movzx r10, byte [rdi + rcx] ; R10 = Op
    
    ; Stack Checks
    cmp r10, 'u'
    je .check_unary
    ; Binary: Need 2 operands
    cmp qword [val_top], 2
    jl stack_underflow_err
    jmp .do_pop_act
.check_unary:
    cmp qword [val_top], 1
    jl stack_underflow_err

.do_pop_act:
    ; Pop Op
    mov rcx, [op_top]
    dec rcx
    mov [op_top], rcx
    ; r10 is already loaded

    ; POP VAL 1 (Right operand)
    mov rcx, [val_top]
    dec rcx
    mov [val_top], rcx
    lea rdi, [val_stack]
    mov rbx, [rdi + rcx*8]      ; RBX = Right Val
    
    ; Check Unary
    cmp r10, 'u'
    je .do_neg
    
    ; POP VAL 2 (Left operand)
    mov rcx, [val_top]
    dec rcx
    mov [val_top], rcx
    lea rdi, [val_stack]
    mov rax, [rdi + rcx*8]      ; RAX = Left Val

    ; Binary Ops
    cmp r10, '+'
    je .do_add
    cmp r10, '-'
    je .do_sub
    cmp r10, '*'
    je .do_mul
    cmp r10, '/'
    je .do_div
    cmp r10, '%'
    je .do_mod
    cmp r10, '^'
    je .do_pow
.ret_err:
    ret

.do_neg:
    neg rbx
    mov rax, rbx    ; Result becomes new top
    jmp .push_res_unary_done

.do_add:
    add rax, rbx
    jo overflow_error
    jmp .push_res
.do_sub:
    sub rax, rbx
    jo overflow_error
    jmp .push_res
.do_mul:
    imul rax, rbx
    jo overflow_error
    jmp .push_res
.do_div:
    cmp rbx, 0
    je error_div_zero
    cqo
    idiv rbx
    jmp .push_res
.do_mod:
    cmp rbx, 0
    je error_div_zero
    cqo
    idiv rbx
    mov rax, rdx    ; Remainder
    jmp .push_res
.do_pow:
    ; RAX ^ RBX
    mov rcx, rbx
    cmp rcx, 0
    jl .pow_zero    ; Negative exp -> 0 for int
    je .pow_one
    mov rbx, rax
    mov rax, 1
.pow_loop:
    imul rax, rbx
    jo overflow_error
    dec rcx
    jnz .pow_loop
    jmp .push_res
.pow_one:
    mov rax, 1
    jmp .push_res
.pow_zero:
    mov rax, 0
    jmp .push_res

.push_res:
    mov rcx, [val_top]
    cmp rcx, 64
    jge stack_overflow_err
    lea rdi, [val_stack]
    mov [rdi + rcx*8], rax
    inc qword [val_top]
    ret

.push_res_unary_done:
    ; Same as push_res, but separate label if needed
    mov rcx, [val_top]
    cmp rcx, 64
    jge stack_overflow_err
    lea rdi, [val_stack]
    mov [rdi + rcx*8], rax
    inc qword [val_top]
    ret

; --- Helper: Parse Number ---
parse_number_expr:
    xor rax, rax
.pne_loop:
    movzx rcx, byte [rsi]
    cmp rcx, '0'
    jl .pne_done
    cmp rcx, '9'
    jg .pne_done
    
    sub rcx, '0'
    imul rax, 10
    jo overflow_error
    add rax, rcx
    jo overflow_error
    
    inc rsi
    jmp .pne_loop
.pne_done:
    ret

stack_overflow_err:
    jmp overflow_error

stack_underflow_err:
    mov rax, 1
    mov rdi, 1
    mov rsi, err_stack_uf
    mov rdx, len_stack_uf
    syscall
    jmp menu_loop
