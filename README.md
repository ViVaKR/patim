<div align="center">

# 가판 · Gapan

**세 벌의 글쇠, 옛글까지.**

신세벌식 P2를 바탕으로 옛한글을 담아 가는 macOS 한글 입력기

![version](https://img.shields.io/badge/version-0.1.0-c2607e)
![macOS](https://img.shields.io/badge/macOS-12.0%2B-333333)
![license](https://img.shields.io/badge/license-BSD--2--Clause-5b8a6b)

[설치](#-설치) · [자판표](#-자판표) · [옛한글](#-옛한글) · [변경 기록](CHANGELOG.md) · [타자 연습](https://writer.or.kr/taja)

</div>

---

## ✨ 무엇이 다른가

| | |
|---|---|
| **옛 낱자** | 첫소리 32개, 끝소리 7개를 더했습니다. |
| **방점** | 거성과 상성을 `Shift` 한 번으로 찍습니다. |
| **자판표 창** | 글을 쓰면서 곁에 띄워 두고 봅니다. |
| **타자 연습** | 입력 메뉴에서 바로 [훈련장](https://writer.or.kr/taja)으로 갑니다. |

## 📦 설치

Apple Silicon Mac, macOS 12.0 이상, Xcode가 필요합니다.

```bash
git clone https://github.com/ViVaKR/patim.git
cd patim
git switch feature/old-hangul
make test
make install-debug     # ~/Library/Input Methods/Gapan.app
```

**시스템 설정 → 키보드 → 입력 소스 → 편집 → `+` → 한국어**에서 `가판 신세벌식P2`를 더합니다. 목록에 없으면 로그아웃했다가 다시 들어오세요.

<details>
<summary><b>입력 소스 목록에 가판이 안 보일 때</b></summary>

먼저 로그아웃했다가 다시 들어옵니다. 그래도 안 보이면 설치 정보와 로그를 확인합니다.

```bash
plutil -p "$HOME/Library/Input Methods/Gapan.app/Contents/Info.plist" | head -30
log show --last 5m --predicate 'process == "Patal"' | tail -20
```

</details>

## ⌨️ 자판표

![신세벌식 P2 자판표](macOS/Patal/Layouts/keymap-shin-p2.png)

오른손이 첫소리를 열고 왼손이 받침으로 닫습니다. 입력 메뉴의 `자판표 보기/닫기`로도 볼 수 있습니다.

## 📜 옛한글

입력 메뉴의 **아래아** 옵션은 처음부터 켜져 있습니다. 글쇠를 차례로 누릅니다.

| 누르기 | 결과 |
|---|---|
| `;n` `p` `w` | ᄡᆞᆯ |
| `;u` `i` `q` | ᄠᅳᆺ |
| `m` `p` `s` | ᄒᆞᆫ |
| `kn` `f` | ᅀᅡ |

방점은 음절을 먼저 친 뒤에 찍습니다. `Shift+U`는 한 점(거성), `Shift+Y`는 두 점(상성)입니다.

방점은 글꼴이 글자 왼쪽에 붙여 그립니다. 앱이나 글꼴에 따라 떨어져 보이면 `Noto Sans KR`을 써 보세요.

<details>
<summary><b>첫소리 32개 글쇠표</b></summary>

| 낱자 | 글쇠 | 낱자 | 글쇠 | 낱자 | 글쇠 |
|---|---|---|---|---|---|
| ᄔ | `hh` | ᄬ | `;;j` | ᅇ | `jj` |
| ᄛ | `yj` | ᄭ | `nk` | ᅌ | `kj` |
| ᄝ | `ij` | ᄯ | `nu` | ᅎ | `lk` |
| ᄞ | `;k` | ᄲ | `n;` | ᅏ | `lkk` |
| ᄠ | `;u` | ᄼ | `ln` | ᅐ | `kl` |
| ᄡ | `;n` | ᄽ | `lnn` | ᅑ | `kll` |
| ᄢ | `;nk` | ᄾ | `lm` | ᅔ | `ok` |
| ᄣ | `;nu` | ᄿ | `lmm` | ᅕ | `il` |
| ᄧ | `;l` | ᅀ | `kn` | ᅗ | `pj` |
| ᄩ | `;'` | ᅘ | `kmm` | ᅙ | `km` |
| ᄫ | `;j` | ᄙ | `yy` | | |

</details>

<details>
<summary><b>끝소리 7개 글쇠표</b></summary>

| 낱자 | ᇙ | ᇢ | ᇦ | ᇫ | ᇰ | ᇴ | ᇹ |
|---|---|---|---|---|---|---|---|
| 글쇠 | `wdf` | `za` | `ea` | `qf` | `af` | `fa` | `df` |

</details>

> [!NOTE]
> - 아래아를 켜면 `jj`는 `ㅇㅇ`이 아니라 `ᅇ`이 됩니다. 다른 조합도 옛 낱자로 뭉치니, 옛글을 쓰지 않을 때는 꺼 두세요.
> - 한 음절로 보이려면 옛한글 조합을 지원하는 글꼴이 필요합니다.
> - 옛 겹홀소리(`ㆇ`, `ㆊ` 등)는 아직 없습니다.

자세한 코드값은 [옛한글 안내](docs/old-hangul.md)에 있습니다.

## 🏮 왜 "가판"인가

`자판`과 한 글자 차이라 잊히지 않고, `가나다`의 `가`로 시작합니다. 그리고 가판은 누구나 물건을 펼 수 있는 열린 장터입니다. 소리를 계속 보태 가겠다는 뜻을 담았습니다.

> 한 글쇠에는 한 소리를.

긴 이야기는 [세벌의 글쇠](docs/세벌의글쇠.md)에서 읽을 수 있습니다.

## 🛠 개발

| 명령 | 하는 일 |
|---|---|
| `make test` | 시험 돌리기 |
| `make install-debug` | 빌드해서 설치하기 |
| `make log` | 로그 보기 |
| `make remove-user` | 설치한 가판 지우기 |

| 파일 (`macOS/Patal/`) | 맡은 일 |
|---|---|
| `HangulCode.swift` | 자모 목록 |
| `Layouts/Han3ShinP2.swift` | 글쇠와 자모 연결 |
| `StateMachine/CompositionStateMachine.swift` | 글자 조합 |

## 🙏 바탕과 감사

- 입력기 코드: [soomtong/patim](https://github.com/soomtong/patim) 팥알 입력기 ([원본 설명](docs/Readme.patal.md))
- 자판: 신광식님의 신세벌식, 팥알님의 신세벌식 P2와 [옛한글 조합 방안](https://pat.im/1231)

## 📄 라이선스

BSD 2-Clause. 원본 저작권(© YoungTaek Joo)과 라이선스 문구는 [LICENSE.md](LICENSE.md)에 그대로 있습니다.
