How to run:

nvcc flip_gpu.cu -o flipgpu
nvcc flip_cpu.cu -o flipcpu
nvcc grayscale_cpu.cu -o graycpu
nvcc grayscale_gpu.cu -o graygpu

./graygpu input.jpg output_grayscale_gpu.jpg
./graycpu input.jpg output_grayscale_cpu.jpg
./graygpu input_small.jpg output_small_grayscale_gpu.jpg
./graycpu input_small.jpg output_small_grayscale_cpu.jpg
./flipgpu input.jpg output_flip_gpu.jpg
./flipcpu input.jpg output_flip_cpu.jpg
./flipgpu input_small.jpg output_small_flip_gpu.jpg
./flipcpu input_small.jpg output_small_flip_cpu.jpg