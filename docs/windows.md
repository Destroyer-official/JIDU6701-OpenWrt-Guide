# Start here on Windows

**Before you begin:** look at the case label yourself. Continue only with JIDU6701 and a router you own or administer. **The `START.cmd` helper manages an existing OpenWrt installation; it never installs from Jio firmware or writes flash partitions.** If the interface still shows the Jio screen, use the extracted folder's **Stock-Install.cmd** and follow [Install OpenWrt on a stock JIDU6701](stock.md) first. Do not upload a file to Jio's upgrade page.

## Prepare the kit once

1. Download `JIDU6701-Guide.zip` from [Releases](https://github.com/Destroyer-official/JIDU6701-OpenWrt-Guide/releases/latest). Verify its SHA-256 against the published release notes. Extract all files into a writable folder and keep the `stock-install` folder and `Stock-Install.cmd` together with the handbook. Do not run programs inside a ZIP.
2. Open **GUIDE.html** in a browser. It includes all chapters and works offline. If you do not use Windows, use the LuCI instructions. External links are references.
3. Windows 10/11 users can run **START.cmd** from the extracted folder under their ordinary Windows account. Review the included scripts before running them. If local policy blocks a script, follow the browser instructions instead. Do not disable security controls.
4. Select **2** once while online. The helper fetches the pinned 25.12.7 sysupgrade from OpenWrt, checks its exact byte count and SHA-256, then builds a personal offline ZIP in the same folder. This step requires neither a router login nor Python. If the correct file already exists in `firmware`, the helper verifies it without downloading it again.
5. Extract that new ZIP onto the PC you will use beside the router. Select **3** to recheck the image offline. Keep a second copy on a private drive. An offline copy cannot tell if a newer security update exists.

**Is the router still showing the Jio screen?** Do not run **START.cmd** for it and skip steps 4 and 5 for now. Run **Stock-Install.cmd** from the extracted folder and follow the [stock install walkthrough](stock.md). Steps 4 and 5 prepare the offline upgrade package for after OpenWrt is installed.

**Already have the personal offline ZIP?** Start at step 5. There should be exactly one firmware image under `firmware`. Keep the original filename. A different version or profile is rejected.

## Choose one task per launch

| Key | What happens | Router impact |
|---|---|---|
| 1 | Read this handbook | None |
| 2 | Prepare a personal offline ZIP | None |
| 3 | Verify the cached firmware | None |
| 4 | Read model, board and release | Read only |
| 5 | Save and verify private OpenWrt settings | Reads settings |
| 6 | Check upgrade eligibility, back up, verify upload and run OpenWrt validation | Temporary file in RAM, no flash |
| 7 | Decrypt an assistant backup into a private local archive | None |
| 8 | Open the Windows private backup folder | None |
| 9 | Check the sizes and record hashes of eight existing stock partition files | None |
| H | [Check hardware](hardware.md) and save a local text report. Use option 8 to find it. | Read only |
| N | [Test a network layout](verification.md) with DNS and HTTPS to downloads.openwrt.org | Read only |

## Connect for options 4 to 6, H and N

Use a wired LAN port. In Command Prompt run `ipconfig`. Enter the router's **Ethernet default gateway**, without https or slashes. Check you are connected to your own router. The assistant uses the Windows OpenSSH client and the local OpenWrt **root** account. Windows tar is also needed for backup checks. The router may request its admin password more than once. Password input normally stays invisible. Never paste it in an issue or into a command line.

Only accept an SSH host key after comparing its fingerprint with a trusted record or an independent local console. If the key changed unexpectedly, cancel and investigate. If SSH, tar or compatible scp support is missing, use LuCI. Do not expose SSH on the internet.

Option 6 is limited to the tested **25.12.6 r33311-981c978eff SquashFS → 25.12.7** profile. It stops on different builds by version, revision or filesystem, including devices already on 25.12.7. It cannot verify every custom partition layout. It stages an image in RAM and removes it after the check when the connection is available. **You review warnings and confirm the final upgrade in LuCI.** A failed dry run is a stop signal.

## What is inside

The public ZIP includes the handbook, the Windows helper, the pinned `stock-install/` installer files with their license, and tests. The `START.cmd` helper has no Python dependency. The stock installer needs Python 3 and runs its own setup when you follow [Install OpenWrt on a stock JIDU6701](stock.md). `Stock-Install.cmd` first verifies the bundled files against `stock-install/SHA256SUMS.txt` and stops if any are missing or changed; it then runs only the documented JIDU6701 commands (create key, detect, check, optional image pre-download, backup, install) with no force or skip switch. The personal ZIP includes the cached OpenWrt firmware and the handbook. The packaging step uses an explicit file list and does not collect backups. Never add a private file to either package. `START.cmd` will not configure your radios, change Windows networking, reset your router or write a partition.

[Backups](backups.md) · [Home](../README.md)
