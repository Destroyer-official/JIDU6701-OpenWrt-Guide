"""Build the public archive from a reviewed commit. Keep firmware and reports out."""
import hashlib
from pathlib import Path
import subprocess
import zipfile
import re

ROOT = Path(__file__).resolve().parents[1]


def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT)


def build():
    files = git("show", "HEAD:KIT.txt").decode("ascii").splitlines()
    tracked = set(git("ls-tree", "-r", "--name-only", "HEAD").decode().splitlines())
    public = {f for f in tracked if not f.startswith(".")}
    if set(files) != public or len(files) != len(set(files)):
        raise ValueError("Manifest differs from public Git tree")
    if git("status", "--porcelain", "--untracked-files=no"):
        raise ValueError("Commit reviewed changes before packaging")
    pattern = r"KIT\.txt|START\.cmd|README\.md|GUIDE\.html|(?:docs|tools|tests)/[A-Za-z0-9_-]+\.(?:md|js|css|ps1|py|sh)"
    for name in files:
        if not re.fullmatch(pattern, name) or not git("ls-tree", "HEAD", name).startswith(b"100"):
            raise ValueError("Unexpected entry " + name)
    out = ROOT / "dist" / "JIDU6701-Guide.zip"
    out.parent.mkdir(exist_ok=True)
    with zipfile.ZipFile(out, "w") as archive:
        for name in sorted(files):
            data = git("show", "HEAD:" + name)
            if b"\x00" in data or (b"PRIVATE " + b"KEY-----") in data:
                raise ValueError("Unexpected file contents")
            if name.endswith((".ps1", ".cmd")):
                data = data.replace(b"\r\n", b"\n").replace(b"\n", b"\r\n")
            entry = zipfile.ZipInfo(name, date_time=(2026, 1, 1, 0, 0, 0))
            entry.create_system = 3
            entry.external_attr = 0o100644 << 16
            archive.writestr(entry, data)
    with zipfile.ZipFile(out) as archive:
        if archive.testzip() or set(archive.namelist()) != public:
            raise ValueError("ZIP verification failed")
    print(hashlib.sha256(out.read_bytes()).hexdigest(), out.name)


if __name__ == "__main__":
    build()
