# Neo65 tri-mode firmware update guide (unofficial)

A plain-language walkthrough for updating the firmware on a **Qwertykeys Neo65 tri-mode hotswap** keyboard from Windows, written after doing it on a real board (firmware 1.04 → 1.12).

The official instructions exist, but they are spread across a store page and a collapsed section of a Notion build guide, and they assume you already know what a bootloader is. This guide puts the whole thing in one place, in order, for someone who has never flashed a keyboard.

> **Unofficial.** This is a community guide, not affiliated with Qwertykeys. Flashing firmware always carries some risk. Qwertykeys' own guide says not to flash as a first troubleshooting step and to contact their support first. Follow this at your own risk.

## Contents

- [Is this guide for your board?](#is-this-guide-for-your-board)
- [Before you flash: try these first](#before-you-flash-try-these-first)
- [What you need](#what-you-need)
- [Which firmware file](#which-firmware-file)
- [Step by step](#step-by-step)
- [Check that it worked](#check-that-it-worked)
- [Troubleshooting](#troubleshooting)
- [Key combos and terms](#key-combos-and-terms)
- [What was and wasn't tested](#what-was-and-wasnt-tested)
- [Sources](#sources)

## Is this guide for your board?

There are several different boards with "Neo65" in the name, and they use **different firmware**. Flashing the wrong one can leave the board unusable. Check before you download anything.

Plug the keyboard in with the cable and run [`check-neo65.ps1`](check-neo65.ps1) in PowerShell (it only reads device information), or look in Device Manager → the keyboard's USB Composite Device → Details → Hardware Ids.

| Hardware ID | Board | This guide? |
|---|---|---|
| `VID_FFFE&PID_0015` | Neo65 tri-mode hotswap | **Yes** |
| `VID_4E45&PID_3635` | Neo65 wired hotswap (ANSI) | No, different firmware and bootloader key |
| `VID_4E45&PID_3653` | Neo65 wired solder | No |
| `VID_4E45&PID_4355` | Neo65 Cu wired / Neo65 Core Plus wired | No |
| `VID_36B0&PID_3060` | Neo65 Cu tri-mode | No |
| `VID_36B0&PID_30BB` | Neo65 Core Plus tri-mode | No |

These IDs come from the VIA definition files on the official firmware page.

The same Hardware Id line also shows your current firmware version as `REV_xxxx`: `REV_0104` is firmware 1.04, `REV_0112` is 1.12. If you already have `REV_0112`, you are on the version this guide installs.

## Before you flash: try these first

A firmware update does not fix everything, and these are quicker:

- **VIA doesn't see the board.** This is not a firmware fault. Use the VIA web app, put the board in wired mode, and load the tri-mode JSON (`NEO65_0816.json`) in the Design tab. For the Neo series, the "Use V2 definitions" switch must be **off**.
- **The board is in the wrong mode.** Hold **Fn** and tap **Tab** until the light under **Esc** flashes; that is wired mode.
- **Random disconnects.** Try another cable and a port directly on the PC, not a hub or front-panel port.

## What you need

- A Windows PC and a USB-C data cable.
- **QMK Toolbox, beta build**: <https://github.com/qmk/qmk_toolbox/releases/tag/beta>. The official guide says the regular release will most likely not work for this board.
- The **firmware file** from the official page: <https://www.qwertykeys.com/pages/fw> → Neo → Neo65 → *Tri-mode Hotswap*.
- Optional: `NEO65_0816.json` from the same section, for remapping keys in VIA afterwards.

This repository does not host the firmware. Download it from Qwertykeys so you always get the official file.

## Which firmware file

The tri-mode section offers two builds of v1.12:

| File | Use it when |
|---|---|
| `NEO65_via_v1_12_20240308.bin` | Default choice |
| `NEO65_via_v1_12_12ms_Debounce_20240403.bin` | Keys type double letters or repeat on their own (key chatter) |

Checksums of the files as downloaded on 2026-12-17 are in [`SHA256SUMS`](SHA256SUMS). To compare yours:

```powershell
Get-FileHash .\NEO65_via_v1_12_20240308.bin -Algorithm SHA256
```

A different hash may simply mean Qwertykeys published a newer build, so treat a mismatch as a reason to look twice, not as proof of a problem.

## Step by step

**What "bootloader" means.** The keyboard's chip has two modes. In normal mode it runs the firmware and types. In bootloader mode (also called DFU mode) it skips the firmware and waits to receive a new one over USB. In that mode the keyboard does not type and its lights may be off. Entering it changes nothing by itself; you leave it by flashing or by replugging the cable without holding a key.

1. **Open QMK Toolbox (beta).** On first start it offers to install Windows drivers. Click **Yes** and approve the admin prompt. If the offer doesn't appear, use *Tools → Install Drivers*.
2. **Click Open** and select the `.bin` file you downloaded.
3. **Leave the MCU box on `ATmega32U4`**, as the official guide says. The box is labelled "AVR only" and this board's chip is not an AVR, so it is not what decides how the board is flashed.
4. **Turn the battery switch off.** It is a small slider on the top of the PCB under the **Caps Lock** key; pull the Caps Lock keycap off to reach it. You do **not** need to open the case. (Opening it only exposes the batteries and the USB daughterboard; there is no switch in there.)
5. **Unplug the USB cable.**
6. **Hold Esc, plug the cable back in**, keep holding for about two seconds, then release.
7. **Look for a yellow line** in QMK Toolbox:

   ```
   WB32 DFU device connected (WinUSB): (Undefined Vendor) WB32 Bootloader (342D:DFA0:0100)
   ```

   The **Flash** button becomes clickable. If the line ends in `(usbser)` or `(NO DRIVER)` instead of `(WinUSB)`, stop and see [Troubleshooting](#troubleshooting).
8. **Click Flash.** Do not touch the keyboard or the cable while the log scrolls.
9. **Wait for `Flash complete`.** A successful run looks like this:

   ```
   > Found DFU
   > Device ID 342d:dfa0
   > The device bootloader version: 0.4
   > Flash size: 256 KBytes
   > Start Download ...
   > Download block start address: 0x08000000
   > Writing ...
   > OK
   > Download completed!
   Flash complete
   > Reset device completed!
   WB32 DFU device disconnected (WinUSB): ...
   Flash tool stopped: the device was removed.
   ```

   The last line is printed in red and looks like an error. It is not: the tool restarted the keyboard, so the bootloader device disappeared, which is what should happen.
10. **If the keyboard hasn't come back**, click **Exit DFU**, or unplug and replug the cable without holding any key.
11. **Turn the battery switch back on** and put the Caps Lock keycap back.

## Check that it worked

- The keyboard types again over the cable.
- Run [`check-neo65.ps1`](check-neo65.ps1), or look at the Hardware Ids again: the board should show as `NEO65` with `VID_FFFE&PID_0015&REV_0112`.
- Your keymap may be back to default. Redo custom keys in the VIA web app after loading `NEO65_0816.json`.

## Troubleshooting

| What you see | What to do |
|---|---|
| No yellow line after holding Esc and plugging in | Battery switch is probably still on, or Esc was released too early. Switch it off, unplug, and try again. Use a port on the PC itself. |
| Yellow line ends in `(usbser)` or `(NO DRIVER)` | The bootloader has the wrong Windows driver. The official guide's fix: run Zadig 2.8, *Options → List All Devices*, choose the WB device in DFU mode, and replace its driver with **WinUSB**. Then replug in bootloader mode. |
| Flash button stays grey | No bootloader device is connected. The keyboard is in normal mode; repeat steps 4–6. |
| Red "Flash tool stopped: the device was removed" after `Flash complete` | Normal. See step 9. |
| Keyboard doesn't type after flashing | Unplug and replug without holding a key. Check that it is in wired mode (Fn + tap Tab until the Esc light flashes). |
| Stuck in bootloader mode, nothing flashed | Unplug and replug without holding Esc. Nothing was changed. |
| Flash was interrupted | Enter bootloader mode again (steps 4–6) and flash again. On this board the bootloader is entered by a key held at power-up, so it should still be reachable; this was not tested. |

## Key combos and terms

| Action | How |
|---|---|
| Wired (USB) mode | Hold Fn, tap Tab until the light under Esc flashes |
| Bluetooth slots | Hold Fn, tap Tab until the light under Q / W / E flashes; hold Fn + that key 5–10 s to pair |
| 2.4 GHz dongle | Hold Fn, tap Tab until the light under R flashes; hold Fn + R to pair, then plug the dongle in |
| Bootloader (DFU) mode | Battery switch off, cable unplugged, hold Esc while plugging the cable in |

- **Firmware**: the program on the keyboard's chip.
- **Flashing**: replacing that program.
- **Bootloader / DFU mode**: the chip's update mode.
- **VIA**: a web app for remapping keys. It does not update firmware.
- **JSON definition**: a small file that tells VIA what your keyboard's layout is.

## What was and wasn't tested

Tested, on one board, on Windows 11:

- Neo65 tri-mode hotswap, `VID_FFFE&PID_0015`, firmware 1.04 → 1.12 with `NEO65_via_v1_12_20240308.bin`.
- QMK Toolbox beta 0.5.0, driver install accepted at first start, bootloader detected as WinUSB without Zadig.
- Wired typing after the flash.

Not tested:

- The 12 ms debounce build.
- Bluetooth and 2.4 GHz after the flash, and VIA after the flash.
- The Zadig driver fix (taken from the official guide).
- macOS or Linux.
- Any other Neo65 variant.

Corrections and reports from other boards are welcome; open an issue or a pull request.

## Sources

- Qwertykeys firmware page: <https://www.qwertykeys.com/pages/fw>
- Qwertykeys Neo65 Build Guide (see *PCB troubleshooting → Tri-mode PCB → Flash firmware*, and *Pairing instructions*): <https://qwertykeys.notion.site/Neo65-Build-Guide-240f14127a97483baa6968a84751c4fa>
- QMK Toolbox: <https://github.com/qmk/qmk_toolbox>

## License

The text and script in this repository are released under [CC0 1.0](LICENSE): use them however you like. "Neo65" and "Qwertykeys" are names of their respective owner and are used here only to identify the product.
