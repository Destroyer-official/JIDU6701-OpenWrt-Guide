# Back up before changing anything

## Know which file you have

| File | What it preserves | What it cannot do |
|---|---|---|
| OpenWrt settings archive (.tar.gz) | Selected settings, often including keys and passwords | Reinstall firmware or recreate all packages |
| Assistant backup (.dpapi) | An encrypted settings archive tied to your Windows profile | Decrypt on another Windows installation by itself |
| Official sysupgrade image (.bin) | OpenWrt system software for a compatible existing installation | Restore your passwords, factory calibration or Jio system |
| Stock partition files | Data from particular regions of one physical router | Serve as a universal factory installer |

## A. Save settings in LuCI

1. Sign in over a trusted local LAN. Open **System → Backup / Flash Firmware**. Review the list of files to back up if the interface offers it.
2. Choose **Generate archive** and wait for the download. Keep the .tar.gz intact. Label the containing folder with the date, model and installed release. Keep separate folders for different physical units.
3. On Windows, run `tar.exe -tzf "C:\path\to\backup.tar.gz"` to list files locally. Verify network, wireless, DHCP and firewall entries under `etc/config`. Check for your custom settings and SSH authorization if used. Do not post the output.
4. Run `Get-FileHash -Algorithm SHA256 -LiteralPath "C:\path\to\backup.tar.gz"` from PowerShell. Keep a copy of the checksum separately. Verify a copy on another encrypted drive before proceeding. A matching hash checks that the copy did not change. It does not prove a successful restore.
5. Record installed packages and any extra files outside the backup list. On OpenWrt 25.12, use the software page or `apk info` in an authenticated router shell. Plan to reinstall compatible packages from the correct release.

## B. Save settings with the assistant

Choose **5**. Wait for the encrypted backup success message. The helper uses OpenWrt's own backup command, lists the gzip archive in memory, checks five expected entries and verifies an encryption round trip. It stores the result outside this project under `%LOCALAPPDATA%\JIDU6701\Private`. Use **8** to open that folder.

Windows profile protection depends on the original Windows account and its keys. Anyone running as that user may decrypt the archive. Before reinstalling Windows, create a protected portable copy using option 7 and an encrypted drive. Keep it out of cloud sync, chat and Git. A copy of the .dpapi file alone is insufficient for a different PC.

## C. Restore settings to the same compatible router

1. Save the current working state first. Verify the saved archive belongs to this physical router and is compatible with its installed release. Rebuilding manually is safer across incompatible releases or layouts.
2. If encrypted with this assistant, select **7**, provide the full .dpapi path and confirm **EXPORT**. This creates a private, unencrypted .tar.gz beside it. Do not upload .dpapi to LuCI.
3. Connect by Ethernet. Under **System → Backup / Flash Firmware** find **Restore backup** or **Upload archive**. Choose the verified .tar.gz in the settings section. Never use the firmware image selector for a settings archive.
4. Review the confirmation, then restore only if prepared for a reboot. The saved LAN address, administrator credentials and Wi-Fi settings may return. Wait for boot, renew DHCP and sign in at the saved gateway.
5. Check LAN, DNS, uplink, family Wi-Fi, firewall and package availability. Move the plaintext archive into protected storage and remove unnecessary plaintext copies. Create a new known-good backup after verification.

## D. Preserve original Jio backups privately

A pre-conversion backup must have been captured while the original data existed. An OpenWrt backup today cannot recreate overwritten Jio partitions. If stock firmware offers a supported settings export, follow the manufacturer's instructions and label it separately.

Option **9** reads a folder of existing stock dumps matching one observed JIDU6701 layout. Choose the subfolder containing the eight .bin files. It checks filenames and lengths and creates a fresh SHA-256 baseline in the private folder. For a later copy, repeat the check and compare both manifests with PowerShell `Compare-Object (Get-Content "first.sha256") (Get-Content "second.sha256")`. No differences means the listed bytes match. Preserve any original trusted manifest too.

The observed eight files cover **239.5 MiB** of a **256 MiB** device. The remaining 16.5 MiB is outside those named files. These are not a proven whole-chip recovery image. Keep the complete original directory including metadata on two protected storage devices. Never publish it, copy another router's partitions, or use a raw dump in LuCI. Contact the manufacturer or a qualified repair service for stock recovery.

[Upgrade](upgrade.md) · [Home](../README.md)
