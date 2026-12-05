"""Check or install a signed GetComicsDL release in a writable AppImage directory."""
import base64
import fcntl
import hashlib
import json
import os
from pathlib import Path
import re
import stat
import subprocess
import sys
import tempfile
from urllib.request import urlopen


def fetch(url, limit):
    with urlopen(url, timeout=20) as response:
        data = response.read(limit + 1)
    if len(data) > limit:
        raise ValueError("Update metadata exceeds its size limit")
    return data


def file_digest(path):
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def release(config, tools, temp):
    envelope = json.loads(fetch(config["base"] + "/latest/download/appimage-update.json", 8192))
    payload = base64.b64decode(envelope["payload"], validate=True)
    (temp / "release").write_bytes(payload)
    (temp / "signature").write_bytes(base64.b64decode(envelope["signature"], validate=True))
    subprocess.run(["openssl", "pkeyutl", "-verify", "-rawin", "-pubin",
                    "-inkey", tools / "public.pem", "-in", temp / "release",
                    "-sigfile", temp / "signature"], check=True, stdout=subprocess.DEVNULL)
    info = json.loads(payload)
    if not re.fullmatch(r"\d+\.\d+\.\d+", info["version"]):
        raise ValueError("Expected a stable release version")
    return info


def run(args):
    tools = Path(__file__).resolve().parent
    config = json.loads((tools / "config.json").read_bytes())
    with tempfile.TemporaryDirectory(prefix="getcomics-release-") as directory:
        info = release(config, tools, Path(directory))
    version = info["version"]
    current, _, prerelease = config["version"].partition("-")
    latest_parts = tuple(map(int, version.split(".")))
    current_parts = tuple(map(int, current.split(".")))
    if latest_parts < current_parts or (latest_parts == current_parts and not prerelease):
        if args != ["check"]:
            raise ValueError("No newer release is available")
        return
    if args == ["check"]:
        print(version)
        return
    if args != ["install", version]:
        raise ValueError("The available release changed. Reopen the app to check again.")

    image = Path(os.environ["APPIMAGE"]).resolve(strict=True)
    image_id = os.environ["GETCOMICSDL_IMAGE_ID"]
    def check_identity():
        status = image.stat()
        if f"{status.st_dev}:{status.st_ino}" != image_id:
            raise ValueError("Another process replaced this AppImage")
        return status.st_mode

    # Serialize cooperating installers without leaving a lock file next to the image.
    directory_fd = os.open(image.parent, os.O_DIRECTORY)
    try:
        fcntl.flock(directory_fd, fcntl.LOCK_EX | fcntl.LOCK_NB)
        check_identity()
        with tempfile.TemporaryDirectory(prefix=".getcomics-update-", dir=image.parent) as directory:
            stage = Path(directory)
            url = f"{config['base']}/download/v{version}/GetComicsDL-v{version}-linux.AppImage"
            control = fetch(url + ".zsync", 8 * 1024 * 1024)
            if hashlib.sha256(control).hexdigest() != info["zsyncSha256"]:
                raise ValueError("Invalid zsync control file")
            (stage / "update.zsync").write_bytes(control)
            candidate = stage / "new.AppImage"
            subprocess.run([tools / "zsync2/AppRun", "--force-update", "-q", "-i", image,
                            "-o", candidate, "-u", url, stage / "update.zsync"],
                           cwd=stage, check=True, stdout=subprocess.DEVNULL, timeout=1800)
            if file_digest(candidate) != info["sha256"]:
                raise ValueError("Downloaded AppImage failed signature verification")
            candidate.chmod(stat.S_IMODE(check_identity()) & 0o777)
            with candidate.open("rb") as stream:
                os.fsync(stream.fileno())
            os.replace(candidate, image)
            os.fsync(directory_fd)
    finally:
        os.close(directory_fd)


if __name__ == "__main__":
    try:
        run(sys.argv[1:])
    except (OSError, ValueError, KeyError, subprocess.SubprocessError) as error:
        sys.exit(str(error))
