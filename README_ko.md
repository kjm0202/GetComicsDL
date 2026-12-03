# GetComicsDL

[English](README.md) | **한국어**

`getcomics.org`(`getcomics.info`)에서 키워드로 만화 게시물을 검색하고, **게시물 단위 또는 합본 내 개별 파일(Part/Vol) 단위로 선택·전체 선택**하여 고속 다운로드하는 **Flutter 데스크톱 앱(macOS / Windows 우선, Linux 지원) + 네이티브 Dart CLI** 모노레포입니다.

---

## 다운로드 및 설치

이 저장소의 **Releases**에서 원하는 버전을 열고 **Assets**에서 운영체제에 맞는 파일을 다운로드하세요. 데스크톱 배포 파일에는 Flutter 런타임이 포함되어 있습니다.

| 운영체제 | 다운로드 파일 | 설치 방법 |
| --- | --- | --- |
| macOS | `GetComicsDL-v…-macos.dmg` | 서명·공증된 디스크 이미지를 열고 **GetComicsDL**을 **Applications(응용 프로그램)** 폴더로 드래그합니다. |
| Windows x64 | `GetComicsDL-v…-windows-setup.exe` | 설치 파일을 실행한 뒤 시작 메뉴에서 **GetComicsDL**을 엽니다. |
| Linux x64 | `GetComicsDL-v…-linux.AppImage` | GTK 3 데스크톱(Ubuntu 22.04 또는 호환 환경)에서 `chmod +x 파일명`으로 실행 권한을 준 뒤 파일을 실행합니다. |

---

## 프로젝트 구조 (Dart Pub Workspace)

```text
GetComicsDL/
├── packages/
│   └── getcomicsdl_core/   # 순수 Dart 코어 (검색 API/HTML 폴백, 본문 파서, 미러 리졸버,
│                         # DMCA 감지기, 멀티 세그먼트 Range 다운로더, 폴더 정리, Sembast DB)
└── apps/
    ├── getcomicsdl_cli/    # 네이티브 CLI (search / inspect / download / queue / resume / history)
    └── getcomicsdl_app/    # Flutter 데스크톱 앱 (macOS / Windows / Linux)
```

---

## 주요 기능

- **검색 & 유연한 선택 + 배치(Batch) 다운로드**
  - WordPress REST API(`/wp-json/wp/v2/posts`) 기반 검색 및 페이지네이션 (API 차단 시 HTML 스크래핑 폴백 내장)
  - 게시물 단위 3-state 체크박스 + 아코디언 펼침으로 합본/시리즈 내 개별 파일 선택·해제
  - 현재 로드된 목록 전체 선택 / 해제 (`Cmd+A` / `Ctrl+A`)
  - **배치 다운로드**: 키워드(예: `venom`) 검색 결과의 모든 페이지를 자동으로 순회(스트리밍 큐 등록, 페이지 간 중복/기완료 항목 자동 스킵, 429/5xx 백오프 재시도, 수집 중단·전체 취소)하며 수백 권의 만화책을 일괄 다운로드
- **미러 자동 폴백 & DMCA 예외 처리**
  - 우선순위: `Main Server` → `Mirror Server` → `Pixeldrain` → `MediaFire` → `MEGA` (순수 Dart `Isolate` AES-128-CTR 복호화)
  - `404`/`410`/`451` 응답뿐만 아니라 **`200 OK` + `text/html` DMCA 삭제 페이지 트랩**까지 감지해 `.cbz` 오저장을 막고 다음 미러로 자동 전환
  - `TeraBox`(로그인 필수) / `Zippyshare`(서비스 종료) 자동 분류 및 브라우저 열기 버튼 제공
- **멀티 커넥션 분할 다운로드 & 이어받기**
  - `Accept-Ranges: bytes`(`206 Partial Content`) 지원 서버에서 대용량 파일을 최대 8개 세그먼트로 병렬 다운로드
  - 서버의 `429`/`503` 제한 감지 시 단일 스트림으로 자동 다운그레이드
  - 세그먼트별 `.part.<idx>` 기록 및 `sembast` 로컬 DB(`state.db`) 영속화로 일시정지·재시작 후에도 정확한 `Range` 이어받기 지원
- **폴더 정리, 중복 방지 & 완료 이력**
  - 폴더 정리 규칙: `단일 폴더` / `검색어별` / `게시물별` / `검색어+게시물별` (macOS/Windows 금지 문자 및 경로 길이 자동 sanitize)
  - 중복 파일 정책: `건너뛰기` / `덮어쓰기` / `번호 붙여 저장`
- **다운로드 완료 알림**
  - 데스크톱 앱(macOS/Windows/Linux 네이티브 알림 + 창 포커스 시 인앱 배너 선택) 및 CLI(`--notify`, `--bell`) 지원
  - 기본값은 배치 완료 요약 알림으로 스팸 방지

---

## 사전 준비

릴리스 빌드에 사용하는 Flutter SDK 버전은 [`.fvmrc`](.fvmrc)에 지정되어 있습니다. Flutter SDK를 설치한 뒤 저장소 루트에서 워크스페이스 의존성을 설치하세요.

```bash
flutter pub get
```

**FVM 사용은 선택 사항입니다.** FVM을 사용한다면 먼저 저장소 루트에서 `fvm install`을 실행하세요. 위 명령과 이후 예제에서 `flutter`는 `fvm flutter`로, `dart`는 `fvm dart`로 실행하세요.

---

## CLI 사용법 (`apps/getcomicsdl_cli`)

```bash
# 1. 키워드 검색
dart run apps/getcomicsdl_cli/bin/getcomics.dart search "batman" --page 1 --limit 20

# 2. 특정 게시물의 하위 파일 및 미러 상태 확인
dart run apps/getcomicsdl_cli/bin/getcomics.dart inspect 412492

# 3. 대화형 선택 다운로드 (게시물 및 2.1, 2.2 같은 하위 파일 지정 가능)
dart run apps/getcomicsdl_cli/bin/getcomics.dart download "batman" --organize post --segments 4 --notify

# 4. 현재 페이지 전체 다운로드
dart run apps/getcomicsdl_cli/bin/getcomics.dart download "batman" --all --out ~/Downloads/Comics --concurrency 3 --segments 4

# 5. 검색 결과 전체 페이지 자동 배치 다운로드 (예: "venom" 수백 권 일괄 다운로드)
dart run apps/getcomicsdl_cli/bin/getcomics.dart batch "venom" --organize query-post --concurrency 3 --segments 4
# 또는 다운로드 전 대상 개수만 미리 집계 (--dry-run) / 페이지 수 제한 (--max-pages)
dart run apps/getcomicsdl_cli/bin/getcomics.dart batch "venom" --dry-run
dart run apps/getcomicsdl_cli/bin/getcomics.dart download "venom" --all-pages --max-pages 10

# 6. 중단된 큐 확인 및 이어받기 / 완료 이력 조회
dart run apps/getcomicsdl_cli/bin/getcomics.dart queue
dart run apps/getcomicsdl_cli/bin/getcomics.dart resume --notify
dart run apps/getcomicsdl_cli/bin/getcomics.dart history --search "batman"
```

### 단일 네이티브 실행 파일 빌드

```bash
dart compile exe apps/getcomicsdl_cli/bin/getcomics.dart -o build/getcomics
./build/getcomics --help
```

---

## Flutter 데스크톱 앱 실행 및 빌드 (`apps/getcomicsdl_app`)

```bash
cd apps/getcomicsdl_app

# macOS 실행 / 빌드
flutter run -d macos
flutter build macos --release

# Windows 실행 / 빌드 (Windows 환경에서 실행)
flutter run -d windows
flutter build windows --release

# Linux 실행 / 빌드 (후순위 지원, Linux 환경에서 실행)
flutter run -d linux
flutter build linux --release
```

---

## 테스트 실행

```bash
# 코어 패키지 단위/통합 테스트
cd packages/getcomicsdl_core && dart test

# CLI 단위 테스트
cd apps/getcomicsdl_cli && dart test

# Flutter 위젯 테스트
cd apps/getcomicsdl_app && flutter test
```
