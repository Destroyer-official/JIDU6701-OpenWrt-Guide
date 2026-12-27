# Developer lab

**Scope.** Reproduce a package plan and inspect a custom image offline before considering any deployment. This is an optional build exercise on a Linux x86-64 workstation. The Windows helper intentionally rejects custom images. Nothing in this chapter flashes a router.

## Select the right tool

| Goal | Tool | Deliverable |
|---|---|---|
| Check an official release file | Included Python checker | Digest and metadata verdict |
| Choose packages in a firmware image | Official ImageBuilder | Package manifest and candidate images |
| Compile a userspace package | Matching OpenWrt SDK | Package for the correct architecture |
| Change kernel or hardware definitions | Matching OpenWrt source tree | Separate development and board testing project |

The tested target is `mediatek/filogic`. JIDU6701 shares profile `jiorouter_ax6000-jidu6j01` with other board variants. Generic packages use `aarch64_cortex-a53` here. Architecture alone cannot establish kernel-module or firmware compatibility.

## Inspect an official file

Obtain the exact release's `profiles.json` and image from its target directory. From the repository root run:

```text
python tools/check_image.py 25.12.7 profiles.json openwrt-25.12.7-mediatek-filogic-jiorouter_ax6000-jidu6j01-squashfs-sysupgrade.bin
```

This comparison assumes trusted metadata. Verify the signed checksum list separately against trusted release keys. The checker has no device connection. A passing hash alone cannot validate a router.

## ImageBuilder exercise

1. Use a clean, unprivileged Linux workspace without spaces in its path. Obtain the [25.12.7 ImageBuilder and checksums](https://downloads.openwrt.org/releases/25.12.7/targets/mediatek/filogic/). Verify the archive against the signed list. Install the distro prerequisites including make, tar, zstd and Python. First builds require package feeds or a complete local mirror.
2. Use the example below one command at a time. Review `make info` before proceeding. Stop if the profile is absent. Check free disk space and package errors. The example adds LuCI and SQM to a stock profile. Do not embed secrets, private keys, wireless settings or backups.

```sh
tar --zstd -xf openwrt-imagebuilder-25.12.7-mediatek-filogic.Linux-x86_64.tar.zst
cd openwrt-imagebuilder-25.12.7-mediatek-filogic.Linux-x86_64
make info
PROFILE=jiorouter_ax6000-jidu6j01
EXTRAS="luci luci-app-sqm"
make manifest PROFILE="$PROFILE" PACKAGES="$EXTRAS" > planned-packages.txt
cat planned-packages.txt
make image PROFILE="$PROFILE" PACKAGES="$EXTRAS"
ls -lh bin/targets/mediatek/filogic/
sha256sum bin/targets/mediatek/filogic/*jidu6j01*sysupgrade.bin
```

3. Record the exact builder digest, package versions, repository snapshot, command line, manifest and output checksums. A custom digest will differ from the official release. Keep it clearly labelled and separate from the official download.
4. Review generated files and installed package sizes. Keep required wireless firmware and drivers. An oversized or incompatible image is a build failure. Do not bypass validation. Verify functionality on spare supported hardware with an independent recovery plan before recommending changes. This project has not tested this custom build.

## SDK and upstream contributions

For a package change, use the SDK matching the target and release. Pin the feeds and package revision. Work in a disposable tree, start with one package and capture the build log. An example for an existing package present in the SDK is `make package/example/compile V=s` after substituting its actual package path. Check the archive contents and ABI, then test install, service startup, removal and upgrade on a lab router.

For a documentation or driver issue, reproduce on an official image first. Record the exact revision and hardware variant. Compare configurations one variable at a time. Avoid public logs containing identity, keys or network addresses. Follow [OpenWrt contributions](https://openwrt.org/submitting-patches) for upstream work.

[ImageBuilder reference](https://openwrt.org/docs/guide-user/additional-software/imagebuilder) · [Makefile for this release branch](https://github.com/openwrt/openwrt/blob/openwrt-25.12/target/imagebuilder/files/Makefile) · [Project workflow](contributing.md)
