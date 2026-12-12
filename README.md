# Samsung Galaxy Tab A7 Lite LTE (`SM-T225` / `gta7lite`) — TWRP & OrangeFox R12 Builder

Recovery device tree and GitHub Actions CI pipelines for **Samsung Galaxy Tab A7 Lite LTE (`SM-T225` / `gta7lite`, MediaTek MT6765 / MT8768T)**, adapted from [`gta7lite/teamwin_device_samsung_gta7lite`](https://github.com/gta7lite/teamwin_device_samsung_gta7lite) and paired with the One UI 6 (`EYE4`-synced) kernel source [`gta7lite/android_kernel_samsung_mt6765`](https://github.com/gta7lite/android_kernel_samsung_mt6765).

## What’s Included
- **Unified `gta7lite` recovery device tree** for **TWRP (`twrp-12.1`)** and **OrangeFox R12 (`fox_12.1`)**.
- **Automated kernel compilation (`build_kernel.sh`)** compiling `gta7lite_defconfig` (`Image.gz` + `mt6765.dtb`) from `gta7lite/android_kernel_samsung_mt6765` (`lineage-23.0` default, which includes the May 2025 `EYE4` sync and built-in touchscreen drivers). Falls back to `prebuilt/Image.gz` + `prebuilt/DTB` if `build_kernel` is toggled off.
- **OrangeFox R12 configuration (`fox_env.sh`)** tuned for `SM-T225` (`800x1340` display, `37 MB` recovery partition, LZMA ramdisk compression, Odin `.tar` + recovery `.zip` outputs).
- **Cleaned up `twrp.flags`** (fixed malformed duplicate `emmc`/`flags=` entries) and Samsung USB MTP IDs in `init.recovery.usb.rc`.

## How to Build on GitHub Actions
1. Create a new repository on GitHub (e.g. `android_device_samsung_gta7lite`).
2. Push this directory to GitHub:
   ```bash
   git init
   git add .
   git commit -m "Initial SM-T225 TWRP + OrangeFox R12 builder"
   git branch -M main
   git remote add origin https://github.com/<your-username>/<your-repo>.git
   git push -u origin main
   ```
3. Open the **Actions** tab on GitHub and run either workflow via **Run workflow**:
   - **Build TWRP (SM-T225 / gta7lite)** -> produces `TWRP-gta7lite-SM-T225.img`, `TWRP-gta7lite-SM-T225.tar` (Odin), and `sha256sums.txt`.
   - **Build OrangeFox R12 (SM-T225 / gta7lite)** -> produces `OrangeFox-*.zip`, `OrangeFox-*.img`, `OrangeFox-*.tar` (Odin), and `sha256sums.txt`.
   - Optional: toggle **`publish_release`** to automatically attach the output files to a GitHub Release.

## Flashing Notes (`SM-T225` / `T225XXSBEYE4`)
- **Unlocked bootloader** is required.
- When flashing a custom recovery `.tar` in **Odin (`AP` slot)** on Samsung devices with AVB, you must also flash a disabled `vbmeta` (or follow your `SM-T225` XDA guide) if `vbmeta` is still enforcing, and boot straight into recovery (`Volume Up + Power` while USB connected) on the first boot so stock Android doesn't overwrite recovery.
- If **OrangeFox** fails AVB partition size check (`38797312` bytes), re-run the workflow with **`drastic_size_reduction: true`**.
- **Test carefully:** Touch compatibility on `T225XXSBEYE4` depends on your exact panel hardware and firmware; keep a USB-OTG mouse handy for the first boot test.
