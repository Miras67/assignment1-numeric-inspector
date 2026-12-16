section .data
    ; Part A: Data declarations
    byte_value      db 0x2A                 ; 1 byte (42 in decimal)
    word_value      dw 0x1234               ; 2 bytes
    dword_value     dd 0x12345678           ; 4 bytes
    qword_value     dq 0x1122334455667788   ; 8 bytes
    first_number    dq 125                  ; 8 bytes
    second_number   dq 8                    ; 8 bytes
    signed_number   dq -37                  ; 8 bytes (signed negative integer)

    ; Constant declaration
    MULTIPLIER      equ 3

section .bss
    ; Part B (Task 2): Reserved memory for stored register values
    saved_byte      resq 1
    saved_word      resq 1
    saved_dword     resq 1
    saved_qword     resq 1
    saved_first     resq 1
    saved_second    resq 1

    ; Part C: Reserved memory for arithmetic results
    add_result      resq 1                  ; 125 + 8 = 133
    sub_result      resq 1                  ; 125 - 8 = 117
    mul_result      resq 1                  ; 125 * 8 = 1000
    div_quotient    resq 1                  ; 125 / 8 -> quotient 15
    div_remainder   resq 1                  ; 125 / 8 -> remainder 5
    signed_result   resq 1                  ; -37 + 8 = -29

section .text
    global main

main:
    mov rbp, rsp; for correct debugging
    ; --- PART B, TASK 1: Load values from memory into 64-bit registers ---
    movzx rax, byte [byte_value]            ; load 1-byte value with zero extension
    movzx rbx, word [word_value]            ; load 2-byte value with zero extension
    mov   ecx, [dword_value]                ; load 4-byte value (zero-extends upper 32 bits of RCX)
    mov   rdx, [qword_value]                ; load 8-byte value into RDX
    mov   rsi, [first_number]               ; load 125 into RSI
    mov   rdi, [second_number]              ; load 8 into RDI

    ; --- PART B, TASK 2: Store register values back into .bss memory ---
    mov [saved_byte], rax
    mov [saved_word], rbx
    mov [saved_dword], rcx
    mov [saved_qword], rdx
    mov [saved_first], rsi
    mov [saved_second], rdi

    ; --- PART C: Arithmetic operations ---
    ; 1. Addition (125 + 8 = 133)
    mov rax, [first_number]
    add rax, [second_number]
    mov [add_result], rax

    ; 2. Subtraction (125 - 8 = 117)
    mov rax, [first_number]
    sub rax, [second_number]
    mov [sub_result], rax

    ; 3. Multiplication (125 * 8 = 1000)
    mov rax, [first_number]
    imul rax, [second_number]
    mov [mul_result], rax

    ; 4. Unsigned division (125 / 8 -> quotient 15, remainder 5)
    mov rax, [first_number]                 ; dividend in RAX
    xor rdx, rdx                            ; clear RDX before division
    mov rbx, [second_number]                ; divisor in RBX
    div rbx                                 ; RAX = quotient, RDX = remainder
    mov [div_quotient], rax
    mov [div_remainder], rdx

    ; 5. Signed addition (-37 + 8 = -29)
    mov rax, [signed_number]
    add rax, [second_number]
    mov [signed_result], rax

        ret                                     ; exit program          
