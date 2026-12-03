# GetComicsDL

**English** | [한국어](README_ko.md)

The Flutter desktop app for GetComicsDL on macOS, Windows, and Linux.

[Download and install the desktop app](../../README.md#download-and-install).

## Prerequisites

Install the Flutter SDK and run the following commands from the repository root. For the required SDK version and optional FVM usage, see [Prerequisites in the root README](../../README.md#prerequisites).

```bash
flutter pub get
cd apps/getcomicsdl_app
```

## Running & Building

Run the command for your operating system from the app directory.

| OS | Run App | Release Build |
| --- | --- | --- |
| macOS | `flutter run -d macos` | `flutter build macos --release` |
| Windows | `flutter run -d windows` | `flutter build windows --release` |
| Linux | `flutter run -d linux` | `flutter build linux --release` |

## Widget Tests

```bash
flutter test
```
