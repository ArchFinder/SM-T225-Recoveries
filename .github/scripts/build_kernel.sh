#!/usr/bin/env bash
set -euo pipefail

# Build SM-T225 (gta7lite) Linux 4.19 kernel + DTB and copy outputs into the device tree prebuilt/ dir.
# Usage: build_kernel.sh <manifest_dir> <device_dir> [kernel_repo] [kernel_branch] [defconfig]

MANIFEST_DIR="${1:?manifest_dir is required}"
DEVICE_DIR="${2:?device_dir is required}"
KERNEL_REPO="${3:-https://github.com/gta7lite/android_kernel_samsung_mt6765.git}"
KERNEL_BRANCH="${4:-lineage-23.0}"
KERNEL_DEFCONFIG="${5:-gta7lite_defconfig}"

WORK_DIR="${RUNNER_TEMP:-/tmp}/kernel_build"
KERNEL_SRC="${WORK_DIR}/src"
KERNEL_OUT="${WORK_DIR}/out"
ARTIFACT_DIR="${GITHUB_WORKSPACE:-$PWD}/build_artifacts/kernel"

rm -rf "${WORK_DIR}"
mkdir -p "${WORK_DIR}" "${ARTIFACT_DIR}"

echo "::group::Clone kernel source (${KERNEL_REPO} @ ${KERNEL_BRANCH})"
git clone --depth=1 -b "${KERNEL_BRANCH}" "${KERNEL_REPO}" "${KERNEL_SRC}"
echo "::endgroup::"

echo "::group::Locate AOSP Clang & GCC toolchains"
CLANG_ROOT="${MANIFEST_DIR}/prebuilts/clang/host/linux-x86"
CLANG_DIR=""
if [ -d "${CLANG_ROOT}/clang-r416183b" ]; then
  CLANG_DIR="${CLANG_ROOT}/clang-r416183b"
elif [ -d "${CLANG_ROOT}" ]; then
  CLANG_DIR="$(find "${CLANG_ROOT}" -maxdepth 1 -mindepth 1 -type d -name 'clang-r*' | sort -V | tail -n 1 || true)"
fi

if [ -z "${CLANG_DIR}" ] || [ ! -x "${CLANG_DIR}/bin/clang" ]; then
  echo "::error::Could not find AOSP clang under ${CLANG_ROOT}"
  exit 1
fi

export PATH="${CLANG_DIR}/bin:${PATH}"
GCC_BIN="${MANIFEST_DIR}/prebuilts/gcc/linux-x86/aarch64/aarch64-linux-android-4.9/bin"
if [ -d "${GCC_BIN}" ]; then
  export PATH="${GCC_BIN}:${PATH}"
fi

clang --version
aarch64-linux-gnu-gcc --version | head -n 1 || true
echo "::endgroup::"

echo "::group::Compile kernel (${KERNEL_DEFCONFIG})"
MAKE_ARGS=(
  -C "${KERNEL_SRC}"
  O="${KERNEL_OUT}"
  ARCH=arm64
  SUBARCH=arm64
  LLVM=1
  LLVM_IAS=1
  CC=clang
  LD=ld.lld
  AR=llvm-ar
  NM=llvm-nm
  OBJCOPY=llvm-objcopy
  OBJDUMP=llvm-objdump
  READELF=llvm-readelf
  STRIP=llvm-strip
  CROSS_COMPILE=aarch64-linux-gnu-
  CLANG_TRIPLE=aarch64-linux-gnu-
)

make "${MAKE_ARGS[@]}" "${KERNEL_DEFCONFIG}"
make -j"$(nproc)" "${MAKE_ARGS[@]}" Image.gz dtbs
echo "::endgroup::"

IMAGE_GZ="${KERNEL_OUT}/arch/arm64/boot/Image.gz"
DTB_PATH="$(find "${KERNEL_OUT}/arch/arm64/boot/dts" -type f -name 'mt6765.dtb' | head -n 1 || true)"

if [ ! -f "${IMAGE_GZ}" ]; then
  echo "::error::Kernel Image.gz not found at ${IMAGE_GZ}"
  exit 1
fi
if [ -z "${DTB_PATH}" ] || [ ! -f "${DTB_PATH}" ]; then
  echo "::error::Compiled mt6765.dtb not found under ${KERNEL_OUT}/arch/arm64/boot/dts"
  exit 1
fi

echo "::group::Install compiled kernel & DTB into device tree"
cp -f "${IMAGE_GZ}" "${DEVICE_DIR}/prebuilt/Image.gz"
cp -f "${DTB_PATH}" "${DEVICE_DIR}/prebuilt/DTB"
cp -f "${IMAGE_GZ}" "${ARTIFACT_DIR}/Image.gz"
cp -f "${DTB_PATH}" "${ARTIFACT_DIR}/DTB"
ls -lh "${DEVICE_DIR}/prebuilt/Image.gz" "${DEVICE_DIR}/prebuilt/DTB"
rm -rf "${WORK_DIR}"
echo "::endgroup::"
