#include <stdio.h>
#include <stdlib.h>
#include <sys/time.h> // Header file for time-related functions

// Include stb_image and stb_image_write header files
#define STB_IMAGE_IMPLEMENTATION
#include "stb_image.h"
#define STB_IMAGE_WRITE_IMPLEMENTATION
#include "stb_image_write.h"

// Function to calculate the time gap between two time points
void getGapTime(struct timeval* start_time, struct timeval* end_time, struct timeval* gap_time)
{
    gap_time->tv_sec = end_time->tv_sec - start_time->tv_sec;
    gap_time->tv_usec = end_time->tv_usec - start_time->tv_usec;
    if(gap_time->tv_usec < 0){
        gap_time->tv_usec = gap_time->tv_usec + 1000000;
        gap_time->tv_sec -= 1;
    }
}

// Function to convert timeval struct to float
float timevalToFloat(struct timeval* time){
    double val;
    val = time->tv_sec;
    val += (time->tv_usec * 0.000001);
    return val;
}

// Kernel function to perform left-right flipping of a JPG image
__global__ void LRFlip(unsigned char *img, unsigned char *flip_img, int width, int height)
{
    int tid = blockDim.x * blockIdx.x + threadIdx.x;
    unsigned bytePerPixel = 3;
    unsigned char* pixelOffset;
    unsigned char* toOffset;

    if (tid < width * height)
    {
        // Accessing the (i, j)th pixel which is composed of R, G, B
        pixelOffset = img + tid * bytePerPixel;
        toOffset = flip_img + (((tid / width) + 1) * width - 1 - (tid % width)) * bytePerPixel;
        for (int index = 0; index < 3; index++)
        {
            toOffset[index] = pixelOffset[index];
        }
    }
}

int main(int argc, char *argv[])
{
    // Structures to store the start and end times for memory copy and GPU computation
    struct timeval htod_start, htod_end;
    struct timeval gpu_start, gpu_end;
    struct timeval dtoh_start, dtoh_end;

    // Load JPG image into an array using stb library. Filename is received as argv[1]
    int width, height, channels;
    unsigned bytePerPixel = 3;
    unsigned char *img = stbi_load(argv[1], &width, &height, &channels, 0);
    unsigned char *d_img;
    unsigned char *flip_img;

    int size = width * height * bytePerPixel * sizeof(char);
    int totalThread = width * height;
    int blockCount, threadCount;
    threadCount = 1024;
    blockCount = totalThread / threadCount;

    // Allocate memory for the arrays on the device
    cudaMalloc((void **)&d_img, size);
    cudaMalloc((void **)&flip_img, size);

    // Copy arrays from host to device
    gettimeofday(&htod_start, NULL);
    cudaMemcpy(d_img, img, size, cudaMemcpyHostToDevice);
    gettimeofday(&htod_end, NULL);

    // Call kernel function for left-right flipping
    gettimeofday(&gpu_start, NULL);
    LRFlip<<<blockCount+1, threadCount>>>(d_img, flip_img, width, height);
    cudaDeviceSynchronize();
    gettimeofday(&gpu_end, NULL);

    // Copy array from device to host
    gettimeofday(&dtoh_start, NULL);
    cudaMemcpy(img, flip_img, size, cudaMemcpyDeviceToHost);
    gettimeofday(&dtoh_end, NULL);

    // Save array to JPG using stb library. Filename is received as argv[2]
    stbi_write_jpg(argv[2], width, height, channels, img, 95);

    // Calculate and print time gaps
    struct timeval htod_gap, gpu_gap, dtoh_gap;
    getGapTime(&htod_start, &htod_end, &htod_gap);
    getGapTime(&gpu_start, &gpu_end, &gpu_gap);
    getGapTime(&dtoh_start, &dtoh_end, &dtoh_gap);
    
    float f_htod_gap = timevalToFloat(&htod_gap);
    float f_gpu_gap = timevalToFloat(&gpu_gap);
    float f_dtoh_gap = timevalToFloat(&dtoh_gap);
    float total_gap = f_htod_gap + f_gpu_gap + f_dtoh_gap;

    printf("GPU version computation time: %.6f + %.6f + %.6f = %.6f\n", f_htod_gap, f_gpu_gap, f_dtoh_gap, total_gap);

    stbi_image_free(img);
    cudaFree(d_img);
    cudaFree(flip_img);

    return 0;
}
