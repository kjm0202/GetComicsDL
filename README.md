# GetComicsDL

**English** | [한국어](README_ko.md)

A **Flutter Desktop App (macOS / Windows primary, Linux supported) + Native Dart CLI** for searching comic posts on `getcomics.org` (`getcomics.info`) and downloading them at high speed—with **per-post or per-file (Part/Vol) selection, select-all, and multi-page batch downloads**.

![GetComicsDL Preview](docs/images/teaser.jpg)

---

## Download and Install

Open the version you want under **Releases** and download the file for your operating system from **Assets**. The desktop packages include the Flutter runtime.

| Operating system | Download | Installation |
| --- | --- | --- |
| macOS | `GetComicsDL-v…-macos.dmg` | Open the disk image and drag **GetComicsDL** to **Applications**. |
| Windows x64 | `GetComicsDL-v…-windows-setup.exe` | Run the installer, then open **GetComicsDL** from the Start menu. |
| Linux x64 | `GetComicsDL-v…-linux.AppImage` | Run `chmod +x <filename>`, then launch the file. |

In **Settings → Software updates**, turn automatic checks on or off, or choose **Check for updates now**. On macOS you can also enable automatic downloads. Choose Install in the update window to install and relaunch the app. On Linux, launch the AppImage from a writable folder. Choose **Install and restart** to download the changed blocks and verify the replacement. In-app updates require Python 3 and OpenSSL 3 or later. The AppImage also supports external AppImageUpdate clients.

> [!NOTE]
> While the macOS build is code-signed, the Windows build is not currently signed, so a security warning may appear when installing or running it.

---

## Project Structure (Dart Pub Workspace)

```text
GetComicsDL/
├── packages/
│   └── getcomicsdl_core/   # Pure Dart core (search API/HTML fallback, post parser, mirror resolver,
│                           # DMCA detector, multi-segment Range downloader, folder organizer, Sembast DB)
└── apps/
    ├── getcomicsdl_cli/    # Native CLI (search / inspect / download / batch / queue / resume / history)
    └── getcomicsdl_app/    # Flutter desktop app (macOS / Windows / Linux)
```

---

## Key Features

- **Search, Flexible Selection & Batch Download**
  - Search and pagination powered by the WordPress REST API (`/wp-json/wp/v2/posts`), with built-in HTML scraping fallback if the API is blocked
  - Per-post tri-state checkboxes + expandable accordions to select or deselect individual files inside bundles/series
  - Select / deselect all currently loaded items (`Cmd+A` / `Ctrl+A`)
  - **Batch Download**: Automatically iterates across all pages of search results for a keyword (e.g., `venom`)—with streaming queue enqueueing, automatic skipping of duplicates and already-completed items across pages, `429`/`5xx` backoff retries, and stop-collecting / cancel-all controls—to bulk-download hundreds of comics
- **Automatic Mirror Fallback & DMCA Handling**
  - Priority order: `Main Server` → `Mirror Server` → `Pixeldrain` → `MediaFire` → `MEGA` (pure Dart `Isolate` AES-128-CTR decryption)
  - Detects not only `404`/`410`/`451` responses, but also **`200 OK` + `text/html` DMCA takedown page traps**, preventing corrupted `.cbz` downloads and automatically falling back to the next mirror
  - Automatically classifies `TeraBox` (login required) and `Zippyshare` (discontinued) links and provides an "Open in Browser" button
- **Multi-Connection Segmented Downloads & Resume**
  - Downloads large files in parallel across up to 8 segments on servers supporting `Accept-Ranges: bytes` (`206 Partial Content`)
  - Automatically downgrades to a single stream if server `429`/`503` throttling is detected
  - Persists per-segment `.part.<idx>` files and `sembast` local DB (`state.db`) state for exact `Range` resume even after pausing or restarting
- **Folder Organization, Duplicate Policy & History**
  - Folder organization modes: `Single Folder` / `By Query` / `By Post` / `By Query + Post` (automatically sanitizes characters forbidden on macOS/Windows and enforces path length limits)
  - Duplicate file policies: `Skip` / `Overwrite` / `Numbered Suffix`
- **Download Completion Notifications**
  - Supports both the desktop app (macOS/Windows/Linux native OS notifications + optional in-app banner when the window is focused) and CLI (`--notify`, `--bell`)
  - Defaults to batch completion summary notifications to avoid notification spam

---

## Prerequisites for CLI

The CLI (`apps/getcomicsdl_cli`) runs on the **Dart runtime** (**Dart SDK `^3.14.0`**).

Install workspace dependencies from the repository root before running `dart run`:

```bash
dart pub get
```

> [!NOTE]
> Because the root [`pubspec.yaml`](pubspec.yaml) is a shared Dart Pub Workspace that also includes the Flutter desktop app (`apps/getcomicsdl_app`), resolving workspace dependencies requires the Flutter SDK (pinned in [`.fvmrc`](.fvmrc), which bundles Dart `3.14.0`). If you use FVM, run `fvm install` at the repository root first and use `fvm dart` instead of `dart` in the commands above and below.

---

## CLI Usage (`apps/getcomicsdl_cli`)

```bash
# 1. Search by keyword
dart run apps/getcomicsdl_cli/bin/getcomics.dart search "batman" --page 1 --limit 20

# 2. Inspect child files and mirror status for a specific post
dart run apps/getcomicsdl_cli/bin/getcomics.dart inspect 412492

# 3. Interactive selection download (supports post numbers and sub-items like 2.1, 2.2)
dart run apps/getcomicsdl_cli/bin/getcomics.dart download "batman" --organize post --segments 4 --notify

# 4. Download all items on the current page
dart run apps/getcomicsdl_cli/bin/getcomics.dart download "batman" --all --out ~/Downloads/Comics --concurrency 3 --segments 4

# 5. Auto-batch download all pages of search results (e.g., bulk-download hundreds of "venom" issues)
dart run apps/getcomicsdl_cli/bin/getcomics.dart batch "venom" --organize query-post --concurrency 3 --segments 4
# Or preview target counts before downloading (--dry-run) / limit page count (--max-pages)
dart run apps/getcomicsdl_cli/bin/getcomics.dart batch "venom" --dry-run
dart run apps/getcomicsdl_cli/bin/getcomics.dart download "venom" --all-pages --max-pages 10

# 6. Check queued/interrupted downloads and resume / view completed history
dart run apps/getcomicsdl_cli/bin/getcomics.dart queue
dart run apps/getcomicsdl_cli/bin/getcomics.dart resume --notify
dart run apps/getcomicsdl_cli/bin/getcomics.dart history --search "batman"
```