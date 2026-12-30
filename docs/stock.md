# Install OpenWrt on a stock JIDU6701

**This is the complete first-install walkthrough for a JIDU6701 that still shows the Jio interface.** Two physical units were converted from Jio stock firmware to OpenWrt over Ethernet with this route. Read the warnings first. If OpenWrt is already running, skip to [A to Z setup](a-to-z.md).

> **What this does.** The walkthrough uses the community tool [`wpfyorg/idu-unlock`](https://github.com/wpfyorg/idu-unlock), bundled unmodified in this handbook at revision `11a627b` under its PolyForm Noncommercial 1.0.0 license (`stock-install/`). You do not need to download the installer from another repository. The tool enables root SSH on the stock system, saves a private stock backup, writes a pinned OpenWrt 25.12.6 factory stage to the spare flash slot, boots it, and installs the official OpenWrt 25.12.6 JIDU6J01 sysupgrade. Both tested units finished on OpenWrt without a forced image.

> **Before you continue.** Modify only a router you own or have explicit permission to change. Converting it replaces the Jio software and may void warranty or affect service terms; leave leased equipment unchanged. Use **Ethernet only** from a direct cable between the computer and a router LAN port. Never upload an OpenWrt image through the Jio web page, never use a forced-write option such as `-F` or `--force`, and never disconnect power during a write.

## What was tested

| | Unit A | Unit B |
|---|---|---|
| Stock release | `SKYWJIO_JIDU6701_R3.2.3` | `SKYWJIO_JIDU6701_R2.0.19.5` |
| Install route | Route A: pinned 25.12.6 factory stage, then official 25.12.6 sysupgrade | Same route and images |
| Result | OpenWrt 25.12.6 booted; later updated to 25.12.7, configured as a 5 GHz phone-hotspot extender with a 2.4 GHz access point, and passed a settings-restore and reboot trial | OpenWrt 25.12.6 booted and passed install checks; no further configuration or upgrade |
| Stock backup | Saved before flashing | Saved before flashing; all eight partition files matched the router partition table sizes |

**Two conversions are not a guarantee.** They cover these two units and stock releases. No failed install, power loss, factory-reset router, stock-firmware restore, or other model was tested. Restoring the saved stock files to Jio firmware has not been verified end to end. Uploading an OpenWrt image through the Jio dashboard remains unsupported.

The handbook's Windows menu (`Stock-Install.cmd`) was added after both conversions. It runs the same commands, checks the bundled files against their recorded SHA-256 hashes, can pre-download the OpenWrt images, and refuses to repeat an install once its write step has begun. Those menu checks were verified by offline tests, not by a recorded router conversion.

## The route in one picture

```text
Stock JIDU6701 at 192.168.31.1 (Jio interface)
  1. Detect and check            read only
  2. Unlock and back up          root SSH, credentials and eight flash partitions (keep private)
  3. Write factory stage         pinned OpenWrt 25.12.6 to spare slot mtd6 (ubi2), then reboot
  4. Temporary OpenWrt           answers at 192.168.1.1; same router identity is checked again
  5. Official sysupgrade         OpenWrt 25.12.6 written to flash; stock settings are not kept
  ▼
Fresh OpenWrt 25.12.6 at 192.168.1.1  →  set an admin password  →  A to Z setup
```

## Step 1 — Check the router and note its version

1. Look at the case label yourself. Continue only if it says **JIDU6701**. Other models and look-alike cases are not covered here.
2. The router must already be set up: the Jio setup wizard must be finished and you must know the **router admin password** (not the Wi-Fi password). A factory-reset unit keeps its API locked until the wizard is completed. Do not reset a working router to reach this step, and do not continue if you do not know the admin password.
3. Connect an Ethernet cable from the computer to a **LAN port** on the router. Do not use a guest network, a second router in front of it, Wi-Fi, or a VPN for the unlock step. Leave the computer's Ethernet IPv4 address and DNS set to automatic.
4. Wait about a minute. In Command Prompt or PowerShell run `ipconfig`. Under the **Ethernet** adapter, the default gateway on stock firmware was `192.168.31.1` on both tested units.
5. Open `https://192.168.31.1` in a browser. Accept the local certificate warning. Sign in with the admin password and note the firmware version shown by the Jio interface, if present. The tested units reported `SKYWJIO_JIDU6701_R3.2.3` and `SKYWJIO_JIDU6701_R2.0.19.5`. You do not choose a different command for these releases.
6. **Log out of the Jio web interface and close its tab.** Stock firmware allows only one admin session at a time, and an open session can block the tool.

## Step 2 — Prepare the computer

| You need | Windows 10 or 11 | macOS or Linux |
|---|---|---|
| Python 3 | Open PowerShell and run `winget install Python.Python.3.12`, or install from [python.org](https://www.python.org/downloads/) and tick **Add python.exe to PATH**. Reopen PowerShell afterwards and check `python --version` or `py -3 --version`. | Install Python 3 with your package manager or from [python.org](https://www.python.org/downloads/). Check `python3 --version`. |
| SSH client | Included with Windows 10/11. Check `ssh -V`. If it is missing, run `Add-WindowsCapability -Online -Name OpenSSH.Client~~~~0.0.1.0` in PowerShell as Administrator. | Included with macOS and most Linux systems. Check `ssh -V`. |
| Internet | Needed once to install the tool's Python dependency and download the firmware images. The installer itself is already in this package. | Same. |
| Connection | Disable Wi-Fi, USB tethering and VPN on the computer while connected by Ethernet. Do not use WSL2 for the unlock or backup steps. | Use a physical Ethernet adapter, not a virtual machine with NAT. Binding port 80 may require `sudo`. |
| Time and power | Use reliable mains power for the router and allow about half an hour without interruptions. | Same. |

## Step 3 — Extract the handbook and create a key

### 3.1 Extract the handbook and find the bundled installer

1. Download `JIDU6701-Guide.zip` from the [handbook Releases page](https://github.com/Destroyer-official/JIDU6701-OpenWrt-Guide/releases/latest) if you have not already done so. Extract the whole ZIP into a writable folder such as **Documents** (on Windows: right-click the ZIP, choose **Extract All**, then open the extracted folder). Never run scripts from inside the ZIP.
2. The stock installer is already inside the extracted folder, in `stock-install/`. It is the unmodified upstream revision `11a627b` used for both tested conversions, so do not download or mix in a different copy or edit its files. `stock-install/NOTICE.md` records its source and license, and `stock-install/SHA256SUMS.txt` lists the exact file hashes.
3. On Windows, the extracted folder also contains **Stock-Install.cmd**, a menu that runs the steps below in order. Before showing the menu it checks every bundled installer file against `stock-install/SHA256SUMS.txt` and stops without running anything if a file is missing or changed. Use choices 1, 2, 3, 4 and 5, optionally **D** to download and verify the pinned OpenWrt images early, **G** to open this chapter in `GUIDE.html`, or **Q** to quit. The two recorded conversions used the command line, and the menu was added later to run the same commands. You can still type the commands yourself as shown below.

On **Windows** (manual route), open the `stock-install` folder inside the extracted handbook, click its address bar, type `powershell` and press Enter. The prompt should start with `PS` and show that folder. Check that the files are present:

```powershell
Get-ChildItem flash.ps1, firmware\fwflash.ps1
```

If PowerShell reports that running scripts is disabled, allow scripts for this window only and retry:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

On **macOS or Linux**, extract the handbook ZIP, open Terminal in its `stock-install` folder, and make the launchers executable:

```sh
chmod +x flash.sh firmware/fwflash.sh
```

### 3.2 Create one RSA key

The backup and flash scripts log in automatically after the unlock. Create an RSA key once, outside the tool folder and never in Git. Keep the private key on this computer only.

On **Windows** (`Stock-Install.cmd` choice **1** creates the same key, or run):

```powershell
New-Item -ItemType Directory -Force $HOME\.ssh | Out-Null
ssh-keygen -t rsa -b 2048 -f $HOME\.ssh\idu_rsa
```

On **macOS or Linux**:

```sh
mkdir -p ~/.ssh && chmod 700 ~/.ssh
ssh-keygen -t rsa -b 2048 -f ~/.ssh/idu_rsa
```

Press Enter when asked for a passphrase so the scripts can use the key unattended, and press Enter again to confirm. Skip this section if `idu_rsa` and `idu_rsa.pub` already exist. Never reuse another person's key or copy a key from a different computer.

## Step 4 — Detect and check the router (read only)

Before you run anything, confirm that the computer is connected directly to the router by Ethernet, the other computer adapters and VPN are off, the Jio browser tab is closed, and the admin password is ready.

On **Windows** (in `Stock-Install.cmd`: choice **2** then choice **3**):

```powershell
.\flash.ps1 detect
.\flash.ps1 check
```

On **macOS or Linux**:

```sh
./flash.sh detect
./flash.sh check
```

The command asks for the router admin password. Typing stays hidden. The tool then contacts the stock router and prints the model and hardware family; the tested units reported JIDU6701, MediaTek `6j01`. `check` reports one of three results:

| Result | Meaning | What to do |
|---|---|---|
| `YES` | At least one known unlock route is available on this build. | Continue to step 5. |
| `TEST` | No route is confirmed for this exact build, so the tool will probe the router before sending anything. | Continue to step 5 and watch the messages. |
| `NO` | Neither known route is available on this build. | **Stop.** Do not use `--force`. Ask for help with your exact stock version, or read the bundled `stock-install/README.md` and `stock-install/docs/BREEZE.md` about the offline `breeze` and UART/TFTP alternatives. Those alternatives were not tested for this handbook. |

Too many wrong password attempts (about five) temporarily block the Jio login. If that happens, stop, wait, confirm the password, close other admin sessions, and try again once.

**Optional online pre-download on Windows:** choice **D** in `Stock-Install.cmd`, or the command below, downloads the three pinned OpenWrt images and verifies each image's SHA-256 against the pinned manifest: the factory stage, the sysupgrade and the official initramfs kernel. It reads nothing from the router, makes no router changes and needs no router password:

```powershell
.\firmware\fwflash.ps1 6j01 -DownloadOnly
```

The images are kept in `stock-install\firmware\downloads\6j01\`. Step 6 verifies the two images it uses again before use, so you can also skip this step and let the installer download them. If a download fails, check the computer's internet connection and try again; never replace the files with images from another source.

## Step 5 — Unlock and save the stock backup first

On **Windows** (in `Stock-Install.cmd`: choice **4**; choice 5 stays blocked until this succeeds in the same menu session, so restart the menu and choose 4 again if you closed it after backing up). The menu resets that permission at the start of every backup attempt, so a failed backup keeps choice 5 blocked until a later backup succeeds:

```powershell
.\flash.ps1 backup --key $HOME\.ssh\idu_rsa
```

On **macOS or Linux**:

```sh
sudo ./flash.sh backup --key ~/.ssh/idu_rsa
```

The tool unlocks persistent root SSH on the stock firmware, installs your public key, and saves a device backup in the current folder (the `stock-install` folder if you followed step 3.1). On Windows, if the firewall asks for permission for Python, allow it on **Private** networks only. Unlocking succeeded on both tested units without any manual payload, including on stock `R3.2.3` where the older password route was already patched and on stock `R2.0.19.5`. The tool chooses the working route itself.

> **The stock system is briefly passwordless for root.** A new unlock clears the stock root password even when your key is installed, so anyone on the same LAN could sign in as root until step 6 finishes. If the unlock uses the router's DoS-prevention settings, it puts them back only best-effort. Keep the router on your own trusted LAN and continue to step 6 without a long pause. If you stop after this step, set a stock root password over SSH (`ssh -i "$HOME\.ssh\idu_rsa" root@192.168.31.1 passwd` on Windows, or `ssh -i ~/.ssh/idu_rsa root@192.168.31.1 passwd` on macOS/Linux) and check the DoS-prevention settings in the Jio web interface. If the tool warns that it could not restore those settings, check them before flashing.

The backup folder is named after the stock Wi-Fi network (or the model and serial if that name cannot be read) and contains:

```text
AirFiber-XXXXXX/
├── credentials.txt
├── uboot_credentials.env
├── partitions.txt
├── uboot_env.txt
├── factory_env.txt
└── backup/
    ├── mtd1_BL2.bin
    ├── ... eight partition files, mtd1 through mtd8 ...
    └── mtd8_Jio-Reserved.bin
```

Open the new folder and check that the five text files and the `backup` subfolder exist. The `backup` subfolder must contain eight `.bin` files; on the second tested unit every file length matched the router's partition table. The default backup skips `mtd0`, the full chip image, so the eight files cover most but not all of the flash. It is **not** a proven whole-chip recovery image.

> **Keep this folder private.** It contains the stock admin credentials, Wi-Fi passwords, serial and radio data, bootloader data and raw flash partitions. Never upload it, paste it into a chat or issue, email it, or commit it. Never copy one router's backup or credentials onto another router. Store two copies on encrypted storage such as an encrypted USB drive and keep the original unchanged.

## Step 6 — Install OpenWrt

On **Windows** (in `Stock-Install.cmd`: choice **5**, available after choice 4 succeeded; type `INSTALL` in the menu, then `6j01` in the installer):

```powershell
.\firmware\fwflash.ps1 6j01 -Router 192.168.31.1 -Key $HOME\.ssh\idu_rsa
```

On **macOS or Linux** (this command saves a stock backup first, then downloads and installs OpenWrt; if you already ran step 5 it makes a second backup):

```sh
sudo ./flash.sh flash --key ~/.ssh/idu_rsa
```

`6j01` is the image family for JIDU6701 in the tool's manifest, not the name printed on the sticker. Never select `6101` or `6j11`. The installer lists the files it will write and asks you to type `6j01` to continue. Type `6j01` and press Enter. On your first run, do not skip this confirmation with `-Yes` (Windows) or `--yes` (macOS/Linux, an option of `firmware/fwflash.sh`). If the unit is still locked, the installer runs the unlocker itself and asks for the admin password.

The two images used for the install come from the tool's pinned `fw-2026.10` manifest on the upstream GitHub release page. No firmware binary is included in this handbook ZIP; choice **D** or the installer downloads them from that pinned release. The installer checks each image's SHA-256 against the pinned manifest and refuses a bad copy:

| Image | Purpose | Size | SHA-256 |
|---|---|---|---|
| `openwrt-25.12.6-mediatek-filogic-jiorouter_ax6000-jidu6j01-initramfs-factory.ubi` | Factory stage written to the spare slot `mtd6` (`ubi2`) | 17,170,432 bytes | `c2644c167e251462203b8f603029ec58c1115060fa05de3debc350edce05a6ca` |
| `openwrt-25.12.6-mediatek-filogic-jiorouter_ax6000-jidu6j01-squashfs-sysupgrade.bin` | Official OpenWrt 25.12.6 sysupgrade | 10,055,970 bytes | `d00a6abc8795e1ffb877b67e945d91c70dbd1d739cb6a1669a844febef72d703` |

Choice **D** also caches a third file from the same manifest, the official temporary-system image `openwrt-25.12.6-mediatek-filogic-jiorouter_ax6000-jidu6j01-initramfs-kernel.bin` (9,315,004 bytes, SHA-256 `16227e90fdde6669a8b71de5bec8020f980065bbee843101ace2004e1892de76`). The tested install does not use that file; it is the image the untested UART/TFTP route would boot.

The progress on the tested install looked like this:

1. Verifies or downloads the two images it needs (factory stage and sysupgrade). Each line ends in `(verified)` or `(cached)`.
2. Checks root SSH and the connected hardware: `[+] connected hardware is JIDU6701`. It also fingerprints the router's factory (MFG) partition.
3. Uploads the factory stage and a small on-router script. The script writes the spare slot (`[+] target: /dev/mtd6 (6)`), points U-Boot at it and reboots.
4. Waits up to 3 minutes for the temporary OpenWrt system at `192.168.1.1`, then confirms that its MFG fingerprint matches the stock router before uploading anything else.
5. Uploads the official sysupgrade and runs `sysupgrade -n`. Settings are not kept.
6. Waits up to 3 minutes for the permanent system and finishes with: `done. Permanent OpenWrt is up on the same router at http://192.168.1.1 - LuCI, root, no password.`

**Messages that are normal.** The router drops the connection while rebooting. A line such as `Commencing upgrade. Closing all shell sessions.` followed by `Command failed: ubus call system sysupgrade ... (Connection failed)` is the expected disconnect, not a failure. The installer pauses, waits and then verifies the result itself.

**If the installer stops early.** The Windows menu reads the installer's output. If it stopped before the line `[*] writing the idle UBI slot` (for example a download or unlock error, or a mistyped confirmation), nothing should have been written and the menu lets you choose 5 again with the same backup. Once it stops at or after that line, the menu refuses choice 5 for the rest of that menu session, because the spare slot may already be written even if the installer's last message says the slot was not written. Keep the router powered and follow the table below.

**While it runs:** leave the router's power and the Ethernet cable connected, do not close the PowerShell or Terminal window, and do not start a second flash, upload, or reboot by hand. The whole process takes several minutes. If the installer stops with an error, note the exact last lines and see the table below before doing anything else.

## Step 7 — First login and checks

1. Wait for the `done. Permanent OpenWrt is up` message. Keep the Ethernet cable connected and leave the computer's Ethernet IPv4 and DNS settings on automatic.
2. Open `http://192.168.1.1` in a browser. If it does not load, run `ipconfig`, find the **Ethernet** adapter's default gateway, turn off Wi-Fi and USB tethering on the computer, unplug and replug the Ethernet cable, and wait for a fresh lease. An address starting `169.254.` means no lease was received; see [Troubleshooting](troubleshooting.md).
3. Sign in to LuCI with username `root` and a blank password. The fresh OpenWrt system has no administrator password yet, so anyone on the LAN could sign in. Immediately open **System → Administration** and set a strong unique password. Write it down privately; never reuse it on another router.
4. Open **Status → Overview**. The fresh install from this route reported OpenWrt 25.12.6, kernel `6.12.112`, model **JioRouter AX6000 JIDU6J01**, board `jiorouter,ax6000-jidu6j01` and target `mediatek/filogic`. The second tested unit's wired computer received a `192.168.1.x` lease from the new OpenWrt system, and the router answered on ports 22, 80 and 443.
5. On Windows you can now use the rest of this handbook. In the handbook folder you already extracted, run **START.cmd**, and choose **4** to check the OpenWrt board and version over SSH, using the password you just set. Choose **5** to save an encrypted settings backup. To prepare and validate the recorded 25.12.6 → 25.12.7 upgrade, first choose **2** once while online to download the pinned image, then choose **6**; you still confirm the final step in LuCI. See [Windows helper](windows.md) and [Upgrade OpenWrt](upgrade.md).
6. The fresh install has **no Wi-Fi or internet uplink configured yet**, and the old Jio Wi-Fi names are gone. Continue with [A to Z setup](a-to-z.md) to pick a phone hotspot, wired access point, or Ethernet gateway layout. To move to the 25.12.7 release used in the handbook examples, follow [Upgrade OpenWrt](upgrade.md); the tested helper covers exactly this 25.12.6 revision to 25.12.7.
7. Save a settings backup after the install and after each working change. See [Backups](backups.md).

## If something goes wrong

| What you see | What it means | What to do |
|---|---|---|
| `check` prints `NO` | Neither known unlock route is available on this stock build. | Stop. Do not use `--force`. Keep the unit as it is and ask for help with its exact version, or read the bundled `stock-install/README.md` and `stock-install/docs/BREEZE.md`. |
| `Stock-Install.cmd` stops with `does not match its recorded SHA-256` or `missing bundled installer file` | A file in `stock-install/` is missing, changed or incompletely extracted. | Nothing was run. Do not edit files or bypass the check. Extract `JIDU6701-Guide.zip` again into a fresh folder and use that copy. |
| Password rejected or login blocked | The stock firmware temporarily locks the admin login after about five wrong attempts. | Stop retrying, wait for the lockout to clear, confirm the admin password, close all Jio browser sessions and try once more. |
| Unlock starts, then says the router never called back | The router could not reach the small callback server on the computer. | Confirm same LAN and no VPN, allow Python on Private networks, run PowerShell as Administrator, disable other adapters, or pass `--address` with the computer's Ethernet IPv4 address from `ipconfig`. |
| `cannot listen on port 80` or `already in use` | Another program owns port 80 or Windows denied the port. | Close the program using port 80, or reopen PowerShell as Administrator and retry. `netstat -ano \| findstr :80` lists the holder. |
| Installer stops before writing anything, with an SSH, model, fingerprint or image error | The safety checks refused the run. | Read the exact message. Nothing should have been written to flash. Confirm the router still opens the Jio page at `192.168.31.1`, then diagnose before retrying. |
| Image download fails before flashing | The computer could not reach the pinned upstream release, or a downloaded file failed its SHA-256 check. | Check the internet connection, disable VPN or proxy interference, and retry choice **D** or **5**. Never substitute an image from another source or skip the hash check. If the pinned upstream release is no longer available, stop and ask for help. |
| Installer stops after `[*] writing the idle UBI slot`, or mentions `fw_setenv`, `Cannot open /dev/ubi`, `environment not initialized` or an on-router script failure | The spare slot may already be written, even if an installer error line says `the slot was not written`. The menu blocks another install attempt in that session. | Do not choose 5 again and do not cut power. Check whether `http://192.168.1.1` answers, keep the router powered, and read the bundled `stock-install/docs/TROUBLESHOOTING.md` and `stock-install/docs/models/JIDU6701.md`. Recovery beyond that is technician-level UART/TFTP and was not tested for this handbook. |
| Installer wrote the spare slot, then reports no OpenWrt at `192.168.1.1` after 200 seconds | The temporary system did not answer. | Do not switch power off and on repeatedly and do not retry blindly. Check the Ethernet link and try `http://192.168.1.1`. Read the bundled `stock-install/docs/models/JIDU6701.md` and `stock-install/firmware/README.md`; UART recovery is documented there as the fallback, but no UART pin photo is published and it was not needed on the tested units. |
| Installer refuses the sysupgrade or reports a different router identity | A safety check failed. | Stop. Never force the image. Record the exact message and ask for help before retrying; the unit may still be in the temporary system at `192.168.1.1`. |
| `http://192.168.1.1` does not open after the success message | The computer did not take a new lease or is using another adapter. | Wait, disable Wi-Fi and USB tethering, check the Ethernet adapter with `ipconfig`, unplug and replug the cable, then try again. |
| The old Jio page still appears at `192.168.31.1` | The conversion did not complete or the installer stopped earlier. | Check whether `http://192.168.1.1` answers. Review the last error from the installer; do not repeat the flash without knowing why it stopped. |
| LuCI works but there is no internet | Normal for a fresh install: no uplink or Wi-Fi is configured. | Follow [A to Z setup](a-to-z.md) for your chosen layout. |
| You want the original Jio firmware back | No verified end-to-end restore procedure is available. | Keep the private stock backup unchanged. Recovery is a technician-level task via UART/TFTP using that unit's own backup; it was not tested for this handbook. Do not try random images or another unit's files. |

## After the install

- [A to Z setup](a-to-z.md) — pick a layout, set Wi-Fi, and test real clients.
- [Backups](backups.md) · [Upgrade OpenWrt](upgrade.md) · [Recovery decisions](recovery.md) · [Troubleshooting](troubleshooting.md)
- [Field test record](test-record.md) — what was observed on both units and what was not.
- Bundled installer reading (inside this package): `stock-install/README.md` · `stock-install/docs/WINDOWS.md` · `stock-install/docs/models/JIDU6701.md` · `stock-install/OPENWRT.md`
- Upstream source project, for credit and source history only (you do not need it to install): [`wpfyorg/idu-unlock`](https://github.com/wpfyorg/idu-unlock).

The installer in `stock-install/` is an unmodified subset of `wpfyorg/idu-unlock` at revision `11a627b68113c4769a30e955b705c2a62a16ca95`, redistributed under its PolyForm Noncommercial License 1.0.0 with its `LICENSE` and `NOTICE.md`. It is a separate project with its own terms and warranty disclaimer; no warranty is given. The rest of the handbook is independent documentation.

[Backups](backups.md) · [Home](../README.md)
