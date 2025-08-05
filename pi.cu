#include <cstdio>
#include <ctime>
#include <cmath>

#include <cuda.h>
#include <curand_kernel.h>

static const int GLOBAL_COUNT = 100000000000;

__global__ void coords(unsigned int* circle_count, unsigned int num_iters, unsigned long seed) {
    
    unsigned int tid = blockIdx.x * blockDim.x + threadIdx.x;
    if (tid >= num_iters) return;

    curandState state;
    curand_init(seed, tid, 0, &state);

    float x = curand_uniform(&state);
    float y = curand_uniform(&state);
    
    // Inside the circle
    if (x * x + y * y <= 1.0f) {
        atomicAdd(circle_count, 1u);
    }

    // // Randomize coord

    // double x_coord = (double)rand()/(double)RAND_MAX;
    // double y_coord = (double)rand()/(double)RAND_MAX;
    
    // // printf("x-y coord = %f, %f\n", x_coord, y_coord);
    // return hypot(x_coord, y_coord);
}

int main() {
    // srand((unsigned)time(NULL));
    // double total = 0, circle = 0;
    // double hypotenuse, pi;
    // int min = 0, max = 1;
    
    unsigned int* circle_count;
    cudaMalloc(&circle_count, sizeof(unsigned int));
    cudaMemset(circle_count, 0, sizeof(unsigned int));

    const int threadsPerBlock = 256;
    const int blocksPerGrid = (GLOBAL_COUNT + threadsPerBlock - 1) / threadsPerBlock;
    unsigned long seed = static_cast<unsigned long>(time(nullptr));

    coords<<<blocksPerGrid, threadsPerBlock>>>(circle_count, GLOBAL_COUNT, seed);
    cudaDeviceSynchronize();

    unsigned int final_circle_count = 0;
    cudaMemcpy(&final_circle_count, circle_count, sizeof(unsigned int), cudaMemcpyDeviceToHost);


    double pi = 4.0 * static_cast<double>(final_circle_count) / GLOBAL_COUNT;
    std::printf("pi = %f", pi);

    cudaFree(circle_count);


    // // Parallelize this loop
    // for (int i = 0; i < global_count; i++) {
    //     hypotenuse = coords(min, max);
    //     if (hypotenuse <= 1) {
    //         circle ++;
    //     }
    //     total ++;
    // }
    // pi = (circle * 4) / total;
    // printf("pi = %f\n", pi);


    return pi;
}