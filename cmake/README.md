# CMSIS-NN CMake Toolchain Files

This directory contains CMake toolchain files for cross-compiling CMSIS-NN to various ARM Cortex-M microcontrollers.

## Available Toolchains

### 1. arm-none-eabi-gcc.cmake
GNU Arm Embedded Toolchain (recommended for most users)

**Requirements:**
```bash
sudo apt install gcc-arm-none-eabi
```

**Usage:**
```bash
cd /path/to/CMSIS-NN
mkdir build
cd build

cmake .. \
  -DCMAKE_TOOLCHAIN_FILE=../cmake/arm-none-eabi-gcc.cmake \
  -DTARGET_CPU=cortex-m55

make
```

### 2. armclang.cmake
Arm Compiler (armclang)

**Requirements:**
- Arm Compiler installed and in PATH

**Usage:**
```bash
cd /path/to/CMSIS-NN
mkdir build
cd build

cmake .. \
  -DCMAKE_TOOLCHAIN_FILE=../cmake/armclang.cmake \
  -DTARGET_CPU=cortex-m55

make
```

## Supported TARGET_CPU Values

| CPU | Description |
|-----|-------------|
| cortex-m0 | ARM Cortex-M0 |
| cortex-m0plus | ARM Cortex-M0+ |
| cortex-m3 | ARM Cortex-M3 |
| cortex-m4 | ARM Cortex-M4 (soft-float) |
| cortex-m4f | ARM Cortex-M4 (hard-float) |
| cortex-m7 | ARM Cortex-M7 (soft-float) |
| cortex-m7f | ARM Cortex-M7 (hard-float) |
| cortex-m33 | ARM Cortex-M33 (soft-float) |
| cortex-m33f | ARM Cortex-M33 (hard-float) |
| cortex-m55 | ARM Cortex-M55 (soft-float) |
| cortex-m55f | ARM Cortex-M55 (hard-float) |
| cortex-m85 | ARM Cortex-M85 (soft-float) |
| cortex-m85f | ARM Cortex-M85 (hard-float) |

## CMake Options

### Required Options
- `TARGET_CPU`: Target CPU (e.g., cortex-m55)
- `CMAKE_TOOLCHAIN_FILE`: Path to this toolchain file

### Optional Options
- `CMSIS_OPTIMIZATION_LEVEL`: Compiler optimization level (default: `-Ofast`)
  - `-O0`: No optimization
  - `-O1`: Optimize
  - `-O2`: Optimize more
  - `-O3`: Optimize even more
  - `-Ofast`: Optimize for speed (default)
  - `-Os`: Optimize for size

**Example with custom optimization:**
```bash
cmake .. \
  -DCMAKE_TOOLCHAIN_FILE=../cmake/arm-none-eabi-gcc.cmake \
  -DTARGET_CPU=cortex-m55 \
  -DCMSIS_OPTIMIZATION_LEVEL=-Os
```

## Building CMSIS-NN Library

```bash
cd /path/to/CMSIS-NN
mkdir build
cd build

# Configure
cmake .. \
  -DCMAKE_TOOLCHAIN_FILE=../cmake/arm-none-eabi-gcc.cmake \
  -DTARGET_CPU=cortex-m55

# Build
make

# Output library
ls -lh libcmsis-nn.a
```

## Verifying Installation

Check if the ARM toolchain is installed:
```bash
arm-none-eabi-gcc --version
arm-none-eabi-g++ --version
```

## Troubleshooting

### "arm-none-eabi-gcc: command not found"
Install the ARM toolchain:
```bash
sudo apt install gcc-arm-none-eabi
```

### CMake configuration fails
Ensure you're using CMake 3.15.6 or later:
```bash
cmake --version
```

### Build fails with architecture errors
Verify the TARGET_CPU value matches your hardware. Use `arm-none-eabi-gcc -mcpu=help` to see supported values.

## Integration with Other Projects

To use CMSIS-NN as a submodule in your project:

```bash
# Add as submodule
git submodule add https://github.com/ARM-software/CMSIS-NN.git third_party/cmsis-nn

# In your CMakeLists.txt
add_subdirectory(third_party/cmsis-nn)
target_link_libraries(your_target PRIVATE cmsis-nn)
```

Then build with:
```bash
cmake .. \
  -DCMAKE_TOOLCHAIN_FILE=third_party/cmsis-nn/cmake/arm-none-eabi-gcc.cmake \
  -DTARGET_CPU=cortex-m55
```

## References

- [ARM GNU Embedded Toolchain](https://developer.arm.com/tools-and-software/open-source-software/gnu-toolchain/gnu-rm)
- [Arm Compiler](https://developer.arm.com/tools-and-software/embedded/arm-compiler)
- [CMSIS-NN GitHub](https://github.com/ARM-software/CMSIS-NN)

