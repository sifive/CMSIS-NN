#
# SPDX-FileCopyrightText: Copyright 2024 Arm Limited and/or its affiliates <open-source-office@arm.com>
#
# SPDX-License-Identifier: Apache-2.0
#
# RISC-V 64-bit Toolchain File for SiFive clang
# This toolchain file configures CMake to use the SiFive RISC-V clang toolchain
# with support for NEON to RVV (RISC-V Vector) conversion.
#
# Features:
#   - SiFive RISC-V 64-bit clang compiler
#   - Automatic NEON to RVV conversion (-msifive-recode=neon)
#   - Support for various RISC-V extensions (RVV, RVF, RVD, etc.)
#   - Optimized for neural network workloads
#
# Usage:
#   cmake .. -DCMAKE_TOOLCHAIN_FILE=cmake/riscv64-clang.cmake -DTARGET_RISCV_ARCH=rv64imafdc
#
# Supported RISC-V Architectures:
#   - rv64i          : Base 64-bit integer
#   - rv64im         : Base + Multiply/Divide
#   - rv64imf        : Base + M + Single-precision Float
#   - rv64imafd      : Base + M + Double-precision Float
#   - rv64imafdc     : Base + M + F + D + Compressed (default)
#   - rv64imafdcv    : Base + M + F + D + Compressed + Vector
#   - rv64imafdcv_zfh: Base + M + F + D + Compressed + Vector + Half-precision
#

# Prevent CMake from trying to test the compiler
set(CMAKE_TRY_COMPILE_TARGET_TYPE STATIC_LIBRARY)

# Set system information
set(CMAKE_SYSTEM_NAME Linux)
set(CMAKE_SYSTEM_PROCESSOR RISCV64)

# SiFive RISC-V Toolchain Path
set(SIFIVE_TOOLCHAIN_PATH "/sifive/tools/freedom-tools/toolsuite-linux/riscv64-unknown-linux-gnu-toolsuite-4.0.5-x86_64-linux-redhat8/bin" 
    CACHE PATH "Path to SiFive RISC-V toolchain")

# Specify the cross compiler
set(CMAKE_C_COMPILER "${SIFIVE_TOOLCHAIN_PATH}/riscv64-unknown-linux-gnu-clang" CACHE FILEPATH "C compiler")
set(CMAKE_CXX_COMPILER "${SIFIVE_TOOLCHAIN_PATH}/riscv64-unknown-linux-gnu-clang++" CACHE FILEPATH "C++ compiler")
set(CMAKE_ASM_COMPILER "${SIFIVE_TOOLCHAIN_PATH}/riscv64-unknown-linux-gnu-clang" CACHE FILEPATH "ASM compiler")
set(CMAKE_AR "${SIFIVE_TOOLCHAIN_PATH}/riscv64-unknown-linux-gnu-ar" CACHE FILEPATH "Archiver")
set(CMAKE_RANLIB "${SIFIVE_TOOLCHAIN_PATH}/riscv64-unknown-linux-gnu-ranlib" CACHE FILEPATH "Ranlib")
set(CMAKE_OBJCOPY "${SIFIVE_TOOLCHAIN_PATH}/riscv64-unknown-linux-gnu-objcopy" CACHE FILEPATH "Object copy")
set(CMAKE_OBJDUMP "${SIFIVE_TOOLCHAIN_PATH}/riscv64-unknown-linux-gnu-objdump" CACHE FILEPATH "Object dump")
set(CMAKE_SIZE "${SIFIVE_TOOLCHAIN_PATH}/riscv64-unknown-linux-gnu-size" CACHE FILEPATH "Size")

# Set default RISC-V architecture if not specified
if(NOT DEFINED TARGET_RISCV_ARCH)
    set(TARGET_RISCV_ARCH "rv64imafdc" CACHE STRING "Target RISC-V architecture")
    message(STATUS "TARGET_RISCV_ARCH not specified, using default: ${TARGET_RISCV_ARCH}")
endif()

# RISC-V architecture flags
set(RISCV_ARCH_FLAGS "-march=${TARGET_RISCV_ARCH}")

# ABI selection (lp64d = 64-bit long/pointer, double-precision float)
set(RISCV_ABI_FLAGS "-mabi=lp64d")

# SiFive NEON to RVV conversion flag
# This enables automatic conversion of ARM NEON intrinsics to RISC-V Vector (RVV) instructions
set(SIFIVE_RECODE_FLAGS "-msifive-recode=neon")

# Compiler flags
set(CMAKE_C_FLAGS "${RISCV_ARCH_FLAGS} ${RISCV_ABI_FLAGS} ${SIFIVE_RECODE_FLAGS} -Wall -Wextra -Wno-unused-parameter -fomit-frame-pointer" 
    CACHE STRING "C Flags")
set(CMAKE_CXX_FLAGS "${CMAKE_C_FLAGS} -fno-exceptions -fno-rtti" CACHE STRING "CXX Flags")
set(CMAKE_ASM_FLAGS "${RISCV_ARCH_FLAGS} ${RISCV_ABI_FLAGS} -x assembler-with-cpp" CACHE STRING "ASM Flags")

# Linker flags
set(CMAKE_EXE_LINKER_FLAGS "-Wl,--gc-sections" CACHE STRING "Linker Flags")

# Optimization level (can be overridden)
if(NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE Release CACHE STRING "Build type" FORCE)
endif()

# Default optimization level
if(NOT DEFINED CMSIS_OPTIMIZATION_LEVEL)
    set(CMSIS_OPTIMIZATION_LEVEL "-Ofast" CACHE STRING "Compiler optimization level")
endif()

# Search for programs, libraries and include files in the target environment
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)

# Disable compiler checks
set(CMAKE_C_COMPILER_WORKS TRUE)
set(CMAKE_CXX_COMPILER_WORKS TRUE)

# Additional RISC-V specific options
option(ENABLE_RVV "Enable RISC-V Vector Extension (RVV)" ON)
option(ENABLE_NEON_RECODE "Enable NEON to RVV recoding" ON)

if(ENABLE_RVV)
    message(STATUS "RISC-V Vector Extension (RVV) enabled")
endif()

if(ENABLE_NEON_RECODE)
    message(STATUS "NEON to RVV recoding enabled (-msifive-recode=neon)")
endif()

message(STATUS "RISC-V Clang Toolchain Configuration:")
message(STATUS "  Target Architecture: ${TARGET_RISCV_ARCH}")
message(STATUS "  ABI: lp64d (64-bit, double-precision float)")
message(STATUS "  C Compiler: ${CMAKE_C_COMPILER}")
message(STATUS "  NEON Recode: Enabled")
message(STATUS "  Optimization: ${CMSIS_OPTIMIZATION_LEVEL}")

