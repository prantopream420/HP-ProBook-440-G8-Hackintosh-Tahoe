# HP ProBook 440 G8 (11th Gen Intel) — macOS 26 Tahoe Hackintosh

OpenCore 1.0.9 EFI, custom ACPI SSDTs, and Windows USB preparation scripts for running **macOS 26 Tahoe** on the **HP ProBook 440 G8** using **[WhateverXe](https://github.com/b00t0x/WhateverXe)** + **[AMFIAnchor](https://github.com/b00t0x/AMFIAnchor)**.

---

## Hardware Specifications

| Component | Details | Support / Kext |
| --- | --- | --- |
| **Laptop** | HP ProBook 440 G8 Notebook PC (BIOS `T87 Ver. 01.25.01`) | OpenCore 1.0.9 (`MacBookPro16,2`) |
| **CPU** | Intel Core i5-1135G7 (Tiger Lake-UP3, 4C/8T) | `SSDT-PLUG`, `SMCProcessor` |
| **iGPU** | Intel Iris Xe Graphics (`8086:9A49`, 1920x1080 eDP `AUO818B`) | `WhateverXe.kext` 0.8.7 + `WhateverXe-Graphics` 0.4.6 |
| **Audio** | Realtek ALC236 (`10EC:0236`) | `AppleALC.kext` (`layout-id = 55`) + `SimpleHDA.kext` |
| **Wi-Fi** | Intel Wi-Fi 6 AX201 (`8086:A0F0`) | `ForbiddenItlwm.kext` + `BTLEAdvFixup.kext` |
| **Ethernet** | Realtek PCIe GbE (`10EC:8168`) | `RealtekRTL8111.kext` |
| **Bluetooth** | Intel Wireless Bluetooth (`8087:0026`) | `IntelBluetoothFirmware.kext` + `BlueToolFixup.kext` |
| **Trackpad / KB** | ELAN I2C Touchpad (`ELAN0733`) + PS/2 (`HPQ8002`) | `VoodooI2C.kext` + `VoodooI2CHID.kext` + `VoodooPS2Controller.kext` |
| **NVMe SSD** | Samsung MZVLQ512HALU-000H1 (`144D:A809`) | `NVMeFix.kext` + `SetApfsTrimTimeout = 0` |
| **SD Card Reader** | Realtek PCIe CardReader (`10EC:522A`) | `Sinetek-rtsx.kext` |
| **Fingerprint** | ELAN WBF Fingerprint Sensor (`04F3:0C5E`) | Unsupported (no Apple T2 chip) |

---

## Required Downloads & References

- **macOS 26 Tahoe Installer (`InstallAssistant.pkg`):** Download via **[gibMacOS](https://gibmacos.com/)** (or `corpnewt/gibMacOS` — tested with `26.7.3 macOS Tahoe (25G342)`).
- **Intel Xe Graphics Driver:** [b00t0x/WhateverXe](https://github.com/b00t0x/WhateverXe) (`0.8.7`) & [b00t0x/WhateverXe-Graphics](https://github.com/b00t0x/WhateverXe-Graphics) (`v0.4.6` post-install `.pkg`).
- **AMFI Trust Anchor:** [b00t0x/AMFIAnchor](https://github.com/b00t0x/AMFIAnchor) (`0.1.2` + `AMFIAnchorInjector.kext`).
- **Offline USB Installer Script:** [corpnewt/UnPlugged](https://github.com/corpnewt/UnPlugged) (included in `Scripts/UnPlugged.command`).
- **Base EFI Generator:** [lzhoang2801/OpCore-Simplify](https://github.com/lzhoang2801/OpCore-Simplify).
- **Bootloader & Recovery:** [acidanthera/OpenCorePkg](https://github.com/acidanthera/OpenCorePkg) (`1.0.9` + `macrecovery.py`).

---

## Key EFI & `config.plist` Details

- **Kext Load Order:** `Lilu.kext` → `AMFIAnchor.kext` (`MinKernel: 20.0.0`, `MaxKernel: 25.99.99`) → `AMFIAnchorInjector.kext` (`MinKernel: 20.0.0`, `MaxKernel: 25.99.99`) → remaining kexts including `WhateverXe.kext`. `AMFIPass.kext` and `WhateverGreen.kext` are **not** used.
- **Boot Args:** `-v debug=0x100 keepsyms=1 -allow3d -disablegfxfirmware -btleadv -vi2c-force-polling`
- **SIP / NVRAM:** `csr-active-config = 03080000` (`0x803`)
- **DVMT:** Assumes BIOS **DVMT Pre-Allocated** is already ≥ 96 MB (no `-igfxdvmt` or `framebuffer-stolenmem` patch applied).
- **SMBIOS:** `MacBookPro16,2` with `SecureBootModel = Disabled`.
  > **Important:** Serial numbers (`SystemSerialNumber`, `MLB`, `SystemUUID`, `ROM`) in this repository's `EFI/OC/config.plist` are placeholders. Generate your own unique `MacBookPro16,2` SMBIOS values with [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS) before signing into Apple ID / iServices.

---

## BIOS Settings (HP ProBook 440 G8)

Press **F10** at boot to enter BIOS Setup:

### Disable / Change
- **Secure Boot:** `Disabled`
- **Fast Boot:** `Disabled`
- **Intel VMD / RAID (Storage):** Keep NVMe in **AHCI / Non-RAID** mode
- **Wake on LAN / Wake on USB:** `Disabled`
- **Network (PXE) Boot:** `Disabled`

### Keep / Enable
- **UEFI Boot Mode (Native, no CSM):** `Enabled`
- **Virtualization Technology (VT-x / VT-d):** `Enabled` (`DisableIoMapper = True` is set in `config.plist`)
- **USB Legacy / USB Ports:** `Enabled`
- **DVMT Pre-Allocated:** Keep ≥ 96 MB

---

## Preparing the Bootable USB on Windows

1. Download **macOS 26 Tahoe** (`InstallAssistant.pkg`) using **[https://gibmacos.com/](https://gibmacos.com/)**.
2. Download the Tahoe recovery image (`BaseSystem.dmg` + `BaseSystem.chunklist`) using OpenCore's `macrecovery.py`:
   ```sh
   python macrecovery.py -b Mac-E1008331FDC96864 -m 00000000000000000 -os latest download
   ```
3. Format your 16+ GB USB drive as **GPT** with two partitions:
   - **Partition 1 (`OPENCORE`):** ~2 GB **FAT32** containing:
     - `EFI/` (from this repository, with your generated SMBIOS)
     - `com.apple.recovery.boot/` (`BaseSystem.dmg` + `BaseSystem.chunklist`)
   - **Partition 2 (`UnPlugged`):** Remaining space as **exFAT** (allocation unit size ≤ 1024 KB, e.g. 512 KB) containing:
     - `InstallAssistant.pkg`
     - `BaseSystem.dmg` + `BaseSystem.chunklist`
     - `Scripts/UnPlugged.command`
     - `WhateverXe-Graphics-0.4.6.pkg` (for post-install)
   - *(On Windows, you can adapt `Scripts/Prepare-USB.bat` & `Scripts/Prepare-USB.ps1` to automate partitioning and copying.)*

---

## Installing macOS 26 Tahoe

1. Boot the laptop and press **F9** (HP Boot Menu), then choose your USB drive (`OPENCORE`).
2. In OpenCore, select **macOS Recovery / BaseSystem**.
   - *Tip:* If the internal eDP screen goes dark during boot handoff, add `-wex-tgl-edp-keep` to `boot-args`.
3. Open **Disk Utility** → **View → Show All Devices** → format your target partition/drive as **APFS (GUID Partition Map)**, then quit Disk Utility.
4. Open **Utilities → Terminal** and mount the `UnPlugged` exFAT partition (Tahoe Recovery does not auto-mount exFAT):
   ```sh
   diskutil list physical
   mkdir /Volumes/UnPlugged
   /sbin/mount_exfat /dev/diskXsY /Volumes/UnPlugged
   cd /Volumes/UnPlugged
   bash UnPlugged.command
   ```
   *(Replace `diskXsY` with your `UnPlugged` exFAT partition identifier from `diskutil list physical`.)*
5. Follow `UnPlugged.command` prompts to extract/launch the Tahoe installer onto your APFS volume. Keep Terminal open while the installer runs.
6. After each reboot, boot from OpenCore and select **macOS Installer** (then your **macOS** volume) until setup finishes.

---

## Post-Install

1. Boot into macOS 26 Tahoe and install **`WhateverXe-Graphics-0.4.6.pkg`** from [b00t0x/WhateverXe-Graphics](https://github.com/b00t0x/WhateverXe-Graphics/releases), then **reboot** for Metal & hardware graphics acceleration.
2. Verify `AMFIAnchor` in Terminal:
   ```sh
   ioreg -r -c AMFIAnchor -l
   ```
   Confirm `InstallStatus` is `1`.
3. Copy `EFI/` onto your internal NVMe's EFI System Partition (ESP) so you can boot without the USB drive.
4. Optionally map your USB ports with [USBToolBox](https://github.com/USBToolBox/tool) (`UTBMap.kext` replacing `UTBDefault.kext`).
