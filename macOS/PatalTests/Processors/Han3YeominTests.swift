import Testing

@testable import Patal

@Suite("여민 자판 시험", .serialized)
struct Han3YeominTests {
    private func typed(_ keys: String) -> String {
        let processor = HangulProcessor(layout: createLayoutInstance(name: LayoutName.HAN3_YEOMIN))
        var out = ""
        for key in keys {
            processor.rawChar = String(key)
            _ = processor.한글조합()
            if let done = processor.완성 {
                out += done
                processor.clearBuffers()
            }
        }
        processor.clearBuffers()
        return out + processor.flushCommit().joined()
    }

    @Test(
        "옮긴 받침과 겹받침",
        arguments: [
            ("kfw", "각"),
            ("jfa", "알"),
            ("jfd", "앙"),
            ("hfc", "낳"),
            ("kgw", "극"),
            ("jdaw", "읽"),
            ("jfsc", "않"),
            ("uubac", "뚫"),
            ("kfeq", "값"),
            ("jfshtd", "안녕"),
        ])
    func compose(keys: String, expected: String) {
        #expect(typed(keys) == expected)
    }

    @Test("옛 끝소리 ㆆ 은 ㅎ 을 옮긴 글쇠를 따른다")
    func oldJongsung() {
        var layout = createLayoutInstance(name: LayoutName.HAN3_YEOMIN)
        layout.traits = [.아래아]
        #expect(layout.pickJongsung(by: "cf") == 종성.여린히읗.rawValue)
    }
}
