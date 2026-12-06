# macOS on the HP Spectre x360 13-ae0xx — OpenCore EFI

OpenCore EFI for the **HP Spectre x360 13-ae0xx** (Intel i7-8550U, UHD 620).

> ⚠️ **Work in progress.** Boots the macOS installer from USB. See [Known issues](#known-issues) first.

---

## Hardware

| Component | Detail | Status |
|---|---|---|
| CPU | Intel Core i7-8550U (Kaby Lake R) | ✅ |
| iGPU | Intel UHD 620 — spoofed to Coffee Lake (`0x3EA50009` / `0x3E9B`) | ✅ |
| Display | 1080p, backlight + brightness keys | ✅ |
| Audio | Realtek ALC295 — `layout-id 22` + SimpleHDA | ✅ |
| Wi-Fi | Intel Dual Band Wireless-AC 8265 — AirportItlwm | ✅ |
| Bluetooth | Intel 8265 — IntelBluetoothFirmware + BlueToolFixup | ✅ |
| Touchpad | I²C — VoodooI2C + VoodooI2CHID | ✅ |
| Keyboard | VoodooPS2Controller | ✅ |
| Storage | Toshiba NVMe — NVMeFix | ✅ |
| Battery | SMCBatteryManager + ECEnabler | ✅ |
| USB | Mapped with USBToolBox (`UTBMap`) | ✅ |
| Sleep / wake | — | ⚠️ untested |

**SMBIOS:** `MacBookPro16,2` · **Firmware:** UEFI, Secure Boot **off** · **Boot menu:** `F9`

---

## 🚀 Quick start

Run **`1 - Setup (download macOS + make SMBIOS).bat`** on Windows. It will:

1. Download **macOS** straight from Apple (using `macrecovery.py` from OpenCorePkg)
2. Download **GenSMBIOS** and help you generate your own serial numbers

Then copy the `EFI` folder and `com.apple.recovery.boot` to a **FAT32 / GPT** USB stick, set **Secure Boot → Disabled** in BIOS, reboot and tap **F9**.

---

## 🔴 You MUST generate your own SMBIOS

The `config.plist` here ships with these fields **deliberately blank**:

```
PlatformInfo → Generic →
    SystemSerialNumber
    MLB
    SystemUUID
    ROM
```

**Never reuse someone else's serial.** If two machines share one, Apple can flag it and **both** lose iCloud and iMessage.

The setup script handles this, or do it manually with [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS):

1. Press `1` → install MacSerial
2. Press `3` → type `MacBookPro16,2`
3. Paste the Serial / Board Serial (MLB) / SmUUID into `config.plist` using [ProperTree](https://github.com/corpnewt/ProperTree)
4. Set `ROM` to any 6-byte hex, e.g. `112233445566`

---

## What's included

**Kexts** — Lilu · WhateverGreen · VirtualSMC (SMCProcessor, SMCSuperIO, SMCBatteryManager, SMCLightSensor) · AppleALC · SimpleHDA · AirportItlwm · itlwm · IntelBluetoothFirmware · IntelBTPatcher · BlueToolFixup · VoodooI2C · VoodooI2CHID · VoodooPS2Controller · NVMeFix · ECEnabler · BrightnessKeys · RestrictEvents · USBToolBox · UTBMap

**SSDTs** — `SSDT-ALSD` · `SSDT-SBUS` · `SSDT-EC` · `SSDT-MCHC` · `SSDT-PLUG` · `SSDT-PNLF` · `SSDT-USBX` · `SSDT-XOSI`

**Drivers** — `OpenRuntime.efi` · `HfsPlus.efi` · `apfs_aligned.efi` · `OpenCanopy.efi` · `ResetNvramEntry.efi`

### Wi-Fi: pick one

`AirportItlwm` and `itlwm` drive the same card and **must not both be enabled**.

| Kext | Wi-Fi menu | Notes |
|---|---|---|
| **AirportItlwm** | native macOS Wi-Fi menu | officially supports up to Sonoma |
| **itlwm** | needs the [HeliPort](https://github.com/OpenIntelWireless/HeliPort) app | works on newer macOS |

---

## Known issues

### ❌ Freezes at `EXITBS:START` when launched from the internal EFI partition

Booting OpenCore from a **USB stick** works and reaches the macOS installer. Booting the **byte-identical** `EFI` folder from the laptop's **internal** EFI partition freezes at:

```
#[EB|LOG:EXITBS:START]
```

The kernel loads fine (`BootKernelExtensions.kc … Ok(0)`) and then dies at the firmware hand-off.

**Already tested and ruled out:**

| Tested | Result |
|---|---|
| Byte-for-byte file comparison (USB vs internal) | identical |
| `DevirtualiseMmio` | no change |
| `RebuildAppleMemoryMap` + `SyncRuntimePermissions` | no change |
| `ProtectUefiServices` | no change |
| `ExitBootServicesDelay` (3 s) | no change |
| SMBIOS `MacBookPro15,2` vs `16,2` | no change |
| Launch via `EFI\BOOT\BOOTx64.efi` vs `OpenCore.efi` | no change |
| rEFInd chainload vs direct firmware boot entry | no change |

Looks like HP firmware state when booting from the internal NVMe. **Ideas and PRs very welcome.**

### ⚠️ Other

- Sleep / wake untested.
- `boot-args` is `-v` (verbose) for debugging — remove it once stable.

---

## Credits

- [Acidanthera](https://github.com/acidanthera) — OpenCore, Lilu, WhateverGreen, VirtualSMC, AppleALC, NVMeFix
- [OpenIntelWireless](https://github.com/OpenIntelWireless) — itlwm / AirportItlwm, IntelBluetoothFirmware, HeliPort
- [VoodooI2C](https://github.com/VoodooI2C/VoodooI2C) · [USBToolBox](https://github.com/USBToolBox) · [CorpNewt](https://github.com/corpnewt)
- [Dortania](https://dortania.github.io/OpenCore-Install-Guide/) — the OpenCore install guide

## Disclaimer

Provided as-is, no warranty. Hackintoshing can cause data loss — back up first.
Not affiliated with Apple or HP. **No Apple software is distributed in this repository**; the setup script downloads macOS from Apple directly.
