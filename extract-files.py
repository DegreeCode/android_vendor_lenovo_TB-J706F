#!/usr/bin/env python3
import argparse
import hashlib
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent
# Archive digest, image directory, super extent, vendor byte offset.
SOURCES = {
    "android12-zui": (
        "5af3271e2c236012ce5888c3bb676cc662bdd47e7e9ad9c0c8fbc50228b3888c",
        "TB-J706F_14.0.280/image", "super_5.img", 0,
    ),
    "android11-row": (
        "45b22e6f9800ed903ac870332d75e8037073712ceea1304758ed3e358f1a51b3",
        "TB-J706F_S630601_230828_ROW_SVC/image", "super_4.img", 2347761664,
    ),
}
# Restore the omitted zero tails for 7-Zip's FAT reader.
VOLUMES = {"BTFM.bin": 67108864, "NON-HLOS.bin": 146800640}


def check(path, expected):
    with path.open("rb") as src:
        digest = hashlib.file_digest(src, "sha256").hexdigest()
    if digest != expected:
        raise ValueError(f"SHA-256 mismatch for {path.name}")


def manifest(profile):
    files = {}
    for line in (ROOT / profile / "proprietary-files.txt").read_text().splitlines():
        digest, source, dest = line.split()
        for path in (source, dest):
            if Path(path).is_absolute() or ".." in Path(path).parts:
                raise ValueError("Invalid manifest path")
        if dest in files:
            raise ValueError(f"Duplicate destination {dest}")
        files[dest] = (source, digest)
    return files


def verify(tree, files):
    if tree.is_symlink() or not tree.is_dir():
        raise ValueError("Missing or linked output directory")
    actual = set()
    for path in tree.rglob("*"):
        if path.is_symlink():
            raise ValueError("Unexpected symlink")
        if not path.is_dir():
            if not path.is_file():
                raise ValueError("Unexpected special file")
            actual.add(path.relative_to(tree).as_posix())
    if actual != set(files):
        raise ValueError("Missing or extra vendor files")
    for dest, (_, digest) in files.items():
        check(tree / dest, digest)


def unpack(archive, directory, members):
    subprocess.run(["7z", "e", "-y", "-o" + str(directory), str(archive), *members],
                   check=True, stdout=subprocess.DEVNULL)


def extract(profile, archive, tmp, files):
    expected, folder, extent, offset = SOURCES[profile]
    check(archive, expected)
    unpack(archive, tmp, [f"{folder}/{name}" for name in (*VOLUMES, extent)])
    image = tmp / extent
    if offset:
        vendor = tmp / "vendor.img"
        with image.open("rb") as src, vendor.open("xb") as dst:
            src.seek(offset)
            shutil.copyfileobj(src, dst, 1024 * 1024)
        image.unlink()
        image = vendor

    for volume, size in VOLUMES.items():
        with (tmp / volume).open("r+b") as disk:
            disk.truncate(size)
        members = ["image/" + src.split("/", 1)[1] for src, _ in files.values()
                   if src.startswith(volume + "/")]
        unpack(tmp / volume, tmp / (volume + ".files"), members)

    debugfs = shutil.which("debugfs") or "/usr/sbin/debugfs"
    tree = tmp / "stage"
    for dest, (source, _) in files.items():
        part, name = source.split("/", 1)
        out = tree / dest
        out.parent.mkdir(parents=True, exist_ok=True)
        if part == "vendor":
            with out.open("xb") as dst:
                subprocess.run([debugfs, "-R", "cat /" + name, image], check=True,
                               stdout=dst, stderr=subprocess.DEVNULL)
        elif part in VOLUMES:
            shutil.copyfile(tmp / (part + ".files") / name, out)
        else:
            raise ValueError("Unknown partition")
    verify(tree, files)
    return tree


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("profile", choices=SOURCES)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--archive", type=Path, help="Factory archive (requires 7z and debugfs)")
    mode.add_argument("--verify", action="store_true", help="Check the extracted file set")
    args = parser.parse_args()
    os.umask(0o077)
    files = manifest(args.profile)
    base = ROOT / "proprietary"
    if base.is_symlink():
        parser.error("Unexpected proprietary symlink")
    target = base / args.profile
    if args.verify:
        verify(target, files)
    else:
        if target.exists() or target.is_symlink():
            parser.error("Output already exists. Use --verify to check it.")
        base.mkdir(exist_ok=True)
        with tempfile.TemporaryDirectory(dir=base) as temp:
            extract(args.profile, args.archive.resolve(strict=True), Path(temp), files).rename(target)
    print(f"{args.profile}: verified {len(files)} files")


if __name__ == "__main__":
    try:
        main()
    except (ValueError, OSError, subprocess.CalledProcessError) as error:
        raise SystemExit(str(error))
