# HP ProBook 440 G8 (11th Gen Intel) — macOS 26 Tahoe Hackintosh

OpenCore 1.0.9 EFI, custom ACPI SSDTs, and Windows USB preparation scripts for running **macOS 26 Tahoe** on the **HP ProBook 440 G8** using **[WhateverXe](https://github.com/b00t0x/WhateverXe)** + **[AMFIAnchor](https://github.com/b00t0x/AMFIAnchor)**.

---

## Hardware Specifications

| Component | Details | Support / Kext |
| --- | --- | --- |
| **Laptop** | HP ProBook 440 G8 Notebook PC (BIOS `T87 Ver. 01.25.01`) | OpenCore 1.0.9 (`MacBookPro16,2`) |
| **CPU** | Intel Core i5-1135G7 (Tiger Lake-UP3, 4C/8T) | `SSDT-PLUG`, `SMCProcessor` |
| **iGPU** | Intel Iris Xe Graphics (`8086:9A49`, 1920x1080 eDP `AUO818B`) | `WhateverXe.kext` 0.8.7 + `WhateverXe-Graphics` 0.4.6 |
| **Audio** | Realtek ALC236 (`10EC:0236`) | `AppleALC.kext` (`layout-id = 55`) + `SimpleHDA.kext` (`1.0.3`, enabled) |
| **Wi-Fi** | Intel Wi-Fi 6 AX201 (`8086:A0F0`) | `AirportItlwm.kext` (`v2.4.0-alpha`, enabled) |
| **Ethernet** | Realtek PCIe GbE (`10EC:8168`) | `RealtekRTL8111.kext` |
| **Bluetooth** | Intel Wireless Bluetooth (`8087:0026`) | `IntelBluetoothFirmware.kext` (`2.5.4`) + `IntelBTPatcher.kext` (`2.5.4`) + `BlueToolFixup.kext` (`2.7.3`) |
| **Trackpad / KB** | ELAN I2C Touchpad (`ELAN0733`) + PS/2 (`HPQ8002`) | `VoodooI2C.kext` + `VoodooI2CHID.kext` + `VoodooPS2Controller.kext` |
| **NVMe SSD** | Samsung MZVLQ512HALU-000H1 (`144D:A809`) | `NVMeFix.kext` + `SetApfsTrimTimeout = 0` |
| **SD Card Reader** | Realtek PCIe CardReader (`10EC:522A`) | `Sinetek-rtsx.kext` |
| **Fingerprint** | ELAN WBF Fingerprint Sensor (`04F3:0C5E`) | Unsupported (no Apple T2 chip) |

---

## Required Downloads & References

- **macOS 26 Tahoe Installer (`InstallAssistant.pkg`):** Download via **[gibMacOS](https://gibmacos.com/)** (or `corpnewt/gibMacOS` — tested with `26.7.3 macOS Tahoe (25G342)`).
- **Intel Xe Graphics Driver:** [b00t0x/WhateverXe](https://github.com/b00t0x/WhateverXe) (`0.8.7`) & [b00t0x/WhateverXe-Graphics](https://github.com/b00t0x/WhateverXe-Graphics) (`v0.4.6` post-install `.pkg`).
- **AMFI Trust Anchor:** [b00t0x/AMFIAnchor](https://github.com/b00t0x/AMFIAnchor) (`0.1.2` + `AMFIAnchorInjector.kext`).
- **Intel Wi-Fi (macOS 26 Tahoe):** [laobamac/itlwm (`v2.4.0-alpha`)](https://github.com/laobamac/itlwm/releases/tag/v2.4.0-alpha) (`AirportItlwm.kext`).
- **Onboard Audio (macOS 26 Tahoe):** [laobamac/SimpleHDA (`v1.0.3`)](https://github.com/laobamac/SimpleHDA/releases) (`SimpleHDA.kext` + optional `SimpleHDA-HAL-1.0.3.pkg`).
- **Intel Bluetooth (macOS 26 Tahoe):** [lshbluesky/IntelBluetoothFirmware (`v2.5.4`)](https://github.com/lshbluesky/IntelBluetoothFirmware/releases/tag/v2.5.4) (`IntelBluetoothFirmware.kext` + `IntelBTPatcher.kext`) + `BlueToolFixup.kext` (`2.7.3`).
- **Offline USB Installer Script:** [corpnewt/UnPlugged](https://github.com/corpnewt/UnPlugged) (included in `Scripts/UnPlugged.command`).
- **Base EFI Generator:** [lzhoang2801/OpCore-Simplify](https://github.com/lzhoang2801/OpCore-Simplify).
- **Bootloader & Recovery:** [acidanthera/OpenCorePkg](https://github.com/acidanthera/OpenCorePkg) (`1.0.9` + `macrecovery.py`).

---

## Key EFI & `config.plist` Details

- **Kext Load Order:** `Lilu.kext` → `AMFIAnchor.kext` (`MinKernel: 20.0.0`, `MaxKernel: 25.99.99`) → `AMFIAnchorInjector.kext` (`MinKernel: 20.0.0`, `MaxKernel: 25.99.99`) → `AppleALC.kext` → `AirportItlwm.kext` (`MinKernel: 25.0.0`) → `SimpleHDA.kext` (`MinKernel: 25.0.0`) → remaining kexts including `WhateverXe.kext`. `AMFIPass.kext` and `WhateverGreen.kext` are **not** used.
- **Audio Stack (`macOS 26 Tahoe`):** Because macOS 26 removed `AppleHDA.kext` from `/System/Library/Extensions`, `SimpleHDA.kext` (`1.0.3`, `Enabled = True`, `MinKernel = 25.0.0`) is required alongside `Kernel → Quirks → DisableLinkeditJettison = True` and `DeviceProperties → PciRoot(0x0)/Pci(0x1f,0x3) → layout-id = 55` (`0x37`) so `AppleALC.kext` can bind to `HDEF@1F,3` (`pci8086,a0c8`).
- **Wi-Fi (`macOS 26 Tahoe`):** `ForbiddenItlwm.kext` was replaced by `AirportItlwm.kext` (`2.4.0`, `MinKernel = 25.0.0`, `Enabled = True`) for native macOS Wi-Fi support.
- **Bluetooth (`macOS 26 Tahoe`):** `IntelBluetoothFirmware.kext` (`2.5.4`) → `IntelBTPatcher.kext` (`2.5.4`, `MinKernel = 21.0.0`) → `BlueToolFixup.kext` (`2.7.3`, `MinKernel = 21.0.0`) are loaded in order, with NVRAM `bluetoothExternalDongleFailed = 00` and `bluetoothInternalControllerInfo = 0000000000000000000000000000`. (`BTLEAdvFixup.kext` and `IntelBluetoothInjector.kext` are not used.)
- **Boot Args:** `-v -lilubetaall debug=0x100 keepsyms=1 -allow3d -disablegfxfirmware -wex-tgl-edp-keep -btleadv -vi2c-force-polling rtcfx_exclude=80-AB`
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

1. **Enable GPU Acceleration:** Boot into macOS 26 Tahoe and install **`WhateverXe-Graphics-0.4.6.pkg`** from [b00t0x/WhateverXe-Graphics](https://github.com/b00t0x/WhateverXe-Graphics/releases), then **reboot** for Metal & hardware graphics acceleration (`-wex-tgl-edp-keep` is already in `boot-args` to keep the internal eDP display active).
2. **Verify `AMFIAnchor` in Terminal:**
   ```sh
   ioreg -r -c AMFIAnchor -l
   ```
   Confirm `InstallStatus` is `1`.
3. **Wi-Fi Fix (`AirportItlwm.kext` v2.4.0-alpha):**
   - `EFI/OC/Kexts/AirportItlwm.kext` (from [laobamac/itlwm `v2.4.0-alpha`](https://github.com/laobamac/itlwm/releases/tag/v2.4.0-alpha)) is included and enabled in `EFI/OC/config.plist` (`BundlePath`: `AirportItlwm.kext`, `ExecutablePath`: `Contents/MacOS/AirportItlwm`, `Enabled`: `True`, `MinKernel`: `25.0.0`), replacing the disabled `ForbiddenItlwm.kext` entry.
4. **Audio & Microphone Fix (`SimpleHDA.kext` + `AppleALC.kext`):**
   - **Why it failed before:** macOS 26 Tahoe removed `AppleHDA.kext` from `/System/Library/Extensions`. Even with `AppleALC.kext` (`1.9.9`) loaded and `alc-layout-id = 55` injected on `HDEF@1F,3` (`pci8086,a0c8`), no speakers or microphones appear unless `SimpleHDA.kext` is enabled.
   - **What is fixed in this repo's `EFI/OC/config.plist`:**
     - `SimpleHDA.kext` (`1.0.3`, `MinKernel: 25.0.0`) is set to `Enabled = True` under `Kernel → Add` (ordered after `Lilu.kext` and `AppleALC.kext`).
     - `Kernel → Quirks → DisableLinkeditJettison` is `True`.
     - `DeviceProperties → Add → PciRoot(0x0)/Pci(0x1f,0x3) → layout-id` is `55` (`0x37`, ALC236 layout mapping `IntSpeaker`, `Headphone`, analog `Mic` on Node 18, and `LineIn` headset mic on Node 25).
   - **Optional HAL Plug-in:** Download `SimpleHDA-Tahoe-v1.0.3-RELEASE` from [laobamac/SimpleHDA releases](https://github.com/laobamac/SimpleHDA/releases) and install `SimpleHDA-HAL-1.0.3.pkg` (`/Library/Audio/Plug-Ins/SimpleHDA/AppleHDAHALPlugIn.bundle`), then reboot for full AppleHDA CoreAudio controls.
   - **Verify Audio in Terminal:**
     ```sh
     kmutil showloaded | grep -iE 'SimpleHDA|AppleALC|HDA'
     system_profiler SPAudioDataType
     ```
   - **Microphone Troubleshooting (`ALC236` vs Intel SST DMIC):**
     - If speakers work but the internal microphone does not capture audio, test alternate `ALC236` layout IDs (`3`, `11`, `13`, `15`, `99`) by temporarily adding `alcid=11` (etc.) to `boot-args`.
     - On 11th-Gen Tiger Lake (`pci8086,a0c8`), HP ProBook 440 G8 units commonly route the built-in bezel dual-mic array through **Intel Smart Sound Technology (SST) DMIC** rather than the Realtek ALC236 codec. macOS has no driver for Intel SST DMICs—in that hardware configuration, internal speakers and a 3.5mm TRRS headset mic / USB audio adapter / Bluetooth headset mic work, while the built-in DMIC array cannot be driven by `AppleHDA`/`AppleALC`.
5. **Bluetooth Fix (`IntelBTPatcher.kext` + `IntelBluetoothFirmware.kext` + `BlueToolFixup.kext`):**
   - **Why it failed before:** Even with `IntelBluetoothFirmware.kext` (`2.5.4`) uploading firmware (`FirmwareLoaded = Yes` on USB `8087:0026`) and `BlueToolFixup.kext` (`2.7.3`) loaded, omitting `IntelBTPatcher.kext` leaves `IOBluetoothHCIController` stuck at `Address: NULL`, `State: Off`, `Chipset: BCM_4350C2`, `Firmware Version: v0 c0`.
   - **What is fixed in this repo's `EFI/OC/config.plist`:**
     - Added `EFI/OC/Kexts/IntelBTPatcher.kext` (`2.5.4`, built with macOS 26.2 SDK from [lshbluesky/IntelBluetoothFirmware `v2.5.4`](https://github.com/lshbluesky/IntelBluetoothFirmware/releases/tag/v2.5.4)) and ordered `Kernel → Add` as **`IntelBluetoothFirmware.kext` → `IntelBTPatcher.kext` (`MinKernel: 21.0.0`) → `BlueToolFixup.kext` (`MinKernel: 21.0.0`)**.
   - **Verify Bluetooth in Terminal:**
     ```sh
     kmutil showloaded | grep -iE 'IntelBT|BlueTool|IntelBluetooth'
     system_profiler SPBluetoothDataType
     ```
   - **If `Address: NULL` persists after reboot:**
     - Shut down completely (not just restart) for 10 seconds to cold-reset the Intel CNVi USB Bluetooth controller, and reset NVRAM in OpenCore if needed.
     - Map your USB ports with [USBToolBox](https://github.com/USBToolBox/tool) (`UTBMap.kext` replacing `UTBDefault.kext`) and set the Intel Bluetooth port (`HS10` / `8087:0026` at `@14a00000`) connector type to **`255` (Internal)**.
6. **Optimizer: Power, GPU & Battery (`Scripts/optimize_power_battery.zsh`):**
   - Keeps `X86PlatformPlugin` (`MacBookPro16,2` HWP, 39 P-states `400–4200 MHz`), `AGPM` (`WhateverXe` 0.8.7), `ECEnabler`, `SMCBatteryManager`, and `NVMeFix` active while tuning `pmset` for Hackintosh laptop stability and battery life:
     - Disables hibernation & DarkWake (`hibernatemode 0`, `standby 0`, `autopoweroff 0`, `powernap 0`, `proximitywake 0`, `tcpkeepalive 0`, `womp 0`) and removes `/var/vm/sleepimage`.
     - Enables **Low Power Mode** on battery (`lowpowermode 1`, `displaysleep 5`, `sleep 15`, `disksleep 10`) and full performance on AC (`lowpowermode 0`, `displaysleep 10`, `sleep 0`).
   - Run:
     ```sh
     sudo zsh Scripts/optimize_power_battery.zsh
     ```
7. **Optimizer: Display & Resolution (`Scripts/enable_hidpi.zsh` + `Scripts/DisplayProductID-818b`):**
   - Enables WindowServer HiDPI (`DisplayResolutionEnabled = true`) and installs a native display override for the 14" `AUO818B` panel (`DisplayVendorID-6af / DisplayProductID-818b`) with crisp Retina HiDPI modes (`1680x945`, `1600x900`, `1536x864`, `1440x810`, `1424x802`, `1280x720`, `1024x576`).
   - Run and reboot, then pick **`1600 x 900` (HiDPI)** or **`1536 x 864` (HiDPI)** or **`1440 x 810` (HiDPI)** in **System Settings → Displays**:
     ```sh
     sudo zsh Scripts/enable_hidpi.zsh
     ```
8. **Optional Sleep / Display-Wake Black Screen Fix (`Scripts/fix_sleep_blackscreen.zsh`):**
   - On `WhateverXe 0.8.7` + `Graphics 0.4.6`, waking from `displaysleep` (`FB0` `kIOReturnNotReady`, `b00t0x/WhateverXe#279`) or Tiger Lake `S0ix` / `Clamshell Sleep` (`#299`) can leave the screen black and hang the EC.
   - This script sets `displaysleep 0`, `sleep 0`, and `disablesleep 1` (while keeping `lowpowermode 1` on battery) so you can use a Screen Saver / Lock Screen instead of powering off `FB0`. *(Shut down instead of closing the lid to travel; revert anytime with `sudo pmset -a disablesleep 0 displaysleep 10`.)*
   - Run:
     ```sh
     sudo zsh Scripts/fix_sleep_blackscreen.zsh
     ```
9. **Optimizer: UI Responsiveness, Trackpad Smoothness & Keymapping (`Scripts/optimize_ui_trackpad_keys.zsh`):**
   - Swaps **Left/Right Alt ↔ Left/Right Command** via `hidutil` (persisted via `~/Library/LaunchAgents/com.local.KeyRemapping.plist`) so the keys beside Spacebar act as **Command (`⌘`)** like a MacBook.
   - Tunes trackpad speed (`com.apple.trackpad.scaling = 2.0`), enables tap-to-click, and reduces Dock/Mission Control/window animation lag (`expose-animation-duration = 0.12`, `NSWindowResizeTime = 0.001`).
   - When run with `sudo`, also removes `-vi2c-force-polling` (so `ELAN0733` uses `VoodooGPIOTigerLakeLP` interrupt mode instead of polling) and unused `-btleadv` from `boot-args`.
   - Run:
     ```sh
     sudo zsh Scripts/optimize_ui_trackpad_keys.zsh
     ```
10. **Optimizer: System-Wide Sound Volume & EQ (`Scripts/install_eqmac.zsh`):**
    - Installs and verifies **[eqMac](https://github.com/bitgapp/eqMac/releases/tag/v1.9.2)** (`v1.9.2`) into `/Applications/eqMac.app` for system-wide volume boosting (>100%) and 10-band EQ (Bass/Mids/Treble) to compensate for quiet/flat `ALC236` `layout-id = 55` laptop speakers.
    - Run:
      ```sh
      zsh Scripts/install_eqmac.zsh
      ```
11. **Install EFI to Internal NVMe:** Copy `EFI/` onto your internal NVMe's EFI System Partition (ESP) so you can boot without the USB drive.
12. **Optional USB Mapping:** Map your USB ports with [USBToolBox](https://github.com/USBToolBox/tool) (`UTBMap.kext` replacing `UTBDefault.kext`).

---

## Known Hardware Limitations (Why Built-in Mic & Two-Way AirDrop Do Not Work)

1. **Built-in Microphone (Intel SST DMIC):**
   - On 11th-Gen Tiger Lake HP ProBook 440 G8 laptops (`pci8086,a0c8`), the built-in bezel dual-microphone array is wired to **Intel Smart Sound Technology (SST)** rather than the Realtek `ALC236` (`0x10EC0236`) HDA codec.
   - Even though `AppleALC` (`layout-id = 55`, and tested alternates `11` and `69`) exposes a software `Built-in Microphone` node, **macOS has no Intel SST DMIC driver**, so the built-in mic cannot receive audio.
   - **Working alternatives:** 3.5mm TRRS headset mic (`Built-in Line Input`), USB mic / USB-C audio adapter, or Bluetooth headset mic.
2. **Two-Way AirDrop (`awdl0` Missing on Intel Wi-Fi):**
   - Your Intel Wi-Fi 6 AX201 (`8086:A0F0`) uses `AirportItlwm.kext` (`2.4.0`), which **does not support AWDL (Apple Wireless Direct Link)** (`ifconfig awdl0` does not exist).
   - Without `awdl0`, native two-way AirDrop visibility and file transfers cannot work on Intel Wi-Fi cards in macOS.
   - **Working alternatives:** Use **[LocalSend](https://localsend.org/)** over local Wi-Fi for cross-platform AirDrop-like transfers, or replace the Wi-Fi card with a supported Broadcom/Apple card if native AirDrop is required.
