#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include "daxpy.h"

int main()
{
    int sizes[] = { 1 << 20, 1 << 24, 1 << 28 };
    int runs = 30;

    // 1. Spec Example Sanity Check
    double exX[] = { 1.0, 2.0, 3.0 };
    double exY[] = { 11.0, 12.0, 13.0 };
    double exZ_C[3], exZ_Asm[3];

    daxpy_c(3, 2.0, exX, exY, exZ_C);
    daxpy_asm(3, 2.0, exX, exY, exZ_Asm);

    printf("Sample Check (Expected: 13.00 16.00 19.00)\n");
    printf("C   : %.2f %.2f %.2f\n", exZ_C[0], exZ_C[1], exZ_C[2]);
    printf("Asm : %.2f %.2f %.2f\n", exZ_Asm[0], exZ_Asm[1], exZ_Asm[2]);

    // 2. Benchmark Loop
    for (int s = 0; s < 3; s++)
    {
        int n = sizes[s];
        double A = 2.0;

        printf("\n========================================\n");
        printf("Vector Size: %d\n", n);
        printf("========================================\n");
        fflush(stdout);

        double* X = malloc((size_t)n * sizeof(double));
        double* Y = malloc((size_t)n * sizeof(double));
        double* Z_C = malloc((size_t)n * sizeof(double));
        double* Z_Asm = malloc((size_t)n * sizeof(double));

        if (!X || !Y || !Z_C || !Z_Asm)
        {
            printf("Memory allocation failed for n = %d!\n", n);
            free(X); free(Y); free(Z_C); free(Z_Asm);
            return 1;
        }

        // Fast deterministic initialization (avoids 500M+ slow rand() calls)
        printf("Initializing vectors...");
        fflush(stdout);
        for (int i = 0; i < n; i++)
        {
            X[i] = (double)(i % 100) * 0.1;
            Y[i] = (double)((i + 50) % 100) * 0.1;
        }
        printf(" Done.\n");

        double cTime = 0.0;
        printf("Running C kernel (30 runs): ");
        fflush(stdout);
        for (int r = 0; r < runs; r++)
        {
            clock_t start = clock();
            daxpy_c(n, A, X, Y, Z_C);
            clock_t end = clock();
            cTime += (double)(end - start) / CLOCKS_PER_SEC;
            printf(".");
            fflush(stdout);
        }
        printf(" Done.\n");

        double asmTime = 0.0;
        printf("Running Asm kernel (30 runs): ");
        fflush(stdout);
        for (int r = 0; r < runs; r++)
        {
            clock_t start = clock();
            daxpy_asm(n, A, X, Y, Z_Asm);
            clock_t end = clock();
            asmTime += (double)(end - start) / CLOCKS_PER_SEC;
            printf(".");
            fflush(stdout);
        }
        printf(" Done.\n");

        // Print First 10 Elements
        printf("C   (first 10): ");
        for (int i = 0; i < 10; i++) printf("%.2f ", Z_C[i]);

        printf("\nAsm (first 10): ");
        for (int i = 0; i < 10; i++) printf("%.2f ", Z_Asm[i]);

        // Correctness Check
        int correct = 1;
        for (int i = 0; i < n; i++)
        {
            if (Z_C[i] != Z_Asm[i])
            {
                correct = 0;
                break;
            }
        }

        printf("\nCorrectness  : %s\n", correct ? "CORRECT" : "INCORRECT");
        printf("Avg C Time   : %.6f sec\n", cTime / runs);
        printf("Avg Asm Time : %.6f sec\n", asmTime / runs);

        free(X);
        free(Y);
        free(Z_C);
        free(Z_Asm);
    }

    return 0;
}