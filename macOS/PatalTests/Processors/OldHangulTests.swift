import Testing

@testable import Patal

@Suite("옛한글 반시옷", .serialized)
struct OldHangulTests {
    var processor: HangulProcessor

    init() {
        let layout = createLayoutInstance(name: LayoutName.HAN3_SHIN_P2)
        processor = HangulProcessor(layout: layout)
        processor.hangulLayout.traits = [.아래아]
    }

    private func type(_ keys: [String]) -> [UInt32] {
        for key in keys {
            processor.rawChar = key
            _ = processor.한글조합()
        }
        return (processor.getComposed() ?? "").unicodeScalars.map { $0.value }
    }

    @Test("첫소리 ㅿ + ㅏ")
    func chosung() {
        #expect(type(["k", "n", "f"]) == [0x1140, 0x1161])
    }

    @Test("끝소리 ㅿ")
    func jongsung() {
        #expect(type(["j", "f", "q", "f"]) == [0x110B, 0x1161, 0x11EB])
    }
}
