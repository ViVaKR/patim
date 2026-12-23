# World Hangul Extension Notes (Experimental Draft)

- **Target branch:** `feature/old-hangul` (fork of `soomtong/patim`)
- **Upstream PR policy:** Exclude from upstream PRs; keep as local/experimental notes until PUA mappings and rendering are finalized.
- **Prerequisites:** `LayoutTrait.아래아` enabled for extended click chosung and `ㆍ` (`U+119E`) composition.

## 1. Scope & Caveats

- Existing `U+AC00` composition and `make test` regression suites remain untouched by default.
- Click consonants (`ʘ, ǀ, ǃ, ǂ, ǁ`) lack standard Hangul jamo composition slots in Unicode; `U+E001`–`U+E005` are temporary Private Use Area (PUA) mappings for local experimentation.
- Rendering depends on font support; test composition and backspace decomposition at the scalar/string level first.

## 2. Temporary PUA Mapping Table

| IPA | Articulation | Temp PUA | Proposed Keystrokes (Draft) | Notes |
|---|---|---|---|---|
| `ʘ` | Bilabial click | `U+E001` | `;` → `j` → `p` | Separate from `ㅸ` to avoid collisions |
| `ǀ` | Dental click | `U+E002` | `n` + click trigger | |
| `ǃ` | Postalveolar / retroflex click | `U+E003` | `r` + click trigger | |
| `ǂ` | Palatal click | `U+E004` | `j` + click trigger | |
| `ǁ` | Lateral click | `U+E005` | `l` + click trigger | |

## 3. Extended Chosung (`HangulCode.swift`)

```swift
// macOS/Patal/HangulCode.swift (feature/old-hangul experimental draft)
import Foundation

public enum ExtendedChosung: UInt32, Sendable, CaseIterable {
    case bilabialClick = 0xE001
    case dentalClick = 0xE002
    case postalveolarClick = 0xE003
    case palatalClick = 0xE004
    case lateralClick = 0xE005

    public var scalar: UnicodeScalar {
        UnicodeScalar(rawValue)!
    }

    public var character: Character {
        Character(scalar)
    }

    public var ipa: String {
        switch self {
        case .bilabialClick: "ʘ"
        case .dentalClick: "ǀ"
        case .postalveolarClick: "ǃ"
        case .palatalClick: "ǂ"
        case .lateralClick: "ǁ"
        }
    }
}

public extension HangulCode {
    static func extendedChosung(for ipa: String, belowAraeEnabled: Bool) -> ExtendedChosung? {
        guard belowAraeEnabled else { return nil }
        return ExtendedChosung.allCases.first { $0.ipa == ipa }
    }
}

```

## 4. Syllable Buffer & Decomposition (`ExtendedSyllableBuffer.swift`)

```swift
// macOS/Patal/StateMachine/ExtendedSyllableBuffer.swift (feature/old-hangul experimental draft)
import Foundation

public struct ExtendedSyllableBuffer: Sendable, Equatable {
    public var chosung: ExtendedChosung?
    public var jungsung: UnicodeScalar?
    public var jongsung: UnicodeScalar?

    public init(
        chosung: ExtendedChosung? = nil,
        jungsung: UnicodeScalar? = nil,
        jongsung: UnicodeScalar? = nil
    ) {
        self.chosung = chosung
        self.jungsung = jungsung
        self.jongsung = jongsung
    }

    public var isEmpty: Bool {
        chosung == nil && jungsung == nil && jongsung == nil
    }

    public var preeditText: String {
        var out = ""
        if let c = chosung { out.unicodeScalars.append(c.scalar) }
        if let v = jungsung { out.unicodeScalars.append(v) }
        if let f = jongsung { out.unicodeScalars.append(f) }
        return out
    }

    public mutating func appendJungsung(_ vowel: UnicodeScalar, belowAraeEnabled: Bool) -> Bool {
        guard chosung != nil else { return false }
        if vowel == UnicodeScalar(0x119E), !belowAraeEnabled {
            return false
        }
        if jungsung == nil {
            jungsung = vowel
            return true
        }
        return false
    }

    @discardableResult
    public mutating func backspace() -> Bool {
        if jongsung != nil {
            jongsung = nil
            return true
        }
        if jungsung != nil {
            jungsung = nil
            return true
        }
        if chosung != nil {
            chosung = nil
            return false
        }
        return false
    }
}

```

## 5. State Machine Routing (`CompositionStateMachine+Extended.swift`)

```swift
// macOS/Patal/StateMachine/CompositionStateMachine+Extended.swift
import Foundation

public enum ExtendedTransitionResult: Sendable, Equatable {
    case fallbackToStandard
    case composing(preedit: String)
    case commitAndStart(committed: String, preedit: String)
    case cleared
}

public extension CompositionStateMachine {
    func handleExtendedInput(
        click: ExtendedChosung?,
        vowel: UnicodeScalar?,
        belowAraeEnabled: Bool,
        buffer: inout ExtendedSyllableBuffer
    ) -> ExtendedTransitionResult {
        guard belowAraeEnabled else {
            buffer = ExtendedSyllableBuffer()
            return .fallbackToStandard
        }

        if let click {
            if buffer.isEmpty {
                buffer.chosung = click
                return .composing(preedit: buffer.preeditText)
            } else {
                let committed = buffer.preeditText
                buffer = ExtendedSyllableBuffer(chosung: click)
                return .commitAndStart(committed: committed, preedit: buffer.preeditText)
            }
        }

        if let vowel, !buffer.isEmpty {
            if buffer.appendJungsung(vowel, belowAraeEnabled: belowAraeEnabled) {
                return .composing(preedit: buffer.preeditText)
            }
            let committed = buffer.preeditText
            buffer = ExtendedSyllableBuffer()
            return .commitAndStart(committed: committed, preedit: "")
        }

        return .fallbackToStandard
    }

    func handleExtendedBackspace(
        buffer: inout ExtendedSyllableBuffer
    ) -> ExtendedTransitionResult {
        guard !buffer.isEmpty else {
            return .fallbackToStandard
        }
        let stillComposing = buffer.backspace()
        return stillComposing ? .composing(preedit: buffer.preeditText) : .cleared
    }
}

```

## 6. Test Suite Drafts (`PatalTests`)

### Mapping & Uniqueness (`ExtendedClickChosungTests.swift`)

```swift
import Testing
@testable import Patal

@Suite("확장 초성 (흡착음) 테스트")
struct ExtendedClickChosungTests {
    @Test("아래아 옵션이 꺼져 있으면 확장 초성을 반환하지 않는다")
    func extendedChosungDisabledWhenBelowAraeOff() {
        let result = HangulCode.extendedChosung(for: "ʘ", belowAraeEnabled: false)
        #expect(result == nil)
    }

    @Test("아래아 옵션이 켜지면 양순 흡착음(ʘ)이 임시 PUA 초성으로 매핑된다")
    func bilabialClickMapsToPUAWhenBelowAraeOn() {
        let result = HangulCode.extendedChosung(for: "ʘ", belowAraeEnabled: true)
        #expect(result == .bilabialClick)
        #expect(result?.character == Character(UnicodeScalar(0xE001)!))
    }

    @Test("확장 초성 5종의 PUA 코드가 중복되지 않는다")
    func extendedChosungCodePointsAreUnique() {
        let rawValues = ExtendedChosung.allCases.map(\.rawValue)
        #expect(Set(rawValues).count == rawValues.count)
    }
}

```

### Composition & Backspace (`ExtendedClickCompositionTests.swift`)

```swift
import Testing
@testable import Patal

@Suite("확장 초성 결합 및 백스페이스 분해 테스트")
struct ExtendedClickCompositionTests {
    private let a = UnicodeScalar(0x314F)!
    private let araeA = UnicodeScalar(0x119E)!

    @Test("확장 초성 + ㅏ 결합 후 백스페이스로 순차 분해된다")
    func composeWithAAndBackspace() {
        var buf = ExtendedSyllableBuffer(chosung: .bilabialClick)
        #expect(buf.preeditText == "\u{E001}")

        let appended = buf.appendJungsung(a, belowAraeEnabled: true)
        #expect(appended == true)
        #expect(buf.preeditText == "\u{E001}\u{314F}")

        let stillComposing = buf.backspace()
        #expect(stillComposing == true)
        #expect(buf.preeditText == "\u{E001}")

        let hasRemaining = buf.backspace()
        #expect(hasRemaining == false)
        #expect(buf.isEmpty == true)
        #expect(buf.preeditText == "")
    }

    @Test("아래아 옵션이 꺼지면 ㆍ 결합이 거부된다")
    func rejectAraeAWhenOptionOff() {
        var buf = ExtendedSyllableBuffer(chosung: .dentalClick)
        let appended = buf.appendJungsung(araeA, belowAraeEnabled: false)
        #expect(appended == false)
        #expect(buf.preeditText == "\u{E002}")
    }

    @Test("아래아 옵션이 켜지면 ㆍ 결합 및 분해가 동작한다")
    func composeWithAraeAWhenOptionOn() {
        var buf = ExtendedSyllableBuffer(chosung: .lateralClick)
        #expect(buf.appendJungsung(araeA, belowAraeEnabled: true) == true)
        #expect(buf.preeditText == "\u{E005}\u{119E}")

        #expect(buf.backspace() == true)
        #expect(buf.preeditText == "\u{E005}")
    }
}

```

### State Machine Routing (`ExtendedStateMachineRoutingTests.swift`)

```swift
import Testing
@testable import Patal

@Suite("확장 상태머신 분기 및 기존 경로 비침범 테스트")
struct ExtendedStateMachineRoutingTests {
    @Test("아래아 OFF면 확장 입력도 fallbackToStandard로 빠져 기존 경로를 건드리지 않는다")
    func fallbackWhenBelowAraeOff() {
        let machine = CompositionStateMachine()
        var buffer = ExtendedSyllableBuffer()

        let result = machine.handleExtendedInput(
            click: .bilabialClick,
            vowel: nil,
            belowAraeEnabled: false,
            buffer: &buffer
        )

        #expect(result == .fallbackToStandard)
        #expect(buffer.isEmpty)
    }

    @Test("조합 중 새 흡착음이 오면 이전 preedit을 커밋하고 새 초성으로 전환한다")
    func commitPreviousOnNewClick() {
        let machine = CompositionStateMachine()
        var buffer = ExtendedSyllableBuffer(chosung: .dentalClick, jungsung: UnicodeScalar(0x119E))

        let result = machine.handleExtendedInput(
            click: .palatalClick,
            vowel: nil,
            belowAraeEnabled: true,
            buffer: &buffer
        )

        #expect(result == .commitAndStart(committed: "\u{E002}\u{119E}", preedit: "\u{E004}"))
    }

    @Test("빈 버퍼에 백스페이스면 fallbackToStandard를 반환한다")
    func emptyBufferBackspaceFallsBack() {
        let machine = CompositionStateMachine()
        var buffer = ExtendedSyllableBuffer()

        #expect(machine.handleExtendedBackspace(buffer: &buffer) == .fallbackToStandard)
    }
}
```

## 7. `InputController` Integration Notes

* On `.commitAndStart(committed, preedit)`, emit `committed` via `insertText` first, then call `setMarkedText` only if `preedit` is non-empty.
* On `.cleared`, clear marked text explicitly to avoid leftover preedit fragments.

## 8. 구상: 세계의 소리와 IPA

### 걸리는 산

- 코이산 말의 흡착음 `ʘ ǀ ǃ ǂ ǁ`는 대응할 옛 낱자가 없어 새로 만들어야 한다.
- 타아(Taa)어는 자음이 100개가 넘는 것으로 알려져 있다.
- 목젖·인두 소리, 방출음, 성조, 수많은 모음도 체계를 새로 짜야 한다.
- 국제음성기호(IPA)가 이미 이 일을 하고 있으므로 "IPA보다 무엇이 나은가"에 답해야 한다. 조음 위치와 방법이 글자 모양에 드러나는 점이 승부처다.

### 뜻과 현실

- 훈민정음의 뜻은 우선 우리말을 쓰는 백성을 향했다. 다만 정인지 서문은 바람 소리와 학 울음까지 적을 수 있다고 했고 한자음 표기에도 쓰였으니, 세계 표준의 씨앗은 있다.
- 2027년 유엔총회 구상: 총회는 개인이 열 수 없고 회원국을 통해 의제를 올려야 한다.
- 개발 언어 전체를 한글로 바꾸는 표준은 유엔 소관이 아니며 현실성이 낮다.
- Hun 어셈블러의 한글 니모닉처럼 "이렇게도 된다"를 돌아가는 물건으로 보여 주는 것이 가장 설득력 있다.

### 다음 목표

IPA ↔ 확장 한글 대응표와 변환기 시제품을 만든다. 자음표부터 채우면 빈 곳이 한눈에 보인다.


## 9. 구체적이고 실현 가능한 세계 공통어 교체 프로젝트에 대한 생각나는 내용 메모

- 글자와 말은 다르고, 세계 공통어는 글자의 우수함보다 경제·교육·역사의 힘으로 자리 잡기 때문에 몇가지 사전 작업이 필요하다 볼수 있음.
- 어려운 영어 자음은 아래와 같이 간단히 시작해 볼 수 있음.
- 해례의 원래 음가가 아니라 **새로 약속하는 제안**

| 영어 소리 | 후보 | 형편 |
|---|---|---|
| f / v | `ㆄ` / `ㅸ` | 가판에 있음 |
| z | `ㅿ` | 가판에 있음 |
| l (light) | `ᄙ` (ㄹㄹ) | 유니코드에는 있고 가판에는 없음 |
| r (red) | `ᄛ` (가벼운 ㄹ) | 가판에 있음. 혀를 굴리는 r은 또 다른 소리라 따로 정해야 함 |
| θ / ð (think / this) | 마땅한 것이 없음 | 새로운 약속이 필요함 |

- **모음이 더 큰 산.**
    1. ship과 sheep, full과 fool, 힘없는 [ə], 강세를 가려 적어야 함
    2. `ㆍ`를 [ə]에, 방점을 강세에 쓰는 식의 약속을 생각해 볼 수 있음.
    3. **없는 글자를 만드는 것**은 컴퓨터에서는 사설 영역(PUA) 코드와 글꼴로 할 수 있음
    4. 하지만 유니코드 정식 등록은 **실제로 쓰인 증거**가 있어야 함.
    5. 그러므로 있는 자모를 조합해 먼저 만들어 사용하기가 우선함.
    6. 현실적인 목표로는 **"누구나 배우기 쉬운 발음 표기"** 로 진행함.
    7. 인도네시아 찌아찌아어를 한글로 적는 시도처럼, 글자 없는 말을 적는 길도 있음.
- **순서**
    1. 영어 음소 약 44개의 대응표
    2. 가판과 연습장에 넣기
    3. 원어민과 학습자에게 읽혀 보기
