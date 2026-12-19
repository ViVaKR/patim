```markdown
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

```[cite: 9, 10, 11, 13, 14]

```
