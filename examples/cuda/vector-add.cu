#include <cuda_runtime.h>
#include <cstdio>
#include <cstdlib>

void checkCuda(cudaError_t status) {
    if (status != cudaSuccess) {
        std::fprintf(stderr, "CUDA: %s\n", cudaGetErrorString(status));
        std::exit(EXIT_FAILURE);
    }
}

__global__ void add(const float* left, const float* right, float* result, int count) {
    int index = blockIdx.x * blockDim.x + threadIdx.x;
    if (index < count) result[index] = left[index] + right[index];
}

int main() {
    constexpr int count = 1024;
    float *left, *right, *result;
    cudaDeviceProp device;
    checkCuda(cudaGetDeviceProperties(&device, 0));
    std::printf("GPU: %s, compute capability %d.%d\n", device.name, device.major, device.minor);
    checkCuda(cudaMallocManaged(&left, count * sizeof(float)));
    checkCuda(cudaMallocManaged(&right, count * sizeof(float)));
    checkCuda(cudaMallocManaged(&result, count * sizeof(float)));
    for (int index = 0; index < count; ++index) {
        left[index] = static_cast<float>(index);
        right[index] = 2.0f;
    }
    add<<<(count + 255) / 256, 256>>>(left, right, result, count);
    checkCuda(cudaGetLastError());
    checkCuda(cudaDeviceSynchronize());
    for (int index = 0; index < count; ++index) {
        if (result[index] != left[index] + right[index]) {
            std::fprintf(stderr, "Incorrect result at %d\n", index);
            return EXIT_FAILURE;
        }
    }
    checkCuda(cudaFree(left));
    checkCuda(cudaFree(right));
    checkCuda(cudaFree(result));
    std::puts("Vector addition passed.");
}
