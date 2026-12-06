# macOS on the HP Spectre x360 13-ae0xx — OpenCore EFI

OpenCore EFI for the **HP Spectre x360 13-ae0xx** (Intel i7-8550U, UHD 620).

> ⚠️ **Work in progress.** Boots the macOS installer from USB. See [Known issues](#known-issues) before using.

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

**SMBIOS:** `MacBookPro16,2`  ·  **Firmware:** UEFI, Secure Boot **off**  ·  **Boot menu:** `F9`

---

## 🔴 Before you boot: generate your own SMBIOS

The `config.plist` here ships with **blank** SMBIOS values. You **must** fill in your own:

```
PlatformInfo → Generic →
    SystemSerialNumber
    MLB
    SystemUUID
    ROM
```

**Never reuse someone else's serial.** If two machines share one, Apple can flag it and **both** lose iCloud and iMessage.

Generate yours with [**GenSMBIOS**](https://github.com/corpnewt/GenSMBIOS):

1. Run `GenSMBIOS.bat`
2. Press `1` → install MacSerial
3. Press `3` → type `MacBookPro16,2`
4. Copy the Serial, Board Serial (MLB) and SmUUID into `config.plist` with [ProperTree](https://github.com/corpnewt/ProperTree)
5. Set `ROM` to any 6-byte hex value (e.g. `112233445566`)

---

## Installation

1. **Download macOS yourself** — this repo does **not** include Apple software.
   Use [`macrecovery.py`](https://github.com/acidanthera/OpenCorePkg/tree/master/Utilities/macrecovery) from OpenCorePkg.
2. Format a USB stick as **FAT32 / GPT**.
3. Copy the `EFI` folder to the **root** of the stick, alongside `com.apple.recovery.boot`.
4. Fill in your SMBIOS (above).
5. BIOS: **Secure Boot → Disabled**.
6. Reboot, tap **F9**, pick the USB.

---

## What's included

**Kexts** — Lilu · WhateverGreen · VirtualSMC (SMCProcessor, SMCSuperIO, SMCBatteryManager, SMCLightSensor) · AppleALC · SimpleHDA · AirportItlwm · IntelBluetoothFirmware · IntelBTPatcher · BlueToolFixup · VoodooI2C · VoodooI2CHID · VoodooPS2Controller · NVMeFix · ECEnabler · BrightnessKeys · RestrictEvents · USBToolBox · UTBMap

**SSDTs** — `SSDT-ALSD` · `SSDT-SBUS` · `SSDT-EC` · `SSDT-MCHC` · `SSDT-PLUG` · `SSDT-PNLF` · `SSDT-USBX` · `SSDT-XOSI`

**Drivers** — `OpenRuntime.efi` · `HfsPlus.efi` · `apfs_aligned.efi` · `OpenCanopy.efi` · `ResetNvramEntry.efi`

---

## Known issues

### ❌ Freezes at `EXITBS:START` when booted from the internal EFI partition

Booting OpenCore from a **USB** stick works and reaches the macOS installer. Booting the **byte-identical** `EFI` folder from the laptop's internal EFI partition freezes at:

```
#[EB|LOG:EXITBS:START]
```

The kernel loads fine (`BootKernelExtensions.kc … Ok(0)`) and dies at the firmware hand-off.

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
| rEFInd chainload vs direct firmware entry | no change |

Appears to be HP firmware state when booting from the internal NVMe. **Ideas and PRs very welcome.**

### ⚠️ Other

- Sleep / wake untested.
- `boot-args` include `-v debug=0x100 keepsyms=1` for debugging — remove `-v` once it's stable.

---

## Credits

- [Acidanthera](https://github.com/acidanthera) — OpenCore, Lilu, WhateverGreen, VirtualSMC, AppleALC, NVMeFix
- [OpenIntelWireless](https://github.com/OpenIntelWireless) — AirportItlwm, IntelBluetoothFirmware
- [VoodooI2C](https://github.com/VoodooI2C/VoodooI2C) · [USBToolBox](https://github.com/USBToolBox) · [CorpNewt](https://github.com/corpnewt) — GenSMBIOS, ProperTree
- [Dortania](https://dortania.github.io/OpenCore-Install-Guide/) — the install guide

## Disclaimer

Provided as-is, no warranty. Hackintoshing can cause data loss — back up first. Not affiliated with Apple or HP. **No Apple software is distributed in this repository.**
