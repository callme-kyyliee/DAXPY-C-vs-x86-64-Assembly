#ifndef DAXPY_H
#define DAXPY_H

void daxpy_c(int n, double A, double* X, double* Y, double* Z);
void daxpy_asm(int n, double A, double* X, double* Y, double* Z);

#endif