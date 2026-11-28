# DAXPY: C vs. x86-64 Assembly

## 1. Project Overview

This project implements the DAXPY (Double-precision A·X Plus Y) operation using C and x86-64 Assembly.

The operation is defined as:

[
Z[i] = A \times X[i] + Y[i]
]

Where:
- `n` is the number of elements.
- `A` is a scalar double-precision floating-point value.
- `X` and `Y` are input arrays.
- `Z` is the output array.

The project compares the correctness and execution performance of the C and Assembly implementations.

## 2. Development Environment

| Component | Configuration |

| Operating System | Windows 64-bit |
| Architecture | x86-64 |
| Assembler | NASM |
| C Compiler | GCC 16.2.0 (MSYS2 UCRT64) |
| Assembly Object Format | Win64 COFF |
| Benchmark Timer | Windows QueryPerformanceCounter |
| Assembly Instructions | Scalar SSE2 floating-point instructions |

### Installed tools

- MSYS2 UCRT64 GCC
- NASM bundled with SASM

## 4. Function Interface

Both implementations use the same function interface, declared in `daxpy.h`:

```c
void daxpy_c(int n, double A, double *X, double *Y, double *Z);

void daxpy_asm(int n, double A, double *X, double *Y, double *Z);
```

### C Implementation

Located in `C/daxpy.c`.

```c
void daxpy_c(int n, double A, double *X, double *Y, double *Z)
{
    for (int i = 0; i < n; i++)
    {
        Z[i] = A * X[i] + Y[i];
    }
}
```

### Assembly Implementation

Located in `Assembly/daxpy.asm`.

The Assembly implementation uses scalar SSE2 instructions:

| Instruction | Purpose |

| `movsd` | Moves a scalar double-precision value |
| `mulsd` | Multiplies scalar double-precision values |
| `addsd` | Adds scalar double-precision values |

The implementation follows the Windows x64 calling convention:
- `ECX`: `n`
- `XMM1`: `A`
- `R8`: pointer to `X`
- `R9`: pointer to `Y`
- `[RSP+40]`: pointer to `Z`

The Assembly function processes one array element per iteration.

## 5. Compilation Instructions

Open the **MSYS2 UCRT64 terminal** and navigate to the project directory:

```bash
cd /d/Users/PC/Documents/School/programming/Assembly/DAXPY-C-vs-x86-64-Assembly
```

### Step 1: Assemble the Assembly implementation

Run this command in PowerShell from the project root:

```powershell
& "C:\Program Files (x86)\SASM\NASM\nasm.exe" -f win64 Assembly\daxpy.asm -o daxpy.obj
```

This generates `daxpy.obj`.

### Step 2: Compile the C implementation

In MSYS2 UCRT64:

```bash
gcc -Wall -Wextra -c C/daxpy.c -o daxpy_c.obj
```

### Step 3: Build the correctness test

Compile the test program:

```bash
gcc -Wall -Wextra -c main.c -o main.obj
```

Link the object files:

```bash
gcc main.obj daxpy_c.obj daxpy.obj -o daxpy_compare.exe -lm
```

Run:

```bash
./daxpy_compare.exe
```

Expected output:

```text
DAXPY C vs Assembly Test
------------------------
Index 0 | C: 13.00 | Assembly: 13.00
Index 1 | C: 16.00 | Assembly: 16.00
Index 2 | C: 19.00 | Assembly: 19.00

TEST PASSED
```

## 6. Benchmark Compilation

The benchmark program is located in `benchmark.c`.

It measures the execution time of both implementations using Windows' high-resolution performance counter.

The benchmark tests these vector sizes:

| Vector size | Number of elements |
|---|---:|
| \(2^{20}\) | 1,048,576 |
| \(2^{24}\) | 16,777,216 |
| \(2^{26}\) | 67,108,864 |

Each implementation is verified by comparing its output against the other implementation.

### Debug Build

Compiler optimization is disabled using `-O0`, and debugging information is included using `-g`.

```bash
gcc -O0 -g -Wall -Wextra -c C/daxpy.c -o daxpy_c_debug.obj
gcc -O0 -g -Wall -Wextra -c benchmark.c -o benchmark_debug.obj
gcc benchmark_debug.obj daxpy_c_debug.obj daxpy.obj -o daxpy_debug.exe -lm
```

Run:

```bash
./daxpy_debug.exe
```

### Release Build

Compiler optimization is enabled using `-O2`.

```bash
gcc -O2 -Wall -Wextra -c C/daxpy.c -o daxpy_c_release.obj
gcc -O2 -Wall -Wextra -c benchmark.c -o benchmark_release.obj
gcc benchmark_release.obj daxpy_c_release.obj daxpy.obj -o daxpy_release.exe -lm
```

Run:

```bash
./daxpy_release.exe
```

## 7. Benchmark Results

All execution times are expressed in seconds.

### Debug Results

| Vector Size | C Execution Time | Assembly Execution Time |
|---|---:|---:|
| \(2^{20}\) | 0.003811 | 0.002419 |
| \(2^{24}\) | 0.063233 | 0.036215 |
| \(2^{26}\) | 0.304815 | 0.229045 |

### Release Results

| Vector Size | C Execution Time | Assembly Execution Time |
|---|---:|---:|
| \(2^{20}\) | 0.002581 | 0.002212 |
| \(2^{24}\) | 0.063219 | 0.068191 |
| \(2^{26}\) | 0.244386 | 0.252800 |

### Verification Results

All six benchmark configurations passed output verification.

| Configuration | Vector Size | Verification |
|---|---:|---|
| Debug | \(2^{20}\) | PASSED |
| Debug | \(2^{24}\) | PASSED |
| Debug | \(2^{26}\) | PASSED |
| Release | \(2^{20}\) | PASSED |
| Release | \(2^{24}\) | PASSED |
| Release | \(2^{26}\) | PASSED |

## 8. Performance Analysis

The Debug results show that the handwritten Assembly implementation performed faster than the unoptimized C implementation for all three vector sizes.

In the Release configuration, the optimized C implementation performed competitively:
- Assembly was faster at \(2^{20}\).
- C was faster at \(2^{24}\).
- C was also faster at \(2^{26}\).

This demonstrates that compiler optimization can significantly improve the performance of C code. Handwritten Assembly does not necessarily outperform optimized high-level code.

The benchmark timings are preliminary single-run measurements. Repeated trials and median execution times would provide more reliable performance comparisons.

## 9. Conclusion

The project successfully implemented the DAXPY operation in both C and x86-64 Assembly using scalar double-precision floating-point instructions.

Both implementations produced matching results across all tested vector sizes and build configurations.

The performance comparison demonstrated the impact of compiler optimization on execution time and showed that handwritten Assembly is not automatically faster than optimized C.

The project also provided practical experience with the Windows x64 calling convention, NASM assembly, GCC compilation, linking, correctness testing, and performance benchmarking.