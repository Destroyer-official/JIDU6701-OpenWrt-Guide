"""Build the public archive from a reviewed commit. Keep firmware and reports out."""
import hashlib
from pathlib import Path
import subprocess
import zipfile
import re

ROOT = Path(__file__).resolve().parents[1]


def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT)


def verify_bundled(files):
    """Every vendored installer file must match stock-install/SHA256SUMS.txt."""
    rows = {}
    for line in git("show", "HEAD:stock-install/SHA256SUMS.txt").decode("ascii").splitlines():
        digest, rel = line.split(None, 1)
        if not re.fullmatch(r"[0-9a-f]{64}", digest) or rel.startswith("/") or ".." in rel.split("/"):
            raise ValueError("Bad checksum line")
        rows["stock-install/" + rel] = digest
    bundled = {f for f in files if f.startswith("stock-install/")
               and f not in ("stock-install/SHA256SUMS.txt", "stock-install/NOTICE.md")}
    if set(rows) != bundled:
        raise ValueError("Bundled installer differs from SHA256SUMS.txt")
    for name, digest in rows.items():
        if hashlib.sha256(git("show", "HEAD:" + name)).hexdigest() != digest:
            raise ValueError("Bundled installer hash mismatch: " + name)


def build():
    files = git("show", "HEAD:KIT.txt").decode("ascii").splitlines()
    tracked = set(git("ls-tree", "-r", "--name-only", "HEAD").decode().splitlines())
    public = {f for f in tracked if not f.startswith(".")}
    if set(files) != public or len(files) != len(set(files)):
        raise ValueError("Manifest differs from public Git tree")
    if git("status", "--porcelain", "--untracked-files=no"):
        raise ValueError("Commit reviewed changes before packaging")
    pattern = (r"KIT\.txt|START\.cmd|Stock-Install\.cmd|README\.md|GUIDE\.html|"
               r"(?:docs|tools|tests)/[A-Za-z0-9_-]+\.(?:md|js|css|ps1|py|sh)|"
               r"stock-install/(?:[A-Za-z0-9_.-]+/)*[A-Za-z0-9_.-]+")
    for name in files:
        if (".." in name.split("/") or not re.fullmatch(pattern, name)
                or not git("ls-tree", "HEAD", name).startswith(b"100")):
            raise ValueError("Unexpected entry " + name)
    verify_bundled(files)
    out = ROOT / "dist" / "JIDU6701-Guide.zip"
    out.parent.mkdir(exist_ok=True)
    with zipfile.ZipFile(out, "w") as archive:
        for name in sorted(files):
            data = git("show", "HEAD:" + name)
            if b"\x00" in data or (b"PRIVATE " + b"KEY-----") in data:
                raise ValueError("Unexpected file contents")
            if name.endswith((".ps1", ".cmd")) and not name.startswith("stock-install/"):
                # Vendored upstream files stay byte-identical to SHA256SUMS.txt.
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
