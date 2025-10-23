#
# SPDX-FileCopyrightText: Copyright 2024 Arm Limited and/or its affiliates <open-source-office@arm.com>
#
# SPDX-License-Identifier: Apache-2.0
#
# ARM Cortex-M Toolchain File for Arm Compiler (armclang)
# This toolchain file configures CMake to use the Arm Compiler
# for cross-compiling to ARM Cortex-M microcontrollers.
#
# Usage:
#   cmake .. -DCMAKE_TOOLCHAIN_FILE=cmake/armclang.cmake -DTARGET_CPU=cortex-m55
#
# Note: Requires Arm Compiler to be installed and in PATH
#

# Prevent CMake from trying to test the compiler
set(CMAKE_TRY_COMPILE_TARGET_TYPE STATIC_LIBRARY)

# Set system information
set(CMAKE_SYSTEM_NAME Generic)
set(CMAKE_SYSTEM_PROCESSOR ARM)

# Specify the cross compiler
set(CMAKE_C_COMPILER armclang CACHE FILEPATH "C compiler")
set(CMAKE_CXX_COMPILER armclang++ CACHE FILEPATH "C++ compiler")
set(CMAKE_ASM_COMPILER armclang CACHE FILEPATH "ASM compiler")
set(CMAKE_AR armar CACHE FILEPATH "Archiver")
set(CMAKE_RANLIB armar CACHE FILEPATH "Ranlib")

# Set default TARGET_CPU if not specified
if(NOT DEFINED TARGET_CPU)
    set(TARGET_CPU "cortex-m55" CACHE STRING "Target CPU")
    message(STATUS "TARGET_CPU not specified, using default: ${TARGET_CPU}")
endif()

# CPU-specific flags for armclang
set(CPU_FLAGS "-mcpu=${TARGET_CPU}")

# Floating point support based on CPU
if(TARGET_CPU MATCHES "cortex-m4f|cortex-m7f|cortex-m33f|cortex-m55f|cortex-m85f")
    set(CPU_FLAGS "${CPU_FLAGS} -mfpu=fpv5-d16 -mfloat-abi=hard")
elseif(TARGET_CPU MATCHES "cortex-m4|cortex-m7|cortex-m33|cortex-m55|cortex-m85")
    set(CPU_FLAGS "${CPU_FLAGS} -mfloat-abi=soft")
endif()

# Compiler flags
set(CMAKE_C_FLAGS "${CPU_FLAGS} -Wall -Wextra -Wno-unused-parameter" CACHE STRING "C Flags")
set(CMAKE_CXX_FLAGS "${CMAKE_C_FLAGS} -fno-exceptions -fno-rtti" CACHE STRING "CXX Flags")
set(CMAKE_ASM_FLAGS "${CPU_FLAGS} -x assembler-with-cpp" CACHE STRING "ASM Flags")

# Linker flags
set(CMAKE_EXE_LINKER_FLAGS "--strict --summary_all" CACHE STRING "Linker Flags")

# Optimization level
if(NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE Release CACHE STRING "Build type" FORCE)
endif()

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

message(STATUS "Arm Compiler Toolchain Configuration:")
message(STATUS "  Target CPU: ${TARGET_CPU}")
message(STATUS "  C Compiler: ${CMAKE_C_COMPILER}")
message(STATUS "  Optimization: ${CMSIS_OPTIMIZATION_LEVEL}")

