LBYARCH MP2 — DAXPY (C vs. x86-64 Scalar SIMD Assembly)

Submitted by:
Roca, Shaun Stephen (S30E)
Cameron, Mariazeta Kylie (S30E)

Demo Video (5–10 mins): [Insert Google Drive / YouTube Link Here]

======================================================================
1. PROJECT OVERVIEW
======================================================================

This project implements the DAXPY (Z[i] = A * X[i] + Y[i]) vector operation on double-precision floating-point arrays using two kernels called from a C driver program (main.c):

1. C Kernel (daxpy.c): Standard C loop implementation (Z[i] = A * X[i] + Y[i]).
2. x86-64 Assembly Kernel (daxpy.asm): Hand-written x86-64 assembly using functional scalar SIMD registers (xmm0, xmm1) and scalar SIMD floating-point instructions (movsd, mulsd, addsd) following the Windows x64 calling convention.

Vector Sizes Tested:
- n = 2^20 (1,048,576 elements — ~8 MB per vector)
- n = 2^24 (16,777,216 elements — ~128 MB per vector)
- n = 2^28 (268,435,456 elements — ~2 GB per vector)

Note on n = 2^30: Allocating four double-precision vectors (X, Y, Z_C, and Z_Asm) simultaneously at n = 2^30 requires 4 x 8 GB = 32 GB of contiguous memory, which exceeds our test machine's available physical RAM. Per the project guidelines, the maximum vector length was reduced to n = 2^28 (8 GB total across the four vectors), which ran reliably without disk paging.

======================================================================
2. PROJECT STRUCTURE
======================================================================

LBYARCH-MP2.slnx / LBYARCH-MP2.vcxproj : Visual Studio 64-bit (x64) solution and project files
main.c             : C driver program (sample sanity check, memory allocation, kernel timing over 30 runs, first-10 element display, and exact correctness verification)
daxpy.h            : Header file declaring daxpy_c and daxpy_asm
daxpy.c            : Plain C implementation of the DAXPY kernel
daxpy.asm          : NASM x86-64 scalar SIMD assembly implementation of the DAXPY kernel
Images/Debug.png   : Console output screenshot in Debug | x64 mode
Images/Release.png : Console output screenshot in Release | x64 mode

======================================================================
3. COMPARATIVE EXECUTION TIME & PERFORMANCE ANALYSIS
======================================================================

Each kernel was timed strictly around the function call (daxpy_c and daxpy_asm) using clock() across 30 runs per vector size in both Debug and Release (x64) configurations.

Table 1: Debug Mode Average Execution Time (30 Runs)
Vector Size (n)          C Kernel Avg (sec)   x86-64 Assembly Avg (sec)   Speedup (C / Asm)
2^20 (1,048,576)         0.002800             0.001267                    2.21x
2^24 (16,777,216)        0.033233             0.018667                    1.78x
2^28 (268,435,456)       0.573400             0.282800                    2.03x

Table 2: Release Mode Average Execution Time (30 Runs)
Vector Size (n)          C Kernel Avg (sec)   x86-64 Assembly Avg (sec)   Speedup (C / Asm)
2^20 (1,048,576)         0.002467             0.001733                    1.42x
2^24 (16,777,216)        0.019900             0.018600                    1.07x
2^28 (268,435,456)       0.279733             0.289233                    0.97x

Short Performance Analysis:

Debug Mode (Assembly ~2x Faster):
In Debug mode, compiler optimizations are turned off, so the C version constantly reads and writes temporary variables to memory on every loop iteration. Our x86-64 assembly kernel avoids this overhead by keeping values directly in CPU registers (XMM0, XMM1), making it roughly twice as fast across all vector sizes.

Release Mode (C Catches Up):
When switched to Release mode, the C compiler turns on optimizations that unroll loops and process multiple numbers at once, cutting C's runtime nearly in half. Meanwhile, our assembly kernel stays at roughly the same speed (~0.28s at 2^28) because its instructions are fixed and restricted by the specification to scalar SIMD (processing one number at a time).

Large Vector Sizes (Memory Limits):
At smaller sizes like 2^20, the data fits closer to the CPU cache, so instruction efficiency matters more. At 2^28 (268,435,456 elements), the arrays are too large for the cache and both versions spend most of their time waiting on RAM, which is why their speeds become nearly identical in Release mode (0.279733s vs. 0.289233s).

======================================================================
4. PROGRAM OUTPUT & CORRECTNESS VERIFICATION
======================================================================

Correctness was verified in two stages:
1. Specification Sanity Check: Using A = 2.0, X = {1.0, 2.0, 3.0}, and Y = {11.0, 12.0, 13.0}, confirming both kernels produce the expected output Z = {13.00, 16.00, 19.00}.
2. Full Vector Verification: After each 30-run benchmark, the first 10 elements of Z are displayed for both C and x86-64 Assembly, and all n elements of Z_C and Z_Asm are checked for exact floating-point equality (Z_C[i] == Z_Asm[i]). Both Debug and Release modes passed with CORRECT across all tested vector sizes.

Debug Mode Output Screenshot: 
<p align="center">
<img src="Images/Debug.png" alt="Debug.png" width="400"/>
</p>

Release Mode Output Screenshot: 
<p align="center">
<img src="Images/Release.png" alt="Release.png" width="400"/>
</p>


