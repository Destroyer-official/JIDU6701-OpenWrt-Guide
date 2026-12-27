"""Check a local OpenWrt sysupgrade file against separately obtained profiles.json."""
import argparse
import hashlib
import json
from pathlib import Path
import re

PROFILE = "jiorouter_ax6000-jidu6j01"
BOARD = "jiorouter,ax6000-jidu6j01"


def verify(release, metadata, image):
    if not re.fullmatch(r"[0-9]+\.[0-9]+\.[0-9]+", release):
        raise ValueError("Use a numbered release, for example 25.12.7")
    if metadata["version_number"] != release or metadata["target"] != "mediatek/filogic":
        raise ValueError("Wrong release or target")
    profile = metadata["profiles"][PROFILE]
    if BOARD not in profile["supported_devices"]:
        raise ValueError("Expected board ID missing")
    name = f"openwrt-{release}-mediatek-filogic-{PROFILE}-squashfs-sysupgrade.bin"
    matches = [i for i in profile["images"] if i["type"] == "sysupgrade"
               and i["filesystem"] == "squashfs" and i["name"] == name]
    if len(matches) != 1 or image.name != name:
        raise ValueError("Expected exactly one matching image named " + name)
    record = matches[0]
    if image.stat().st_size != record["size"]:
        raise ValueError("Size mismatch")
    digest = hashlib.sha256()
    with image.open("rb") as stream:
        for block in iter(lambda: stream.read(1048576), b""):
            digest.update(block)
    if digest.hexdigest() != record["sha256"]:
        raise ValueError("SHA-256 mismatch")
    return digest.hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("release")
    parser.add_argument("profiles", type=Path)
    parser.add_argument("image", type=Path)
    args = parser.parse_args()
    try:
        metadata = json.loads(args.profiles.read_text(encoding="utf-8"))
        digest = verify(args.release, metadata, args.image)
    except (OSError, KeyError, TypeError, ValueError) as exc:
        parser.exit(1, f"STOP: {exc}\n")
    print("File matches supplied metadata. SHA-256:", digest)
    print("No hardware or signature check performed. Require the router's own validation.")


if __name__ == "__main__":
    main()
