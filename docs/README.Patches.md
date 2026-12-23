# 패치노트

## clone

```bash
git clone https://github.com/ViVaKR/patim.git
cd patim
git remote add upstream https://github.com/soomtong/patim.git
git switch -c feature/old-hangul
make test
```

---

## Change Version, text & install

```bash

# 프로젝트 루트
sed -i '' 's/MACOSX_DEPLOYMENT_TARGET = 11\.5;/MACOSX_DEPLOYMENT_TARGET = 12.0;/g' macOS/Patal.xcodeproj/project.pbxproj
git diff --stat
make test

# commit
git commit -am "Raise minimum macOS deployment target to 12.0"

git push -u origin feature/old-hangul

open macOS/Patal.xcodeproj
# ⌘U: 테스트 (make test와 같은 일)
# ⌘B: 빌드
# ⇧⌘O: 파일이나 이름으로 바로 찾기
# ⇧⌘F: 전체 검색

# 맥 터미널 설치
ls "/Library/Input Methods/" ~/"Library/Input Methods/"
make remove-root   # 원본이 /Library 쪽에 있을 때만 (암호 필요)
sudo pkgutil --forget com.soomtong.inputmethod.Patal
make kill
make install-debug # 한번 설치 후엔 .. 만 반복

# 시스템 설정의 키보드 → 입력 소스에서 팥알 자판을 추가하게. 목록에 안 보이면 로그아웃했다가 다시 들어옮

```

**HangulCode.swift** : 자모목록. 옛 낱자
**Layouts/Han3ShinP2.swift** : 어느 글쇠가 어느 자모인지
**StateMachine/CompositionStateMachine.swift**: 글자가 조합되는 심장부일세.
**PatalTests/Processors/Hangul3ShinP2Tests.swift**: 입력과 결과의 예시

---

## patch 1.

```bash
git apply keymap.patch
make test
make install-debug

```

## patch 2. OptionMenu.swift

```bash

# panel.title = ... 줄 아래
panel.backgroundColor = NSColor(red: 0.12, green: 0.09, blue: 0.15, alpha: 1)

```


## patch 3.

옛 낱자로 **`ㅿ`** 를 `old-hangul-bansios.patch`에 담음. 메뉴의 **아래아가 켜져 있을 때만** 동작

| 낱자 | 누르는 글쇠 |
|---|---|
| 첫소리 `ㅿ` | `K` `N` (ㄱ+ㅅ) |
| 끝소리 `ㅿ` | `Q` `F` (받침 ㅅ+ㅍ) |

자판표 작업을 커밋한 뒤에 적용

```bash
git apply old-hangul-bansios.patch
make test
make install-debug
# 아래아를 켜고 `K` `N` `F`를 치면 `ᅀᅡ`가 나와야 함.
```


## patch 4.

```bash
git apply old-hangul-all.patch
make test
make install-debug
```

**아래아를 켜고** 이렇게 치면됨.

| 첫소리 | 글쇠 |
|---|---|
| ㅿ, ㆁ, ㆆ, ㆅ | `KN`, `KJ`, `KM`, `KMM` |
| ᄼ, ᄽ | `LN`, `LNN` |
| ᄾ, ᄿ | `LM`, `LMM` |
| ᅎ, ᅏ, ᅔ | `LK`, `LKK`, `OK` |
| ᅐ, ᅑ, ᅕ | `KL`, `KLL`, `IL` |

| 끝소리 | 글쇠 |
|---|---|
| ㅿ, ㆁ, ㆆ | `QF`, `AF`, `DF` |

- 방점(`Shift+Y`, `Shift+U`),

## patch 5. 방점

| 누르는 글쇠 (아래아 켬) | 방점 |
|---|---|
| `Shift+U` | 한 점 `〮` (거성) |
| `Shift+Y` | 두 점 `〯` (상성) |

```bash
git apply old-hangul-bangjeom.patch
make test
make install-debug
```

**글자를 먼저 치고 방점침.
** 유니코드에서는 방점이 음절 뒤에 저장되고, 화면에서 글자 왼쪽에 붙여 그리는 일은 글꼴이 맡음.
** 앱이나 글꼴에 따라 떨어져 보일 수 있음 : `Noto Sans KR` 추천

아래아를 켠 동안에는 `Shift+Y`, `Shift+U`의 `✕`, `○` 대신 방점이 나오고, 끄면 원래대로.


## 옛 발음

```bash

# zsh shell : bash 는 소스 수정 필요.

chmod +x ./yethangul.sh
./yethangul.sh

# 소리가 이상하면? - 목록확인 후 수정.
say -v '?' | grep -E 'en_US|es_ES|zh_CN'

# 이 부분..
pick() {
    local list name
    list=$(say -v '?' | sed -nE "s/^(.*[^ ]) +$1 +#.*/\1/p")
    shift
    for name in "$@"; do
        # 고품질판이 있으면 먼저
        echo "$list" | grep -m1 -E "^$name .*(Premium|Enhanced|프리미엄|고품질|향상)" && return
        # 없으면 기본판: 이름 뒤에 (언어) 꼬리표가 있어도 허용
        echo "$list" | grep -m1 -E "^$name( \(.*\))?$" && return
    done
}

```
---

## patch 6.

| 낱자 | 코드 | 글쇠 (제안) |
|---|---|---|
| `ㅸ` | `112B` | `;` → `j` (ㅂ+ㅇ) |
| `ㆄ` | `1157` | `p` → `j` (ㅍ+ㅇ) |

```bash

cd ..
git switch feature/old-hangul
git apply old-hangul-sungyeong.patch
make test
```

` [pat.im/1231](https://pat.im/1231)의 규칙과 대조.

**더 들어 볼 옛 낱자** (음가는 학설에 따라 다릅니다)

| 낱자 | 추정·응용 음가 | 예 |
|---|---|---|
| ㆍ (아래아) | [ʌ] 부근 | 제주어 "ᄆᆞᆯ"(말) |
| ㅱ | [w]·[ɱ] 계열 | 한자음 표기 |
| ㅹ | 유성 순경음 | 중국어 음 표기 |
| ᄛ | 가벼운 ㄹ [ɾ] | 해례에 만드는 법이 나옴 |
| 방점 | 높낮이 (거성 1점, 상성 2점) | 중세 국어 성조 |

** 한글의 세계(안도로메다 포함) 공용어화에 걸리는 산**

- **부시먼(코이산) 말의 흡착음** `ʘ ǀ ǃ ǂ ǁ`는 대응할 옛 낱자가 없어 새로 만들어야 함,
- **타아(Taa)** 어는 자음이 100개가 넘는 것으로 알려져 있습니다.
- 목젖·인두 소리, 방출음, 성조, 수많은 모음도 체계를 새로 짜야 함.
- 이미 **국제음성기호(IPA)** 가 이 일을 하고 있어서, "IPA보다 무엇이 나은가"에 답해야 함.
- 조음 위치와 방법이 글자 모양에 드러나는 점이 승부처가 됨.
- **세종대왕의 뜻** 의 서문을 보면 우선 우리말을 쓰는 백성을 향한 것
- 다만 정인지 서문은 바람 소리와 학 울음까지 적을 수 있다고 자랑했고, 한자음 표기에도 쓰였으니 세계 표준 씨앗은 분명히 있음
- **2027년 유엔총회**는... 총회는 개인이 열 수 없고 회원국을 통해 의제를 올려야 함.
- 개발 언어 전체를 한글로 바꾸는 표준도 유엔 소관이 아니고, 현실성이 낮음.
- 대신 Hun 어셈블러의 한글 니모닉처럼 **"이렇게도 된다"를 돌아가는 물건으로 보여 주는 것**이 가장 설득력.
- 목표로는 **IPA ↔ 확장 한글 대응표와 변환기 시제품**을 자음표부터 채우면 어디가 비는지 한눈에 보임.

---

## patch 9. 자판연습, 사이트 링크

- `typing-practice-menu.patch`는 `OptionMenu.swift`의 "자판표 보기/닫기" 바로 아래에 **타자 연습 (P2)** 를 넣는 패치. 신세벌식 P2 자판을 골랐을 때만 보임.

```bash
cd patim
git switch feature/old-hangul
git apply typing-practice-menu.patch
make test
make install-debug
```
---

## patch 8. 옛 한글 추가


**첫소리** (차례로 누르기)

| 낱자 | 글쇠 | 낱자 | 글쇠 |
|---|---|---|---|
| `ᄔ` | `hh` | `ᄧ` | `;l` |
| `ᄛ` | `yj` | `ᄩ` | `;'` |
| `ᄝ` | `ij` | `ᄬ` | `;;j` |
| `ᄞ` | `;k` | `ᄭ` | `nk` |
| `ᄠ` | `;u` | `ᄯ` | `nu` |
| `ᄡ` | `;n` | `ᄲ` | `n;` |
| `ᄢ` | `;nk` | `ᅇ` | `jj` |
| `ᄣ` | `;nu` | | |

**받침:** `ᇢ` `za`, `ᇦ` `ea`, `ᇴ` `fa`, `ᇙ` `wdf`

```bash
git apply ~/Downloads/old-hangul-more.patch
make test
make install-debug
```

- **시험:** 글쇠 겹침은 확인 후, `make test`가 통과하면 커밋.
- **주의:** 아래아 옵션을 켠 상태에서는 `jj`가 `ㅇㅇ`이 아니라 `ᅇ`이 됨.
- `ㅅㄱ`, `ㅂㅅ` 같은 초성체도 한 글자로 뭉치니, 일상에서는 옵션을 끄고 쓰기.
- **글쇠:** 낱자를 이루는 순서대로 누르도록 정한 것임.
- 기존 신세벌식기옛한글 규칙과 다를 수 있으니 [pat.im/1231](https://pat.im/1231)과 대조하기.
- **남은 것:** 유니코드의 옛낱자 전부는 아니고 중세 국어와 한자음 표기 위주로 함.
- 옛 겹홀소리(`ㆇ`, `ㆊ` 등)는 다음에 구현.

- **아래아 옵션을 켜고** 몇 개만 테스트.

| 누르기 | 나와야 할 것 |
|---|---|
| `;n` + `p` + `w` | `ᄡᆞᆯ` (쌀) |
| `;u` + `i` + `q` | `ᄠᅳᆺ` (뜻) |
| `m` + `p` + `s` | `ᄒᆞᆫ` |

한 음절로 모이고, 백스페이스가 자연스럽게 지워지면 성공.


## patch 9. 가판 네이밍

| | 예전 | 새 이름표 |
|---|---|---|
| 번들 ID | `kr.or.writer.Gapan` | `kr.writer.inputmethod.Gapan` |
| 입력 소스 ID | `…Gapan.shin3-p2` | `kr.writer.inputmethod.Gapan.shin3-p2` |

**순서**

```powershell

bash ~/Downloads/fix-gapan-id.sh
make test
make kill

la "$HOME/Library/Input Methods"
rm -rf "$HOME/Library/Input Methods/Patal.app"
make install-debug
```

- 그다음 **시스템 설정 → 키보드 → 입력 소스 → 편집 → `+` → 한국어**에서 `가판 신세벌식P2`가 보이는지 확인
- 안 보이면 로그아웃했다가 다시 들어오기. 재부팅까지는 필요 없음.

- 그래도 안보이면?

```powershell
plutil -p "$HOME/Library/Input Methods/Gapan.app/Contents/Info.plist" | head -30
log show --last 5m --predicate 'process == "Patal"' | tail -20
```

---

## [신 세벌식 타이핑 훈련장](https://writer.or.kr/taja)

## [훈련장 Repo](https://github.com/ViVaKR/writer.or.kr.git)
