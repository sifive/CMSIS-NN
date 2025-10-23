# RISC-V 64-bit Clang Toolchain for CMSIS-NN

## Overview

The `riscv64-clang.cmake` toolchain file enables cross-compilation of CMSIS-NN for RISC-V 64-bit architectures using the SiFive clang compiler. It includes automatic NEON to RVV (RISC-V Vector) conversion support.

## Supported RISC-V Architectures

| Architecture | Description | Use Case |
|--------------|-------------|----------|
| `rv64i` | Base 64-bit integer | Minimal |
| `rv64im` | Base + Multiply/Divide | Basic |
| `rv64imf` | Base + M + Single-precision Float | Floating-point |
| `rv64imafd` | Base + M + Double-precision Float | Standard |
| `rv64imafdc` | Base + M + F + D + Compressed | **Default** |
| `rv64imafdcv` | Base + M + F + D + Compressed + Vector | **Recommended** |
| `rv64imafdcv_zfh` | Base + M + F + D + Compressed + Vector + Half-precision | Advanced |

## Quick Start

### Build with Default Settings (rv64imafdc)

```bash
cd /path/to/CMSIS-NN
./cmake/build.sh --toolchain riscv64-clang
```

### Build with RVV Support (rv64imafdcv)

```bash
./cmake/build.sh --toolchain riscv64-clang --riscv-arch rv64imafdcv
```

### Build with NEON to RVV Conversion

```bash
./cmake/build.sh --toolchain riscv64-clang --riscv-arch rv64imafdc --optimization -Ofast
```

## Manual CMake Configuration

```bash
cd /path/to/CMSIS-NN
mkdir build
cd build

cmake .. \
  -DCMAKE_TOOLCHAIN_FILE=../cmake/riscv64-clang.cmake \
  -DTARGET_RISCV_ARCH=rv64imafdcv \
  -DCMSIS_OPTIMIZATION_LEVEL=-Ofast

make
```

### Default Flags

```
-march=rv64imafdc          # RISC-V architecture
-mabi=lp64d                # 64-bit ABI with double-precision float
-msifive-recode=neon       # NEON to RVV conversion
-Wall -Wextra              # Warnings
-fomit-frame-pointer       # Frame pointer optimization
```

### Optimization Levels

```bash
# Speed optimization (default)
./cmake/build.sh --toolchain riscv64-clang --optimization -Ofast

# Size optimization
./cmake/build.sh --toolchain riscv64-clang --optimization -Os

# Debug (no optimization)
./cmake/build.sh --toolchain riscv64-clang --optimization -O0

# Balanced
./cmake/build.sh --toolchain riscv64-clang --optimization -O2
```

## NEON to RVV Conversion

The `-msifive-recode=neon` flag enables automatic conversion of ARM NEON intrinsics to RISC-V Vector (RVV) instructions. This allows CMSIS-NN code written for ARM to run efficiently on RISC-V systems.

### Example

```c
// Original ARM NEON code
#include "arm_neon.h"

int8x16_t result = vaddq_s8(a, b);
```

With `-msifive-recode=neon`, this is automatically converted to equivalent RVV instructions:

```asm
# Converted to RISC-V Vector instructions
vadd.vi v0, v1, v2
```

## Customization

### Change Toolchain Path

If your SiFive toolchain is installed in a different location:

```bash
cmake .. \
  -DCMAKE_TOOLCHAIN_FILE=../cmake/riscv64-clang.cmake \
  -DSIFIVE_TOOLCHAIN_PATH=/path/to/your/toolchain/bin \
  -DTARGET_RISCV_ARCH=rv64imafdcv
```

Or edit `riscv64-clang.cmake`:

```cmake
set(SIFIVE_TOOLCHAIN_PATH "/your/custom/path/bin" CACHE PATH "Path to SiFive RISC-V toolchain")
```

### Enable/Disable RVV

```bash
cmake .. \
  -DCMAKE_TOOLCHAIN_FILE=../cmake/riscv64-clang.cmake \
  -DENABLE_RVV=ON \
  -DENABLE_NEON_RECODE=ON
```

## Verification

### Check Compiler

```bash
/sifive/tools/freedom-tools/toolsuite-linux/riscv64-unknown-linux-gnu-toolsuite-4.0.5-x86_64-linux-redhat8/bin/riscv64-unknown-linux-gnu-clang --version
```

### Check Build Output

```bash
# List library contents
riscv64-unknown-linux-gnu-ar -t build/libcmsis-nn.a | head -10

# Check library size
ls -lh build/libcmsis-nn.a

# Get detailed statistics
riscv64-unknown-linux-gnu-size build/libcmsis-nn.a
```

### Verify NEON Conversion

```bash
# Check if NEON intrinsics are being converted
riscv64-unknown-linux-gnu-objdump -d build/libcmsis-nn.a | grep -i "vadd\|vmul\|vld" | head -20
```

## Integration with Projects

### As Submodule

```bash
git submodule add https://github.com/ARM-software/CMSIS-NN.git third_party/cmsis-nn
```

### In CMakeLists.txt

```cmake
add_subdirectory(third_party/cmsis-nn)
target_link_libraries(your_app PRIVATE cmsis-nn)
```

### Build Your Project

```bash
cmake .. \
  -DCMAKE_TOOLCHAIN_FILE=../third_party/cmsis-nn/cmake/riscv64-clang.cmake \
  -DTARGET_RISCV_ARCH=rv64imafdcv

make
```

## Troubleshooting

### "riscv64-unknown-linux-gnu-clang: command not found"

Verify the toolchain path:
```bash
ls -la /sifive/tools/freedom-tools/toolsuite-linux/riscv64-unknown-linux-gnu-toolsuite-4.0.5-x86_64-linux-redhat8/bin/
```

Update the toolchain path in `riscv64-clang.cmake` if needed.

### CMake configuration fails

Check the CMake output for detailed error messages:
```bash
./cmake/build.sh --toolchain riscv64-clang --verbose
```

### Build fails with architecture errors

Verify the RISC-V architecture is supported:
```bash
riscv64-unknown-linux-gnu-clang -march=help
```

## Performance Considerations

### RVV vs Non-RVV

- **rv64imafdcv**: Enables RISC-V Vector Extension for better performance
- **rv64imafdc**: Standard configuration, good compatibility

### Optimization Levels

- **-Ofast**: Best performance, may affect accuracy
- **-O2**: Balanced performance and code size
- **-Os**: Smallest code size, slower execution

## References

- [SiFive RISC-V Toolchain](https://www.sifive.com/software)
- [RISC-V ISA Specification](https://riscv.org/specifications/)
- [RISC-V Vector Extension](https://github.com/riscv/riscv-v-spec)
- [CMSIS-NN GitHub](https://github.com/ARM-software/CMSIS-NN)

## License

CMSIS-NN is licensed under Apache License 2.0. See LICENSE file.

