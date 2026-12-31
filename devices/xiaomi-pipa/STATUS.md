# Xiaomi Pad 6 (`xiaomi-pipa`): hardware status

Skeleton created 2026-12-31 from postmarketOS pmaports `main`
(device-xiaomi-pipa 11, linux-xiaomi-pipa 7.2.4, firmware-xiaomi-pipa 3).
**Not flashed on a tablet yet**: the column "On Cheip OS" is empty until the
first boot. "Upstream state" is the component table of the Nura / postmarketOS
device page for the close-to-mainline kernel.

| Component | Model | Upstream state | On Cheip OS | Notes |
|---|---|---|---|---|
| SoC | SM8250-AC (Snapdragon 870) | Works | — | 1x3.2 + 3x2.42 + 4x1.8 GHz, Adreno 650 |
| Display | Novatek NT36532, 2880x1800 144Hz IPS, DSC | Works | — | two variants: CSOT (`m82_42_02_0b`) and Tianma (`m82_36_02_0a`); wrong variant = no touch |
| Touch | Novatek NT36532 (the same TDDI) | Works | — | NT36523 driver + panel follower (kernel/0003, 0006) |
| Stylus | Xiaomi Smart Pen (2nd gen) | Works | — | |
| GPU | Adreno 650 | Works | — | a650_zap.mbn from firmware-xiaomi-pipa-adreno |
| Backlight | Kinetic KTZ8866 | Works | — | upstream DTS already has it |
| UFS 3.1 | SK Hynix | Works | — | rootfs lives in `userdata` (4096-byte sectors) |
| Buttons | Power, Volume Up/Down | Works | — | |
| USB networking | dwc3 peripheral + SSH 172.16.42.1 | Works | — | the way in for logs |
| USB OTG / Type-C | PM8150B Type-C | Works | — | |
| Battery / fuel gauge | TI BQ27Z561 / PM8150B FG | Works | — | |
| Charger | PM8150B + BQ2597x, 5 V limit (kernel/0017, 0018) | Works | — | wireless charging driver also present (kernel/0016) |
| Wi-Fi | QCA6390 | Works | — | linux-firmware-qca |
| Bluetooth | QCA6390 | Works | — | |
| Audio | Awinic AW88261 (4 speakers), tertiary TDM (kernel/0008, 0010, 0011, 0012) | Works | — | microphone does NOT work yet upstream |
| Sensors | Accelerometer + ambient light via Hexagon DSP, hall GPIO110 | Partial | — | restart `hexagonrpcd-sdsp` when the DSP stops; udev rule `81-libssc-xiaomi-pipa.rules` |
| Camera | rear OV13B10 (kernel/0007), front + ultra-wide missing | Partial | — | rear only, poor quality; front (Hi-846) and secondary (IMX563) not supported |
| Camera flash | PM8150L | Works | — | |
| Keyboard case | Nanosic 803 (kernel/0013) | Works | — | optional accessory |
| HDMI / DP | USB-C DP alt mode | Partial | — | unplug the monitor's power before connecting |
| FDE | unl0kr | Works | — | |
| NFC | only in the keyboard case | Broken | — | |
| Modem | none (tablet has no cellular radio) | n/a | — | skip the modem bring-up step |
| Suspend | s2idle / deep | Untested here | — | verify after first boot |

## Bring-up order for Cheip OS

1. Boot to shell over USB networking (`ssh user@172.16.42.1`), grab `log.txt`
2. Check the panel variant in the DTB the bootloader loaded
3. GPU / shell rendering (msm + Adreno 650)
4. Touch + stylus
5. Wi-Fi, Bluetooth (firmware from `firmware-xiaomi-pipa`)
6. Audio (UCM `Xiaomi/pipa` is in the device package)
7. Sensors (hexagonrpcd-sdsp)
8. Suspend (deep / s2idle) and RTC wake
9. Camera (rear OV13B10 only)

## Firmware

`firmware-xiaomi-pipa` downloads the prebuilt tarball from
<https://github.com/pipa-mainline/xiaomi-pipa-firmware> (commit
`842d35beffeda8c6d1b0e611b335543bf0e6b41e`) and splits it into subpackages:
adreno (`a650_zap.mbn`), adsp (`adsp.mbn`, `adspr.jsn`, `adspua.jsn`), awinic
(`aw88230_2113_pipa.bin`), cdsp, hexagonfs (`/usr/share/qcom/sm8250/Xiaomi/pipa`),
novatek (`nt36532_csot.bin`, `nt36532_tianma.bin`), nuvolta (`rx1665.bin`),
slpi, venus. Nothing here is vendor-extracted by us.
