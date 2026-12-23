# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 프로젝트 개요

가판(Gapan)은 macOS용 한글 입력기로, InputMethodKit 기반의 입력 소스 플러그인이다. Swift로 구현되었으며 세벌식 자판(공세벌 P3, 신세벌 P2, 신세벌 PCS)을 지원한다.

[soomtong/patim](https://github.com/soomtong/patim)(팥알 입력기) 1.6.3(`bcc8566`)의 포크이며, 신세벌 P2에 옛한글·방점·자판표를 더했다. 현재 판은 0.1.0이고 완성도는 약 80%이다.

- 작업 브랜치: `feature/old-hangul` (`main`은 원본 팥알)
- `main`으로 합치기와 원본에 보내는 PR은 나중에 한다. 요청받기 전에는 하지 않는다.
- `LICENSE.md`의 저작권·라이선스 문구(BSD 2-Clause)는 그대로 둔다.

## 이름: Gapan과 Patal

겉으로 보이는 이름만 바꾸었다. 아래 구분을 지키고, `Patal`을 일괄 치환하지 않는다.

| 가판(Gapan)으로 바꾼 것 | `Patal` 그대로인 것 |
|---|---|
| 번들 ID `kr.writer.inputmethod.Gapan` | Xcode 프로젝트·scheme·모듈 (`@testable import Patal`) |
| 입력 소스 ID `….Gapan.3-p3`, `.shin3-p2`, `.shin3-pcs` | 소스 폴더 `macOS/Patal/`, `macOS/PatalTests/` |
| 설치 파일 `Gapan.app` | 빌드 결과 `Patal.app`, 프로세스 이름 `Patal` |
| 화면에 보이는 이름 | 패키지 파일 이름 `PatalInputMethod` |

입력 소스 ID는 `Info.plist`와 `Util.swift`의 `getInputLayoutID`가 일치해야 한다.

## 빌드 및 개발 명령어

```bash
make test            # 테스트 실행 (Apple Silicon 기준)
make test-only CLASS=OldHangulTests   # 테스트 묶음 하나만
make debug           # Debug 빌드 (로깅 활성화)
make build           # Release 빌드
make install-debug   # Debug 빌드 후 ~/Library/Input Methods/Gapan.app 설치
make install         # Release 설치 (script/install.sh, 같은 위치)
make format          # swift-format 정렬 후 swiftlint 검사
make package         # .pkg 패키지 생성
make distribute      # 서명 포함 배포 패키지 생성
make log             # 실시간 로그
make perf-log        # 성능 로그
make remove-user     # 사용자 폴더의 Gapan.app 삭제
make clean           # dist 정리
```

## 아키텍처

### 입력 처리 파이프라인

```
KeyEvent → InputController → KeyCodeMapper → HangulProcessor → CompositionStateMachine → HangulComposer → 출력
```

1. **InputController** (`InputController.swift`, `PatalInputController.swift`): IMKInputController 서브클래스. 클라이언트별 인스턴스 관리와 입력 처리
2. **KeyCodeMapper** (`KeyCodeMapper.swift`): 물리적 키코드 → 문자 변환. QWERTY/Colemak/Dvorak과 무관하게 물리적 키 기준
3. **HangulProcessor** (`HangulProcessor.swift`): CommitState/InputStrategy 관리, 백스페이스, preedit 조정
4. **CompositionStateMachine** (`StateMachine/CompositionStateMachine.swift`): 자소 조합 상태 전이. InputEvent를 받아 TransitionResult 반환
5. **HangulComposer** (`HangulComposer.swift`): 현대 한글을 U+AC00 오프셋으로 조합. 조합할 수 없으면(옛한글 등) 상태머신의 `composeAlternative`가 첫/가/끝 자모를 나열

### 자판 레이아웃

`HangulAutomata` 프로토콜을 구현한다: `Han3P3Layout`, `Han3ShinP2Layout`, `Han3ShinPcsLayout` (`Layouts/`).

`LayoutTrait`으로 동작을 제어한다. 저장된 설정이 없으면 `글자단위삭제`와 `ESC라틴`을 뺀 모든 옵션이 켜진다. **따라서 신세벌 P2의 `아래아`(옛한글)는 기본으로 켜져 있다.**

### 핵심 데이터 타입

- `HangulCode.swift`: 초성/중성/종성/자음/모음 enum
- `InputEvent`, `TransitionResult`, `SyllableBuffer`: `StateMachine/`

## 옛한글 (신세벌 P2)

낱자와 글쇠 전체 표는 `docs/old-hangul.md`에 있다. 첫소리 31개, 끝소리 7개, 방점 2개.

- 글쇠표: `Han3ShinP2.swift`의 `_옛첫소리`, `_옛끝소리`, `_방점`. `has아래아`일 때만 적용
- 여러 글쇠 낱자는 누른 글쇠를 이어 붙인 문자열(`";nk"`)로 찾는다. 중간 단계(`";n"`)에서 조합이 이어지는지 확인한다.
- 글쇠를 새로 정할 때는 상태별 탐색 순서를 확인한다. 첫소리만 있을 때는 중성 → 종성 → 겹첫소리 순이라, 앞선 뜻이 있는 글쇠는 겹첫소리에 닿지 않는다. 예: 첫소리 뒤 `p`는 `ㆍ`
- 방점: `Shift+U` 거성(U+302E), `Shift+Y` 상성(U+302F). `아래아`가 켜져 있으면 같은 글쇠의 기호보다 우선

낱자를 더하는 순서:

1. `HangulCode.swift`의 `초성`/`종성` enum에 코드 추가
2. `Han3ShinP2.swift`의 글쇠표에 추가
3. 종성→초성 전환이 필요하면 `jongsungToChosung` 확인
4. `PatalTests/Processors/OldHangulTests.swift`에 시험 추가
5. `docs/old-hangul.md`, `README.md`, `CHANGELOG.md` 갱신

## 가판에서 더한 화면 기능

`OptionMenu.swift`에 있으며 신세벌 P2에서만 보인다.

- `자판표 보기/닫기`: `KeymapPanel`이 `Layouts/keymap-shin-p2.png`를 띄운다. 입력 중인 앱의 포커스를 가져오지 않아야 한다.
- `타자 연습 (P2)`: https://writer.or.kr/taja 열기

## 소스 코드 위치

- 메인 소스: `macOS/Patal/`
- 테스트: `macOS/PatalTests/`
- 빌드 스크립트: `script/` (`yethangul.sh`는 옛 낱자 발음 듣기용)
- 사용 문서: `README.md`, `CHANGELOG.md`, `docs/`
- 원본 개발 문서: `misc/`
- `docs/patches/`: 지난 작업의 보관본. 이미 코드에 반영되었으므로 다시 적용하지 않는다.

## 남은 일

- 옛 겹홀소리(`ㆇ`, `ㆊ` 등)
- 흡착음 확장(`docs/notes-world-hangul.md`)은 실험 초안이며 앱에 없다. 반영 전에 고칠 것:
  - 제안 글쇠 `;` `j` `p`가 `ㅸ` + `ㆍ`와 겹친다.
  - 시험 초안의 `ㅏ`가 호환 자모 U+314F이다. 조합용은 U+1161.

## 코딩 컨벤션

- swift-format: 라인 120자, 들여쓰기 4칸 (`macOS/.swift-format.json`)
- 성능 핫패스에 `@_optimize(speed)`, `@inline(__always)` 적용
- Swift 6 Sendable 및 async 지원
- 한글 도메인 용어를 코드에 직접 사용 (초성, 중성, 종성, 자음, 모음 등)

## 커밋 규칙

- 원본 규칙을 따른다: 대문자로 시작, 80자 이하, 접두어 없음
