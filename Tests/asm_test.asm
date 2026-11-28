
bits 64
default rel

global main
extern daxpy_asm

; ============================================================
; Program: main
; Description:
;     Tests the DAXPY assembly implementation by calling
;     daxpy_asm() with predefined input arrays and comparing
;     the computed results against expected values.
;
;     Formula:
;         Z[i] = A * X[i] + Y[i]
;
;     Test Inputs:
;         n = 3
;         A = 2.0
;         X = {1.0, 2.0, 3.0}
;         Y = {11.0, 12.0, 13.0}
;
;     Expected Output:
;         Z = {13.0, 16.0, 19.0}
;
; Return Values:
;     EAX = 0  -> All test cases passed.
;     EAX = 1  -> At least one test case failed.
;
; ============================================================

section .data

    ; Scalar multiplier used in the DAXPY calculation.
    A       dq 2.0

    ; Input array X.
    X       dq 1.0, 2.0, 3.0

    ; Input array Y.
    Y       dq 11.0, 12.0, 13.0

    ; Output array Z.
    ; Initially contains three zero-valued elements.
    Z       times 3 dq 0.0

    ; Expected results after performing DAXPY.
    EXPECTED dq 13.0, 16.0, 19.0


section .text

main:

    ; --------------------------------------------------------
    ; Function Prologue
    ; --------------------------------------------------------

    ; Save the previous base pointer.
    push rbp

    ; Establish the current stack frame.
    mov rbp, rsp

    ; Reserve 48 bytes of stack space.
    ; This provides the required Windows x64 shadow space,
    ; space for the fifth argument, and stack alignment.
    sub rsp, 48


    ; --------------------------------------------------------
    ; Call daxpy_asm(3, 2.0, X, Y, Z)
    ; --------------------------------------------------------

    ; Pass the number of elements (n = 3).
    mov ecx, 3

    ; Pass the scalar multiplier A = 2.0 through XMM1.
    movsd xmm1, [A]

    ; Pass the address of input array X through R8.
    lea r8, [X]

    ; Pass the address of input array Y through R9.
    lea r9, [Y]

    ; Load the address of output array Z.
    lea rax, [Z]

    ; Place the fifth argument (Z) in the stack argument area.
    mov [rsp + 32], rax

    ; Execute the DAXPY assembly function.
    call daxpy_asm


    ; --------------------------------------------------------
    ; Verify Computed Results
    ; --------------------------------------------------------

    ; Check Z[0] against EXPECTED[0].
    movsd xmm0, [Z]
    ucomisd xmm0, [EXPECTED]

    ; Jump to failure if the comparison is unordered (NaN).
    jp .fail

    ; Jump to failure if the values are not equal.
    jne .fail


    ; Check Z[1] against EXPECTED[1].
    movsd xmm0, [Z + 8]
    ucomisd xmm0, [EXPECTED + 8]
    jp .fail
    jne .fail


    ; Check Z[2] against EXPECTED[2].
    movsd xmm0, [Z + 16]
    ucomisd xmm0, [EXPECTED + 16]
    jp .fail
    jne .fail


    ; --------------------------------------------------------
    ; Test Result: Success
    ; --------------------------------------------------------

    ; Set the return value to 0 to indicate success.
    xor eax, eax

    ; Skip the failure handler.
    jmp .done


.fail:

    ; --------------------------------------------------------
    ; Test Result: Failure
    ; --------------------------------------------------------

    ; Set the return value to 1 to indicate a failed test.
    mov eax, 1


.done:

    ; --------------------------------------------------------
    ; Function Epilogue
    ; --------------------------------------------------------

    ; Release the previously allocated stack space.
    add rsp, 48

    ; Restore the previous base pointer.
    pop rbp

    ; Return to the operating system.
    ret
