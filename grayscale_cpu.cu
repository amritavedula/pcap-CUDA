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

// Function to convert JPG image to grayscale
void JpgToGray(unsigned char *img, int width, int height)
{
    unsigned bytePerPixel = 3;
    unsigned char* pixelOffset;

    for (int j = 0; j < height; j++)
    {
        for (int i = 0; i < width; i++)
        {
            // Accessing the (i, j)th pixel which is composed of R, G, B
            pixelOffset = img + (i + width * j) * bytePerPixel;
            unsigned char r = pixelOffset[0];
            unsigned char g = pixelOffset[1]; 
            unsigned char b = pixelOffset[2];
            unsigned char gray = r * 0.2126 + g * 0.7152 + b * 0.0722; // Applying formula for grayscale
            pixelOffset[0] = gray;
            pixelOffset[1] = gray;
            pixelOffset[2] = gray;
        }
    }
}

int main(int argc, char *argv[])
{
    // Structures to store the start and end times for CPU computation
    struct timeval cpu_start, cpu_end;

    // Load JPG image into an array using stb library. Filename is received as argv[1]
    int width, height, channels;
    unsigned char *img = stbi_load(argv[1], &width, &height, &channels, 0);

    // Call grayscale function
    gettimeofday(&cpu_start, NULL);
    JpgToGray(img, width, height);
    gettimeofday(&cpu_end, NULL);

    // Save array to JPG using stb library. Filename is received as argv[2]
    stbi_write_jpg(argv[2], width, height, channels, img, 95);

    // Calculate and print time gap
    struct timeval cpu_gap;
    getGapTime(&cpu_start, &cpu_end, &cpu_gap);
    float f_cpu_gap = timevalToFloat(&cpu_gap);

    printf("CPU version computation time: %.6f\n", f_cpu_gap);
    
    stbi_image_free(img);

    return 0;
}
