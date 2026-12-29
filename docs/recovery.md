# Recovery decisions

Choose the symptom before taking action. Preserve the known working setup, backup files and current power state. A factory reset erases configuration and cannot reinstall Jio firmware.

| Symptom | First action | Stop when |
|---|---|---|
| File fails its checksum or platform check | Cancel. Recheck board, release and official digest. | Any discrepancy persists. Never force or rename a mismatched file. |
| Admin page disconnected during an upgrade | Keep power connected. Wait for normal boot and lease renewal. | You cannot distinguish a running upgrade from a stalled boot. Do not repeat the write. |
| Browser no longer reaches a working router | Connect a single PC to a known LAN jack. Check link, DHCP lease, gateway and saved management address. | The address points to another device or its identity is unexpected. |
| Lost access after a LuCI change | Wait for the rollback timer. Reconnect at the previous address. For an AP use its management address. | No known address responds. Do not guess a flash layout. |
| Router works locally but internet fails | Run **START.cmd → N** (Windows) or the [network check](verification.md). Check association, upstream lease, clock and DNS. Compare a wired client with no fallback. | The issue is upstream. Do not reflash to correct a carrier outage. |
| Configuration restore needed | Check the saved digest and compatibility. Preserve the current archive first. Follow [Restore settings](backups.md). | Archive is from another device or unknown release. |
| Power instability, damaged hardware, no known recovery path | Stop experiments. Seek qualified help for the exact hardware revision. | No approved recovery path is available. |

## Stock conversion recovery limits

Both tested units kept a private stock backup from before flashing. Those backups were never restored, so they are not a verified recovery procedure. If an install from Jio firmware fails, keep power steady, note the exact error and follow the [stock install walkthrough](stock.md) and the notes bundled in `stock-install/` (start with `stock-install/docs/TROUBLESHOOTING.md` and `stock-install/docs/models/JIDU6701.md`). If the Windows menu or installer stops at or after the `writing the idle UBI slot` line, the spare slot may already hold OpenWrt even when an error message says the slot was not written; do not retry the flash or cut power. Do not force an image, use the Jio web uploader, or write another unit's partitions.

## A rehearsal that does not touch flash

1. Save an encrypted backup using option **5** on a working router. Use **8** to locate it.
2. On a trusted PC with protected storage, use **7** to export a temporary private archive. This can expose passwords locally. Skip this step on shared PCs.
3. Run `tar.exe -tzf "path-to-archive.tar.gz"` privately. Confirm the files described in [Backups](backups.md). Check the digest of a second protected copy. Record whether both match.
4. Keep a recoverable encrypted copy separate from the original Windows profile. Remove unnecessary plaintext copies. This rehearsal checks that you can retrieve files. It does not test restoration, boot or factory recovery.

## What to record for support

Privately note the last confirmed action, elapsed time, power and LED behavior, link status and whether the PC received a lease. For a public report share only the model, release, layout and sanitized symptoms. For original equipment support use [Jio support](https://www.jio.com/help/contact-us).

[Verification](verification.md) · [Home](../README.md)
