# 변경 기록

가판(Gapan)의 눈에 띄는 변화를 적습니다.
[soomtong/patim](https://github.com/soomtong/patim) 1.6.3(`bcc8566`)에서 갈라져 나왔습니다.

## [Unreleased]

### 추가

- 실험 자판 `가판 여민`(Gapan Yeomin): P2의 받침 네 자리 변경. 안내 `docs/yeomin.md`
- 실험 자판 `가판 구궁`(Gapan Gugung): 양손 3×3 자음 배열. 안내 `docs/gugung.md`

### 문서

- 설치 문제 해결법과 방점 글꼴 안내를 `README.md`에 옮김
- 옛 낱자의 음가와 `yethangul.sh` 사용법을 `docs/old-hangul.md`에 옮김
- 세계의 소리·IPA 구상을 `docs/notes-world-hangul.md`에 옮기고 깨진 코드 블록을 고침
- `docs/README.Patches.md`를 `docs/patches/archive/`로 옮김

## [0.1.0] - 2026-12-21

"가판"이라는 이름으로 내는 첫 판입니다.

### 추가

**옛한글** (신세벌식 P2, `아래아` 옵션을 켰을 때)

- 첫소리 31개
  - `ㅿ` (`be725af`)
  - `ㆁ ㆆ ㆅ`, 치두음·정치음 (`e1941c6`)
  - `ㅸ ㆄ` (`e7637dd`)
  - `ㅂ`계·`ㅅ`계 겹낱자, `ᄔ ᄛ ᄝ ᄬ ᅇ` (`f4e72f7`)
- 끝소리 7개: `ᇫ ᇰ ᇹ ᇢ ᇦ ᇴ ᇙ`
- 방점: `Shift+U` 거성(`〮`), `Shift+Y` 상성(`〯`) (`021b7f7`)
- 옛한글 조합 시험 `OldHangulTests.swift`

**익히기 도구** (신세벌식 P2)

- 입력 메뉴 `자판표 보기/닫기`: 입력 중인 창의 포커스를 빼앗지 않는 자판표 창
- 입력 메뉴 `타자 연습 (P2)`: [writer.or.kr/taja](https://writer.or.kr/taja) 열기
- `script/yethangul.sh`: 옛 낱자에 가까운 소리를 macOS `say`로 듣기

### 변경

- 이름을 팥알(Patal)에서 **가판(Gapan)** 으로 바꿈
  - 번들 ID: `kr.writer.inputmethod.Gapan`
  - 설치 파일: `Gapan.app` (실행 프로세스 이름은 `Patal` 그대로)
- 판 번호를 0.1.0으로 새로 시작
- 앱의 최소 macOS를 11.5에서 12.0으로 올림
- 자판표 그림의 `Shift+I`, `Shift+O`에 `△`, `※` 표시

### 문서

- 옛한글 낱자·글쇠 안내 `docs/old-hangul.md`
- 작업 기록 `docs/patches/archive/README.Patches.md`, 패치 파일 `docs/patches/`
- Karabiner 설정(Magnet 단축키를 macOS 타일링으로): `docs/patches/archive/karabiner-magnet-to-macos.json`

### 실험 (앱에 들어 있지 않음)

- 흡착음 `ʘ ǀ ǃ ǂ ǁ` 확장 초안 `docs/notes-world-hangul.md`
- 사설 영역(PUA) 코드를 임시로 쓰며, 글쇠와 코드는 정해지지 않음
