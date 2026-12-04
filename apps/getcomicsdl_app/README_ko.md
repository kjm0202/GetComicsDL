# GetComicsDL

[English](README.md) | **한국어**

GetComicsDL의 macOS, Windows, Linux용 Flutter 데스크톱 앱입니다.

[데스크톱 앱 다운로드 및 설치](../../README_ko.md#다운로드-및-설치)

## 사전 준비

[`.fvmrc`](../../.fvmrc)에 지정된 버전의 Flutter SDK를 설치한 뒤 저장소 루트에서 다음 명령을 실행하세요. FVM을 사용한다면 먼저 저장소 루트에서 `fvm install`을 실행하고 `flutter` 명령 앞에 `fvm`을 붙여 실행하세요.

```bash
flutter pub get
cd apps/getcomicsdl_app
```

## 실행 및 빌드

앱 디렉터리에서 현재 운영체제에 해당하는 명령을 실행하세요.

| 운영체제 | 앱 실행 | 릴리스 빌드 |
| --- | --- | --- |
| macOS | `flutter run -d macos` | `flutter build macos --release` |
| Windows | `flutter run -d windows` | `flutter build windows --release` |
| Linux | `flutter run -d linux` | `flutter build linux --release` |

## 위젯 테스트

```bash
flutter test
```
