
bits 64
default rel

section .text

global daxpy_asm

; ============================================================
; Function: daxpy_asm
; Description:
;     Performs the DAXPY operation using scalar SIMD
;     floating-point instructions.
;
;     Formula:
;         Z[i] = A * X[i] + Y[i]
;
;     Each element is processed individually using
;     64-bit double-precision floating-point operations.
;
; Parameters (Windows x64 Calling Convention):
;     ECX       = n     (number of elements)
;     XMM1      = A     (scalar double-precision value)
;     R8        = X     (pointer to input array X)
;     R9        = Y     (pointer to input array Y)
;     [RSP+40]  = Z     (pointer to output array Z)
;
; Register Usage:
;     R10  = Pointer to output array Z
;     EAX  = Number of elements n
;     R11D = Loop counter / array index
;     XMM0 = Temporary floating-point register
;     XMM1 = Scalar value A
;
; Return:
;     No return value. Results are stored in array Z.
; ============================================================

daxpy_asm:

    ; Retrieve the fifth argument (pointer to Z).
    ; [RSP+40] accounts for the return address and
    ; the 32-byte shadow space required by Windows x64.
    mov r10, [rsp + 40]

    ; Copy the number of elements into EAX.
    mov eax, ecx

    ; Initialize the loop counter to zero.
    xor r11d, r11d

.loop:

    ; Check whether all n elements have been processed.
    ; Exit the loop when the current index >= n.
    cmp r11d, eax
    jge .done

    ; Load X[i] into XMM0.
    ; Each double-precision element occupies 8 bytes.
    movsd xmm0, [r8 + r11*8]

    ; Multiply X[i] by scalar A.
    ; XMM0 = A * X[i]
    mulsd xmm0, xmm1

    ; Add Y[i] to the multiplication result.
    ; XMM0 = A * X[i] + Y[i]
    addsd xmm0, [r9 + r11*8]

    ; Store the computed result into Z[i].
    movsd [r10 + r11*8], xmm0

    ; Increment the array index.
    inc r11d

    ; Repeat the loop for the next element.
    jmp .loop

.done:

    ; Return to the calling function.
    ret
