#
# SPDX-FileCopyrightText: Copyright 2024 Arm Limited and/or its affiliates <open-source-office@arm.com>
#
# SPDX-License-Identifier: Apache-2.0
#
# ARM Cortex-M Toolchain File for arm-none-eabi-gcc
# This toolchain file configures CMake to use the ARM GNU Embedded Toolchain
# for cross-compiling to ARM Cortex-M microcontrollers.
#
# Usage:
#   cmake .. -DCMAKE_TOOLCHAIN_FILE=cmake/arm-none-eabi-gcc.cmake -DTARGET_CPU=cortex-m55
#
# Supported TARGET_CPU values:
#   - cortex-m0, cortex-m0plus
#   - cortex-m3
#   - cortex-m4, cortex-m4f
#   - cortex-m7, cortex-m7f
#   - cortex-m33, cortex-m33f
#   - cortex-m55, cortex-m55f
#   - cortex-m85, cortex-m85f
#

# Prevent CMake from trying to test the compiler
set(CMAKE_TRY_COMPILE_TARGET_TYPE STATIC_LIBRARY)

# Set system information
set(CMAKE_SYSTEM_NAME Generic)
set(CMAKE_SYSTEM_PROCESSOR ARM)

# Specify the cross compiler
set(CMAKE_C_COMPILER arm-none-eabi-gcc CACHE FILEPATH "C compiler")
set(CMAKE_CXX_COMPILER arm-none-eabi-g++ CACHE FILEPATH "C++ compiler")
set(CMAKE_ASM_COMPILER arm-none-eabi-gcc CACHE FILEPATH "ASM compiler")
set(CMAKE_AR arm-none-eabi-ar CACHE FILEPATH "Archiver")
set(CMAKE_RANLIB arm-none-eabi-ranlib CACHE FILEPATH "Ranlib")
set(CMAKE_OBJCOPY arm-none-eabi-objcopy CACHE FILEPATH "Object copy")
set(CMAKE_OBJDUMP arm-none-eabi-objdump CACHE FILEPATH "Object dump")
set(CMAKE_SIZE arm-none-eabi-size CACHE FILEPATH "Size")

# Set default TARGET_CPU if not specified
if(NOT DEFINED TARGET_CPU)
    set(TARGET_CPU "cortex-m55" CACHE STRING "Target CPU")
    message(STATUS "TARGET_CPU not specified, using default: ${TARGET_CPU}")
endif()

# CPU-specific flags
set(CPU_FLAGS "-mcpu=${TARGET_CPU} -mthumb")

# Floating point support based on CPU
if(TARGET_CPU MATCHES "cortex-m4f|cortex-m7f|cortex-m33f|cortex-m55f|cortex-m85f")
    set(CPU_FLAGS "${CPU_FLAGS} -mfpu=fpv5-d16 -mfloat-abi=hard")
elseif(TARGET_CPU MATCHES "cortex-m4|cortex-m7|cortex-m33|cortex-m55|cortex-m85")
    # These can have optional FPU, default to soft-float
    set(CPU_FLAGS "${CPU_FLAGS} -mfloat-abi=soft")
endif()

# Note: -mcpu flag already includes architecture information, so -march is not needed
# and can cause conflicts with newer GCC versions

# Compiler flags
set(CMAKE_C_FLAGS "${CPU_FLAGS} -Wall -Wextra -Wno-unused-parameter -fomit-frame-pointer" CACHE STRING "C Flags")
set(CMAKE_CXX_FLAGS "${CMAKE_C_FLAGS} -fno-exceptions -fno-rtti" CACHE STRING "CXX Flags")
set(CMAKE_ASM_FLAGS "${CPU_FLAGS} -x assembler-with-cpp" CACHE STRING "ASM Flags")

# Linker flags
set(CMAKE_EXE_LINKER_FLAGS "-Wl,--gc-sections -Wl,--print-memory-usage" CACHE STRING "Linker Flags")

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

message(STATUS "ARM Toolchain Configuration:")
message(STATUS "  Target CPU: ${TARGET_CPU}")
message(STATUS "  C Compiler: ${CMAKE_C_COMPILER}")
message(STATUS "  Optimization: ${CMSIS_OPTIMIZATION_LEVEL}")

