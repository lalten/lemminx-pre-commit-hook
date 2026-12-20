#!/usr/bin/env python3
"""Pin the LemMinX binaries of a vscode-xml release.

Usage: pin-lemminx.py <vscode-xml release tag>

Sets the version in pyproject.toml to the release's LemMinX version and writes
setup.cfg, which tells setuptools-download which binary to install on which
platform, verified by the SHA-256 of its zip.
"""

import hashlib
import io
import json
import pathlib
import re
import sys
import urllib.request
import zipfile

REPO = "redhat-developer/vscode-xml"
ROOT = pathlib.Path(__file__).resolve().parent.parent

# (installed script name, PEP 508 markers, release asset name without .zip)
PLATFORMS = [
    ("lemminx", ['sys_platform == "linux" and platform_machine == "x86_64"'], "lemminx-linux-x86_64"),
    ("lemminx", ['sys_platform == "linux" and platform_machine == "aarch64"'], "lemminx-linux-aarch_64"),
    ("lemminx", ['sys_platform == "darwin" and platform_machine == "x86_64"'], "lemminx-osx-x86_64"),
    ("lemminx", ['sys_platform == "darwin" and platform_machine == "arm64"'], "lemminx-osx-aarch_64"),
    (
        "lemminx.exe",
        ['sys_platform == "win32" and platform_machine == "AMD64"', 'sys_platform == "win32" and platform_machine == "ARM64"'],
        "lemminx-win32",
    ),
]


def fetch(url: str) -> bytes:
    with urllib.request.urlopen(url) as response:
        return response.read()


def main(tag: str) -> None:
    version = json.loads(fetch(f"https://raw.githubusercontent.com/{REPO}/{tag}/package.json"))["xmlServer"]["version"]

    lines = [
        "# Written by .github/pin-lemminx.py: LemMinX binaries of vscode-xml " + tag,
        "[setuptools_download]",
        "download_scripts =",
    ]
    for script, markers, asset in PLATFORMS:
        url = f"https://github.com/{REPO}/releases/download/{tag}/{asset}.zip"
        data = fetch(url)
        extract_path = asset + pathlib.Path(script).suffix
        names = zipfile.ZipFile(io.BytesIO(data)).namelist()
        if extract_path not in names:
            sys.exit(f"{url} has no {extract_path}, only {names}")
        lines += [f"    [{script}]", "    group = lemminx-binary"]
        lines += [f"    marker = {marker}" for marker in markers]
        lines += [
            f"    url = {url}",
            f"    sha256 = {hashlib.sha256(data).hexdigest()}",
            "    extract = zip",
            f"    extract_path = {extract_path}",
        ]
    (ROOT / "setup.cfg").write_text("\n".join(lines) + "\n")

    pyproject = ROOT / "pyproject.toml"
    text, count = re.subn(r'^version = ".*"$', f'version = "{version}"', pyproject.read_text(), count=1, flags=re.M)
    if count != 1:
        sys.exit("no version line in pyproject.toml")
    pyproject.write_text(text)
    print(f"LemMinX {version} from vscode-xml {tag}")


if __name__ == "__main__":
    main(*sys.argv[1:])
