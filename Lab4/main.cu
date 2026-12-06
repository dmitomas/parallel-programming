#include <iostream>
#include <windows.h>
#include <vector>
#include <random>
#include <fstream>
#include <cstddef>
#include <stdexcept>
#include <string>
#include <cuda_runtime.h>


using matrix = std::vector<int>;


__global__ void multiplyGPU(const int* A, const int* B, int* C, int n) {
    int row = blockIdx.y * blockDim.y + threadIdx.y;
    int col = blockIdx.x * blockDim.x + threadIdx.x;

    if (row < n && col < n) {
        int sum = 0;
        for (int k = 0; k < n; ++k) {
            sum += A[row * n + k] * B[k * n + col];
        }
        C[row * n + col] = sum;
    }
}


matrix generate_matrix(int n) {
    std::random_device rd;
    std::mt19937 gen(rd());
    std::uniform_int_distribution<int> dist(-100, 100);

    matrix M(n * n);
    for (int i = 0; i < n * n; ++i) {
        M[i] = dist(gen);
    }
    return M;
}


void write_matrix(const std::string& file, const matrix& M, int n) {
    std::ofstream f(file);
    if (!f) {
        throw std::runtime_error("Cannot open " + file);
    }

    f << n << '\n';
    for (int i = 0; i < n; ++i) {
        for (int j = 0; j < n; ++j) {
            f << M[i * n + j] << (j == n - 1 ? '\n' : ' ');
        }
    }
}


int main(int argc, char* argv[]) {
    SetConsoleOutputCP(CP_UTF8);
    SetConsoleCP(CP_UTF8);

    int N = 1000;
    int block_size = 16;

    if (argc >= 2) {
        N = std::stoi(argv[1]);
    }
    if (argc >= 3) {
        block_size = std::stoi(argv[2]);
    }

    if (block_size > 32 || block_size <= 0) {
        std::cout << "Error: block side size must be between 1 and 32" << std::endl;
        return 1;
    }

    matrix A = generate_matrix(N);
    matrix B = generate_matrix(N);
    matrix C(N * N, 0);

    write_matrix("assets\\data\\matrix_A", A, N);
    write_matrix("assets\\data\\matrix_B", B, N);

    size_t bytes = N * N * sizeof(int);
    int* d_A, * d_B, * d_C;

    cudaMalloc(&d_A, bytes);
    cudaMalloc(&d_B, bytes);
    cudaMalloc(&d_C, bytes);
    cudaMemcpy(d_A, A.data(), bytes, cudaMemcpyHostToDevice);
    cudaMemcpy(d_B, B.data(), bytes, cudaMemcpyHostToDevice);

    dim3 threads(block_size, block_size);
    dim3 blocks((N + block_size - 1) / block_size, (N + block_size - 1) / block_size);

    cudaEvent_t start, stop;
    cudaEventCreate(&start);
    cudaEventCreate(&stop);
    cudaEventRecord(start);

    multiplyGPU << <blocks, threads >> > (d_A, d_B, d_C, N);

    cudaEventRecord(stop);
    cudaEventSynchronize(stop);
    float milliseconds = 0;
    cudaEventElapsedTime(&milliseconds, start, stop);

    cudaMemcpy(C.data(), d_C, bytes, cudaMemcpyDeviceToHost);
    cudaFree(d_A);
    cudaFree(d_B);
    cudaFree(d_C);

    write_matrix("assets\\data\\result_matrix_C", C, N);

    std::cout << "Размерность матрицы: " << N << "x" << N << std::endl;
    std::cout << "Конфигурация блока: " << block_size << "x" << block_size << " (" << block_size * block_size << " потоков)" << std::endl;
    std::cout << "Длительность вычислений: " << milliseconds / 1000.0f << " сек." << std::endl;
}
