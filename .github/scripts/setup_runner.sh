#!/usr/bin/env bash
set -euo pipefail

# Shared GitHub Actions runner setup for TWRP / OrangeFox + kernel-4.19 builds on Ubuntu 22.04.

SWAP_GB="${SWAP_GB:-12}"
BUILD_SUBDIR="${1:-android_build}"

ROOT_DEV="$(df -P / | awk 'NR==2 {print $1}')"
MNT_DEV="$(df -P /mnt | awk 'NR==2 {print $1}')"
MNT_AVAIL_KB="$(df -Pk /mnt | awk 'NR==2 {print $4}')"

if [ "${MNT_DEV}" != "${ROOT_DEV}" ] && [ "${MNT_AVAIL_KB}" -gt 40000000 ]; then
  MANIFEST_DIR="/mnt/${BUILD_SUBDIR}"
  SWAP_FILE="/swapfile"
else
  MANIFEST_DIR="/home/runner/${BUILD_SUBDIR}"
  SWAP_FILE="/swapfile"
fi

if [ -n "${GITHUB_ENV:-}" ]; then
  echo "MANIFEST_DIR=${MANIFEST_DIR}" >> "${GITHUB_ENV}"
fi

echo "::group::Configure swap (${SWAP_GB}G at ${SWAP_FILE}) and build dir (${MANIFEST_DIR})"
if ! swapon --show | grep -q "${SWAP_FILE}"; then
  if command -v fallocate >/dev/null 2>&1; then
    sudo fallocate -l "${SWAP_GB}G" "${SWAP_FILE}" || sudo dd if=/dev/zero of="${SWAP_FILE}" bs=1M count=$((SWAP_GB * 1024)) status=none
  else
    sudo dd if=/dev/zero of="${SWAP_FILE}" bs=1M count=$((SWAP_GB * 1024)) status=none
  fi
  sudo chmod 600 "${SWAP_FILE}"
  sudo mkswap "${SWAP_FILE}"
  sudo swapon "${SWAP_FILE}"
fi
sudo mkdir -p "${MANIFEST_DIR}"
sudo chown -R "$(id -u):$(id -g)" "${MANIFEST_DIR}"
free -h
df -h / /mnt || true
echo "::endgroup::"

echo "::group::Install build dependencies"
export DEBIAN_FRONTEND=noninteractive
sudo dpkg --add-architecture i386
sudo apt-get update -y
sudo apt-get install -y --no-install-recommends \
  bc \
  bison \
  build-essential \
  ca-certificates \
  ccache \
  cpio \
  curl \
  flex \
  fontconfig \
  g++-multilib \
  gcc-multilib \
  git \
  gnupg \
  gperf \
  imagemagick \
  kmod \
  lib32ncurses-dev \
  lib32z1-dev \
  libc6-dev-i386 \
  libelf-dev \
  libgl1-mesa-dev \
  liblz4-tool \
  libncurses-dev \
  libncurses5 \
  libncurses5:i386 \
  libreadline-dev \
  libssl-dev \
  libx11-dev \
  libxml2 \
  libxml2-utils \
  lzop \
  openjdk-11-jdk \
  patch \
  pngcrush \
  python-is-python3 \
  python2.7 \
  python3 \
  rsync \
  schedtool \
  squashfs-tools \
  unzip \
  x11proto-core-dev \
  xsltproc \
  xz-utils \
  zip \
  zlib1g-dev \
  zstd

if [ ! -e /usr/bin/python2 ] && [ -x /usr/bin/python2.7 ]; then
  sudo ln -sf /usr/bin/python2.7 /usr/bin/python2
fi

sudo mkdir -p /usr/local/bin
sudo curl -fsSL https://storage.googleapis.com/git-repo-downloads/repo -o /usr/local/bin/repo
sudo chmod a+rx /usr/local/bin/repo
echo "::endgroup::"

echo "::group::Configure git for repo"
git config --global user.name "${GIT_USER_NAME:-github-actions[bot]}"
git config --global user.email "${GIT_USER_EMAIL:-github-actions[bot]@users.noreply.github.com}"
git config --global color.ui false
echo "::endgroup::"
