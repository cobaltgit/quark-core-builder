#!/bin/bash

set -e

. "$(dirname "$0")/../env.sh"

CORE_NAME="superwhizkid"
CORE_REPO="https://github.com/ryanmsartor/superwhizkid.git"
SRC_DIR="/tmp/$CORE_NAME"
BUILD_DIR="/tmp/$CORE_NAME-build"
TOOLCHAIN_FILE="/tmp/$CORE_NAME-toolchain.cmake"

ARCH_FLAGS="-O3 -mcpu=cortex-a7 -mfpu=neon-vfpv4 -mfloat-abi=hard \
-fomit-frame-pointer -ffunction-sections -fdata-sections -ffast-math \
-fuse-linker-plugin -flto=auto"

cat > "$TOOLCHAIN_FILE" << EOF
set(CMAKE_SYSTEM_NAME Linux)
set(CMAKE_SYSTEM_PROCESSOR arm)

set(CMAKE_C_COMPILER   ${CROSS}-gcc)
set(CMAKE_CXX_COMPILER ${CROSS}-g++)
set(CMAKE_AR           ${CROSS}-gcc-ar CACHE FILEPATH "" FORCE)
set(CMAKE_RANLIB       ${CROSS}-gcc-ranlib CACHE FILEPATH "" FORCE)
set(CMAKE_STRIP        ${CROSS}-strip CACHE FILEPATH "" FORCE)

set(CMAKE_SYSROOT ${SYSROOT})
set(CMAKE_FIND_ROOT_PATH ${SYSROOT})
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)

set(CMAKE_C_FLAGS_INIT "${ARCH_FLAGS}" CACHE STRING "" FORCE)
set(CMAKE_CXX_FLAGS_INIT "${ARCH_FLAGS}" CACHE STRING "" FORCE)
EOF

cd /tmp
rm -rf "$SRC_DIR" "$BUILD_DIR"
git clone --depth 1 "$CORE_REPO" "$SRC_DIR"

cmake -S "$SRC_DIR" -B "$BUILD_DIR" -GNinja \
    -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_FILE" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
    -DCMAKE_INTERPROCEDURAL_OPTIMIZATION=ON \
    -DCMAKE_SHARED_LINKER_FLAGS="$LDFLAGS"

cmake --build "$BUILD_DIR" --parallel "$(nproc)"

cp "$BUILD_DIR/${CORE_NAME}_libretro.so" "/output/cores/${CORE_NAME}_libretro.so"
cp "$SRC_DIR/libretro/${CORE_NAME}_libretro.info" "/output/core_info/${CORE_NAME}_libretro.info"

rm -rf "$SRC_DIR" "$BUILD_DIR" "$TOOLCHAIN_FILE"
echo "Done!"
