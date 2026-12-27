# DNS filtering and USB storage

**Optional recipes.** Check package availability, power and storage first. These services require additional packages and have not been tested on the project device.

## Filter domains

1. Verify DNS works. Record existing forwarders and DHCP options. Install `luci-app-adblock` and dependencies from the matching release feed.
2. Open **Services → Adblock**. Select the backend corresponding to your running resolver, usually dnsmasq. Start with a small maintained list. Enable, save and refresh it.
3. Check service status and list count. Confirm the client uses router DNS. Use `nslookup openwrt.org` as a control and check an entry from your selected list with the service lookup. Verify the listed domain is blocked through the router.
4. If something breaks, allow-list the specific required domain. For wider failures disable the service, restore previous DNS options, renew leases and retest.

DNS filters cannot reliably separate advertising and wanted content on the same hostname. Clients using their own encrypted DNS may bypass filtering. Avoid collecting personal queries.

## Share a disk on the trusted LAN

Use a spare, independently backed-up disk. Check the USB port and available power. Consider a powered enclosure. Decline unexpected initialization or formatting prompts.

1. Install `block-mount`, applicable storage support such as `kmod-usb-storage` and a filesystem module matching the disk, e.g. `kmod-fs-ext4` for ext4. Kernel modules must match the running kernel. Check space before adding `luci-app-samba4` and its dependencies.
2. Inspect **System → Mount Points** or run `block info` privately. Identify the disk by UUID, capacity and filesystem. Configure a read-only test mount using the UUID at `/mnt/share` with the option `ro`. Confirm `mount` and `df -h /mnt/share` show the external disk. An empty directory alone is insufficient.
3. In **Services → Network Shares**, bind Samba to trusted LAN only. Share a test directory on that mount. Require an authenticated non-root account with appropriate local read permissions. Turn off guest access and writes. If account setup is unavailable, stop until you can provision a user for your installed Samba version.
4. On Windows try `\\192.168.50.1\Share` with your actual address and share name. Confirm a harmless file opens, writes fail and guest clients cannot reach the share. Keep SMB off WAN.
5. Stop the service before unmounting the disk. If the mount disappears, disable sharing so nothing writes to the underlying internal flash. To reverse, disable Samba and remove only the newly added mount entry.

[Storage reference](https://openwrt.org/docs/guide-user/storage/usb-drives) · [Home](../README.md)
