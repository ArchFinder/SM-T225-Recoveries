# Samsung Galaxy Tab A7 Lite LTE (`SM-T225` / `gta7lite`) — Multi-Recovery Builder

Recovery device tree and GitHub Actions CI pipelines for **Samsung Galaxy Tab A7 Lite LTE (`SM-T225` / `gta7lite`, MediaTek MT6765 / MT8768T)**, adapted from [`gta7lite/teamwin_device_samsung_gta7lite`](https://github.com/gta7lite/teamwin_device_samsung_gta7lite) and paired with the One UI 6 (`EYE4`-synced) kernel source [`gta7lite/android_kernel_samsung_mt6765`](https://github.com/gta7lite/android_kernel_samsung_mt6765).

## What’s Included
- **Unified `gta7lite` recovery device tree** for **TWRP (`twrp-12.1`)**, **OrangeFox R12 (`fox_12.1`)**, **PBRP (`android-12.1`)**, and **SHRP (`shrp-12.1`)**.
- **Automated kernel compilation (`build_kernel.sh`)** with shared GitHub Actions caching across all 4 recovery workflows, compiling `gta7lite_defconfig` (`Image.gz` + `mt6765.dtb`) from `gta7lite/android_kernel_samsung_mt6765` (`lineage-23.0` default). Falls back to `prebuilt/Image.gz` + `prebuilt/DTB` if `build_kernel` is toggled off.
- **OrangeFox R12 configuration (`fox_env.sh`)** tuned for `SM-T225` (`800x1340` display, `37 MB` recovery partition, LZMA ramdisk compression, Odin `.tar` + recovery `.zip` outputs).
- **Cleaned up `twrp.flags`** (fixed malformed duplicate `emmc`/`flags=` entries) and Samsung USB MTP IDs in `init.recovery.usb.rc`.

## How to Build on GitHub Actions
Open the **Actions** tab on GitHub and run any workflow via **Run workflow** (`publish_release` defaults to `true`):
- **Build TWRP (SM-T225 / gta7lite)** -> `.img`, Odin `.tar`, and `sha256sums.txt`.
- **Build OrangeFox R12 (SM-T225 / gta7lite)** -> `OrangeFox-*.zip`, `.img`, Odin `.tar`, and `sha256sums.txt`.
- **Build PBRP (SM-T225 / gta7lite)** -> `PBRP-*.zip`, `.img`, Odin `.tar`, and `sha256sums.txt`.
- **Build SHRP (SM-T225 / gta7lite)** -> `SHRP_*.zip`, `SHRP_AddonRescue_*.zip`, `.img`, Odin `.tar`, and `sha256sums.txt`.
- **stock fastbootd** -> patches a stock Samsung `recovery.img(.lz4)` or `vendor_boot.img(.lz4)` from URL (using the merged tools in [`stock-fastbootd/`](stock-fastbootd/)) to enable fastbootd, outputs `fastbootd-*.tar.md5`, raw `.img`, `vbmeta_disabled_R.tar`, and `sha256sums.txt`.
- **Publish Release from Run** -> promotes artifacts from an earlier Actions run into a GitHub Release without rebuilding.

## Flashing Notes (`SM-T225` / `T225XXSBEYE4`)
- **Unlocked bootloader** is required.
- When flashing a custom recovery `.tar` in **Odin (`AP` slot)** on Samsung devices with AVB, you must also flash a disabled `vbmeta` (or follow your `SM-T225` XDA guide) if `vbmeta` is still enforcing, and boot straight into recovery (`Volume Up + Power` while USB connected) on the first boot so stock Android doesn't overwrite recovery.
- If **OrangeFox** fails AVB partition size check (`38797312` bytes), re-run the workflow with **`drastic_size_reduction: true`**.
- **Test carefully:** Touch compatibility on `T225XXSBEYE4` depends on your exact panel hardware and firmware; keep a USB-OTG mouse handy for the first boot test.
