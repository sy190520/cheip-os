# Xiaomi Pad 6 (`xiaomi-pipa`)

11 inch tablet, Snapdragon 870 (SM8250-AC), Adreno 650, 2880x1800 144Hz IPS LCD,
6/8 GB RAM, 128/256 GB UFS, no cellular modem. Model 23043RP34C/G/I.

Status: **port** (skeleton, not flashed on a tablet yet, 2026-12-31).

| | |
|---|---|
| What the community kernel supports | USB networking, UFS, GPU, backlight, battery, charging (incl. 5 V limit), Wi-Fi, Bluetooth, audio (4 speakers), touch + stylus, screen, accelerometer, ambient light, hall, camera flash |
| Partial | Camera (rear only, poor quality), accelerometer / ambient light (via Hexagon DSP, restart `hexagonrpcd-sdsp` when it stops) |
| Not working | Microphone, NFC (keyboard case only), deep sleep is untested |
| Not built yet on Cheip OS | Everything: first boot is still to be done. `works` / `missing` in `device.json` come from the Nura / postmarketOS component table |

The device has **two panel variants** (CSOT and Tianma). The panel and touch
DTB differs; flashing the wrong one leaves the touchscreen dead. Read the
variant in Android before flashing:

```sh
adb shell grep -o 'msm_drm[^ ]*' /proc/cmdline
# CSOT:   qcom,mdss_dsi_m82_42_02_0b_dual_dphy_video
# Tianma: qcom,mdss_dsi_m82_36_02_0a_dual_dphy_video
```

This is not lk2nd: pipa uses **U-Boot** as second bootloader. U-Boot goes to
`boot_a`, Cheip OS to `userdata`.

## Rules (a mistake here bricks the tablet)

1. **Never run `pmbootstrap flasher flash_kernel`.** It overwrites U-Boot and
   the tablet does not boot any more.
2. **Do not update to HyperOS.** Unlocking is only practical on MIUI 14.
3. **Bind the Xiaomi account once.** Repeating the Mi Unlock binding resets
   the 168 hour countdown.

Brick recovery (needs the GPT backups from the stock fastboot ROM):

```sh
fastboot flash partition:1 gpt_both1.bin
fastboot flash partition:2 gpt_both2.bin
fastboot flash partition:3 gpt_both3.bin
fastboot flash partition:4 gpt_both4.bin
fastboot flash partition:5 gpt_both5.bin
fastboot reboot
```

## Install (by hand)

Android is replaced. Steps in [`install.json`](install.json). The short form:

1. `fastboot --set-active=a`
2. `fastboot erase dtbo_a`
3. `fastboot flash boot_a u-boot-xiaomi-pipa.img` (built from the U-Boot
   recipe on the Nura device page: `qcom-phone.env` preboot maps the userdata
   subpartitions with blkmap, `CONFIG_BLKMAP`, `CONFIG_DEFAULT_DEVICE_TREE="qcom/sm8250-xiaomi-pipa"`)
4. `img2simg xiaomi-pipa.img xiaomi-pipa.simg` and
   `fastboot flash userdata xiaomi-pipa.simg`
5. `fastboot reboot`

Before all that, plain Nura / postmarketOS should be tried first (same boot
chain, no Cheip OS code involved): `pmbootstrap init` (channel edge, vendor
xiaomi, codename pipa, pick the panel variant), `pmbootstrap install`, flash.
Done when GNOME comes up and `ssh user@172.16.42.1` works.

## What is here

| Path | What it is |
|---|---|
| `kernel/` | 15 patches on top of Linux 7.2.4: the sm8250-xiaomi-pipa device tree (0001), fuel gauge, NT36523 touchscreen, DSI sync-on-DSI0 + DSC slice, NT36532 panel, OV13B10, tertiary TDM, AW88261 amp, q6afe vote fixes, Nanosic 803 keyboard, nuvolta RX1665 charger, 5 V charge limit, PM8150B float voltage |
| `pmaports/linux-xiaomi-pipa` | kernel package: APKBUILD (Linux 7.2.4, Clang/LLVM=1) and full config; `build.sh` copies `kernel/*.patch` into it |
| `pmaports/device-xiaomi-pipa` | device package: `deviceinfo` (both DTB names `qcom/sm8250-xiaomi-pipa-csot` / `-tianma`), UCM (`HiFi.conf`, `pipa.conf`), udev rule for libssc sensors, libinput quirks, initramfs modules |
| `pmaports/firmware-xiaomi-pipa` | firmware package: pulls the prebuilt `pipa-mainline/xiaomi-pipa-firmware` tarball, splits it into adreno / adsp / awinic / cdsp / hexagonfs / novatek / nuvolta / slpi / venus |
| `build.sh` | copies the three packages into pmaports, drops the patches into the kernel package, checksums and builds them |
| `tools/collect-dump.sh` | read-only adb script: pulls `boot_a/boot_b/dtbo_a/dtbo_b/vbmeta_a/vbmeta_b/super` into `../pipa-dump/` and prints the panel variant |

All three packages are copied unchanged from postmarketOS pmaports `main`
(device-xiaomi-pipa 11, linux-xiaomi-pipa 7.2.4, firmware-xiaomi-pipa 3) and
their `sha512sums` match upstream; `build.sh` runs `pmbootstrap checksum`
again after copying.

## Build in the cloud (no local toolchain)

In the fork `sy190520/cheip-os` (Actions enabled):

1. **U-Boot for xiaomi-pipa** (branch `main`) -> Run workflow. Builds
   upstream U-Boot with the qcom-phone config (blkmap preboot, `qcom/sm8250-xiaomi-pipa`),
   packs it with `mkbootimg` and uploads the artifact `u-boot-xiaomi-pipa`
   (`u-boot-xiaomi-pipa.img` + `.sha256`). That workflow lives only in the fork.
2. **Port images** -> Run workflow -> branch **`pipa-build`**, devices:
   `xiaomi-pipa`. `pipa-build` is `xiaomi-pipa` plus one fork-only workflow tweak
   (no `boot.img` for UEFI / systemd-boot devices; only `xiaomi-pipa.img.xz` is
   uploaded, to the fork's `ports` release).
3. Flash: `u-boot-xiaomi-pipa.img` to `boot_a`, `xiaomi-pipa.img` (sparse) to
   `userdata`.

`build.sh` picks the kernel variant `csot` by default; set `PIPA_PANEL=tianma`
in a hand build when the tablet has the Tianma panel. In CI the variant is
fixed at build time, so a Tianma pad needs a job with that variable set.

## Notes

- No vendor files are in git. Firmware comes from the community repo
  `pipa-mainline/xiaomi-pipa-firmware` (extracted from the tablet's own
  partitions by its maintainers).
- `fastboot boot` does not work on this bootloader; everything is flashed.
- The upstream `sm8250-xiaomi-pipa.dts` in torvalds/linux only covers USB
  networking and UFS; the real tablet needs the close-to-mainline patches
  above. Upstreaming status: see the Nura wiki.
- The community kernel keeps moving (`pipa-mainline/linux`); we track the
  pmaports `linux-xiaomi-pipa` package, currently 7.2.4.

## Links

- Nura device page: https://wiki.nura.eco/wiki/Xiaomi_Pad_6_(xiaomi-pipa)
- postmarketOS wiki: https://wiki.postmarketos.org/wiki/Xiaomi_Pad_6_(xiaomi-pipa)
- Firmware repo: https://github.com/pipa-mainline/xiaomi-pipa-firmware
- Community kernel: https://github.com/pipa-mainline/linux
- pmaports packages: https://gitlab.postmarketos.org/postmarketOS/pmaports/-/tree/main/device/testing/device-xiaomi-pipa
- Upstream DTS: https://github.com/torvalds/linux/blob/master/arch/arm64/boot/dts/qcom/sm8250-xiaomi-pipa.dts
