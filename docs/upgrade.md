# Upgrade a working OpenWrt JIDU6701

**Stop if the original Jio interface is still installed.** Follow [Install OpenWrt on a stock JIDU6701](stock.md) first. This is a maintenance procedure for an existing compatible OpenWrt system. A fresh install from that walkthrough lands on OpenWrt 25.12.6 `r33311-981c978eff`, which is the recorded starting point for the verified 25.12.7 upgrade.

## 1. Check before downloading

- Connect by Ethernet. Use reliable power and arrange a maintenance window. Everyone on the router will lose internet during the reboot.
- In LuCI, note the model, target and version. If SSH is already configured, run `ubus call system board` on the router. Compare the board ID and target to the [identification table](../README.md). Stop on any mismatch.
- Under **System → Backup / Flash Firmware**, generate and download a configuration archive. Verify that it opens locally and includes network, wireless and firewall settings. Store it encrypted, offline and outside Git. It can contain passwords and keys. This is a settings backup only.
- Record optional packages and the current LAN address. Additional packages may need reinstalling. Read the release notes for migration warnings, storage requirements and supported upgrade paths. A custom partition layout or custom build needs its own compatibility assessment.

## 2. Obtain and verify the file

Check [current stable releases](https://downloads.openwrt.org/) and search the [Firmware Selector](https://firmware-selector.openwrt.org/) for **JIDU6J01**. Select the correct target and the **SquashFS sysupgrade** image. Never substitute an initramfs file, another board or a generic factory image.

Example for the tested release only, from the [official 25.12.7 target directory](https://downloads.openwrt.org/releases/25.12.7/targets/mediatek/filogic/)

```text
openwrt-25.12.7-mediatek-filogic-jiorouter_ax6000-jidu6j01-squashfs-sysupgrade.bin
c2792d7071bfc94512d43771676e73b42f4522c6a03de70ed05c8db44e288ddb
```

Compare the complete SHA-256 digest with the official directory for **your selected release**. On Windows use `Get-FileHash -Algorithm SHA256 -LiteralPath "path-to-image"`. On Linux use `sha256sum`. Stop if any character differs. Check the signed checksum list against trusted OpenWrt release keys when available.

### Optional offline double-check

Download `profiles.json` directly from the same official target directory. Run from the repository root with Python 3.9 or newer, using paths to your downloads. Keep the original image filename.

```text
python tools/check_image.py 25.12.7 profiles.json openwrt-25.12.7-mediatek-filogic-jiorouter_ax6000-jidu6j01-squashfs-sysupgrade.bin
```

The checker validates the release, target, profile, board entry, image kind, filename, size and SHA-256 against the supplied metadata. It cannot authenticate the metadata, choose a supported upgrade path or inspect your hardware. It never flashes a device. Run tests with `python -m unittest discover -s tests`.

## 3. Validate on the router and upgrade

1. Open **System → Backup / Flash Firmware → Flash image**. Upload the verified file. Wait for LuCI validation.
2. Check the model, digest and warnings. Keep settings for a compatible point upgrade when the release instructions permit it. If compatibility, signature or backup validation fails, cancel. **Never force the upgrade.**
3. Confirm once. Leave power and Ethernet connected. The page or SSH session can disconnect during the restart. Do not interpret a disconnect alone as success or failure.
4. Wait for boot, renew DHCP if necessary and return to the previous LAN address. Verify the new release and revision, LAN, Wi-Fi, firewall and installed packages.
5. Test internet over Ethernet with alternative paths disabled, then on a Wi-Fi client with cellular data off. Keep the backup until all checks pass.

If access fails, [diagnose first](troubleshooting.md). Do not reflash blindly or restore an archive from another router.
