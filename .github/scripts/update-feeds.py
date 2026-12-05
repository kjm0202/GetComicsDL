"""Sign the Linux update manifest and the macOS and Windows update enclosures."""
import base64
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import tempfile
import xml.etree.ElementTree as ET


def openssl(*args, private_key):
    return subprocess.run(
        ["openssl", *args], input=private_key, capture_output=True, check=True
    ).stdout


def main():
    tag = os.environ["TAG"]
    version, build = re.search(
        r"^version: ([^+\s]+)\+(\d+)$",
        Path("apps/getcomicsdl_app/pubspec.yaml").read_text(), re.MULTILINE
    ).groups()
    if tag != f"v{version}":
        raise ValueError("Release tag and pubspec version differ")
    key = os.environ["UPDATE_PRIVATE_KEY"].encode()
    public_der = openssl("pkey", "-pubout", "-outform", "DER", private_key=key)
    # RFC 8410 SubjectPublicKeyInfo prefix for an Ed25519 public key.
    expected = bytes.fromhex("302a300506032b6570032100") + base64.b64decode(
        os.environ["UPDATE_PUBLIC_KEY"], validate=True
    )
    if len(expected) != 44 or public_der != expected:
        raise ValueError("Release signing key differs from the embedded Ed25519 key")

    image = Path("packages") / f"GetComicsDL-{tag}-linux.AppImage"
    control = image.with_suffix(".AppImage.zsync")
    digest = hashlib.sha256()
    with image.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
    payload = json.dumps({
        "version": version, "sha256": digest.hexdigest(),
        "zsyncSha256": hashlib.sha256(control.read_bytes()).hexdigest(),
    }).encode()
    with tempfile.NamedTemporaryFile() as manifest:
        manifest.write(payload)
        manifest.flush()
        signature = openssl("pkeyutl", "-sign", "-rawin", "-inkey", "/dev/stdin",
                            "-in", manifest.name, private_key=key)
    (image.parent / "appimage-update.json").write_text(json.dumps({
        "payload": base64.b64encode(payload).decode(),
        "signature": base64.b64encode(signature).decode(),
    }))

    ns = "http://www.andymatuschak.org/xml-namespaces/sparkle"
    ET.register_namespace("sparkle", ns)
    for platform, suffix in (("macos", ".dmg"), ("windows", "-setup.exe")):
        package = Path("packages") / f"GetComicsDL-{tag}-{platform}{suffix}"
        signature = openssl(
            "pkeyutl", "-sign", "-rawin", "-inkey", "/dev/stdin", "-in",
            str(package), private_key=key
        )
        rss = ET.Element("rss", version="2.0")
        channel = ET.SubElement(rss, "channel")
        ET.SubElement(channel, "title").text = "GetComicsDL"
        item = ET.SubElement(channel, "item")
        ET.SubElement(item, "title").text = f"GetComicsDL {version}"
        attrs = {
            "url": f"https://github.com/{os.environ['GH_REPO']}/releases/download/{tag}/{package.name}",
            "length": str(package.stat().st_size),
            "type": "application/octet-stream",
            f"{{{ns}}}edSignature": base64.b64encode(signature).decode(),
        }
        if platform == "macos":
            ET.SubElement(item, f"{{{ns}}}version").text = build
            ET.SubElement(item, f"{{{ns}}}shortVersionString").text = version
        else:
            attrs[f"{{{ns}}}version"] = version
            attrs[f"{{{ns}}}installerArguments"] = "/SILENT /SP- /NORESTART /UPDATE=1"
        ET.SubElement(item, "enclosure", attrs)
        ET.indent(rss)
        ET.ElementTree(rss).write(package.parent / f"appcast-{platform}.xml",
                                  encoding="utf-8", xml_declaration=True)


if __name__ == "__main__":
    main()
