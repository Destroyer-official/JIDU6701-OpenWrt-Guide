# If you see the Jio interface

Read the sticker privately. This guide covers **JIDU6701**. The JIDU6101 uses a separate OpenWrt profile. Never choose an image by appearance, processor or port count alone.

OpenWrt lists JIDU6701 under JIDU6J01 in its [device definitions](https://github.com/openwrt/openwrt/blob/main/target/linux/mediatek/image/filogic.mk). Support for the board does not establish that Jio approves conversion or that its updater accepts an OpenWrt file.

| File in the [25.12.7 directory](https://downloads.openwrt.org/releases/25.12.7/targets/mediatek/filogic/) | Purpose |
|---|---|
| `initramfs-kernel.bin` | A RAM boot image for a documented compatible boot process. Do not upload it to the Jio updater. |
| `squashfs-sysupgrade.bin` | Upgrade an existing compatible OpenWrt installation. Do not upload it to the Jio updater. |

**No Jio web-installable factory image was verified for this model in that release.** This guide does not provide a first-install procedure. Leave the unit unchanged without a documented, authorized method for your exact board and a recovery plan.

1. Confirm ownership and permission to modify the unit. Ask [Jio support](https://www.jio.com/help/contact-us) about leased equipment, approved firmware and service recovery.
2. Check the case, connector and power supply against the device label. Stop if there is exposed wiring, visible heat damage, liquid damage or unstable power.
3. Keep any device-specific backups encrypted and offline. A settings export does not preserve a whole flash chip.
4. Never transfer another unit's identity, calibration data, flash dumps or credentials onto yours. Partition numbers can change across operating systems.
5. If you need an immediate solution, use hardware with a documented wireless client or WISP mode.

[Home](../README.md)
