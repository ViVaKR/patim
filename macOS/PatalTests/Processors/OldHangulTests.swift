import Testing

@testable import Patal

@Suite("옛한글 조합", .serialized)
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

    @Test(
        "추가 첫소리 조합",
        arguments: [
            (";j", UInt32(0x112B)),
            ("pj", UInt32(0x1157)),
            ("kn", UInt32(0x1140)),
            ("kj", UInt32(0x114C)),
            ("km", UInt32(0x1159)),
            ("kmm", UInt32(0x1158)),
            ("ln", UInt32(0x113C)),
            ("lnn", UInt32(0x113D)),
            ("lm", UInt32(0x113E)),
            ("lmm", UInt32(0x113F)),
            ("lk", UInt32(0x114E)),
            ("lkk", UInt32(0x114F)),
            ("kl", UInt32(0x1150)),
            ("kll", UInt32(0x1151)),
            ("ok", UInt32(0x1154)),
            ("il", UInt32(0x1155)),
        ])
    mutating func allChosung(keys: String, code: UInt32) {
        #expect(type(keys.map { String($0) } + ["f"]) == [code, 0x1161])
    }

    @Test(
        "추가 끝소리 조합",
        arguments: [
            ("qf", UInt32(0x11EB)),
            ("af", UInt32(0x11F0)),
            ("df", UInt32(0x11F9)),
        ])
    mutating func allJongsung(keys: String, code: UInt32) {
        #expect(type(["j", "f"] + keys.map { String($0) }) == [0x110B, 0x1161, code])
    }

    @Test("방점은 음절 뒤에 붙는다", arguments: [("Y", "\u{302F}"), ("U", "\u{302E}")])
    func toneMark(key: String, mark: String) {
        _ = type(["j", "f"])
        processor.rawChar = key
        #expect(processor.flushCommit() == ["아", mark])
    }
}
