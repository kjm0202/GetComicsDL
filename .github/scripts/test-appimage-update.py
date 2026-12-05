"""Exercise the shipped helper against two local releases with the packaged zsync2."""
import base64
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import json
import os
from pathlib import Path
import random
import re
import shutil
import subprocess
import sys
import tempfile
import threading


def run(*args, **kwargs):
    return subprocess.run(args, capture_output=True, check=True, **kwargs).stdout


def smoke(work, updater):
    appdir = work / "AppDir"
    tools = appdir / "update"
    tools.mkdir(parents=True)
    source = Path(__file__).resolve().parents[2] / "apps/getcomicsdl_app/linux/appimage"
    shutil.copy(source / "update.py", tools)
    shutil.copy(source / "AppRun", appdir)
    (tools / "zsync2").symlink_to(updater)
    key = run("openssl", "genpkey", "-algorithm", "ED25519")
    (tools / "public.pem").write_bytes(run("openssl", "pkey", "-pubout", input=key))
    version = "1.1.0"
    name = f"GetComicsDL-v{version}-linux.AppImage"
    artifact = work / name
    # A runnable replacement with many unchanged blocks to reuse locally.
    payload = b'#!/bin/sh\nprintf "%s" "$1" > "$RELAUNCH_LOG"\nexit 0\n'
    artifact.write_bytes(payload + random.Random(43).randbytes(1024 * 1024))
    image = work / "My renamed comic reader.AppImage"
    image.write_bytes(b"0" * len(payload) + artifact.read_bytes()[len(payload):])
    image.chmod(0o751)
    transfer = []

    class Handler(BaseHTTPRequestHandler):
        def do_GET(self):
            if self.path == "/latest/download/appimage-update.json":
                data = (work / "manifest").read_bytes()
            elif self.path == f"/download/v{version}/{name}.zsync":
                data = (work / "control").read_bytes()
            elif self.path == f"/download/v{version}/{name}":
                data = artifact.read_bytes()
            else:
                self.send_error(404)
                return
            interval = self.headers.get("Range")
            if interval:
                match = re.fullmatch(r"bytes=(\d+)-(\d+)", interval)
                if not match:
                    self.send_error(416)
                    return
                start, end = map(int, match.groups())
                end = min(end, len(data) - 1)
                self.send_response(206)
                self.send_header("Content-Range", f"bytes {start}-{end}/{len(data)}")
                data = data[start:end + 1]
            else:
                self.send_response(200)
            if self.path.endswith(".AppImage"):
                transfer.append(len(data))
            self.send_header("Content-Length", str(len(data)))
            self.end_headers()
            self.wfile.write(data)

        def log_message(self, *args):
            pass

    server = ThreadingHTTPServer(("127.0.0.1", 0), Handler)
    threading.Thread(target=server.serve_forever, daemon=True).start()
    base = f"http://127.0.0.1:{server.server_port}"
    try:
        run("zsyncmake", "-u", f"{base}/download/v{version}/{name}",
            "-o", work / "control", artifact)
        # Exercise the production publisher with a disposable release key.
        packages = work / "packages"
        packages.mkdir()
        (packages / name).symlink_to(artifact)
        (packages / (name + ".zsync")).symlink_to(work / "control")
        for suffix in ("macos.dmg", "windows-setup.exe"):
            (packages / f"GetComicsDL-v{version}-{suffix}").write_bytes(b"fixture")
        pubspec = work / "apps/getcomicsdl_app/pubspec.yaml"
        pubspec.parent.mkdir(parents=True)
        pubspec.write_text(f"version: {version}+2\n")
        public = run("openssl", "pkey", "-pubout", "-outform", "DER", input=key)
        run(sys.executable, Path(__file__).with_name("update-feeds.py").resolve(),
            cwd=work, env=dict(os.environ, TAG="v" + version, GH_REPO="example/GetComicsDL",
                               UPDATE_PRIVATE_KEY=key.decode(),
                               UPDATE_PUBLIC_KEY=base64.b64encode(public[-32:]).decode()))
        envelope = json.loads((packages / "appimage-update.json").read_bytes())
        (tools / "config.json").write_text(json.dumps({"base": base, "version": "1.0.0"}))
        helper = tools / "update.py"
        (work / "manifest").write_text(json.dumps(dict(envelope, signature=base64.b64encode(bytes(64)).decode())))
        assert subprocess.run([sys.executable, helper, "check"], capture_output=True).returncode != 0
        (work / "manifest").write_text(json.dumps(envelope))
        assert run(sys.executable, helper, "check").decode().strip() == version
        marker = work / "relaunch"
        runner = appdir / "GetComicsDL"
        runner.write_text('#!/bin/sh\npython3 "$APPDIR/update/update.py" install 1.1.0 || exit 1\nexit 75\n')
        runner.chmod(0o755)
        env = dict(os.environ, APPIMAGE=str(image), APPDIR=str(appdir), RELAUNCH_LOG=str(marker))
        def launch():
            return subprocess.run([appdir / "AppRun", "argument with spaces"], env=env, capture_output=True)
        old = image.read_bytes()
        control = (work / "control").read_bytes()
        (work / "control").write_bytes(control + b"tampered")
        assert launch().returncode != 0 and image.read_bytes() == old and not marker.exists()
        (work / "control").write_bytes(control)
        result = launch()
        assert result.returncode == 0, result.stderr.decode(errors="replace")
        assert image.read_bytes() == artifact.read_bytes()
        assert image.stat().st_mode & 0o777 == 0o751
        assert marker.read_text() == "argument with spaces"
        assert 0 < sum(transfer) < artifact.stat().st_size, transfer
        print(f"Verified delta install and relaunch ({sum(transfer)} bytes fetched)")
    finally:
        server.shutdown()
        server.server_close()


if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as directory:
        smoke(Path(directory), Path(sys.argv[1]).resolve())
