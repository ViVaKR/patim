import Testing

@testable import Patal

@Suite("천지인 세벌식 자판 시험", .serialized)
struct Han3CheonjiinTests {
    /// 글쇠를 차례로 넣고, 확정된 글자와 남은 조합을 이어 돌려준다
    private func typed(_ keys: String) -> String {
        let processor = HangulProcessor(layout: createLayoutInstance(name: LayoutName.HAN3_CHEONJIIN))
        var out = ""
        for key in keys {
            processor.rawChar = String(key)
            if !processor.verifyCombosable(processor.rawChar) {
                out += processor.flushCommit().joined()
                continue
            }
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
        "글쇠 순서대로 글자가 된다",
        arguments: [
            ("mfwirrz.fkrtmvv", "안녕하세요"),
            ("ufquf", "각가"),
            ("uvvuf", "교가"),
            ("uubt", "퀴"),
            ("mvft", "왜"),
            ("mgt", "의"),
            ("iifwwq", "랅"),
            ("ufwwee", "갍"),
            ("mfss", "았"),
            ("Ufc", "깧"),
            ("mfhmfn", "아,아."),
        ])
    func compose(keys: String, expected: String) {
        #expect(typed(keys) == expected)
    }

    @Test("백스페이스는 친 타수만큼 되돌아간다")
    func backspace() {
        let processor = HangulProcessor(layout: createLayoutInstance(name: LayoutName.HAN3_CHEONJIIN))
        for key in ["u", "u", "r", "r"] {
            processor.rawChar = key
            _ = processor.한글조합()
        }
        #expect(processor.getComposed() == "켜")
        _ = processor.applyBackspace()
        #expect(processor.getComposed() == "커")
        _ = processor.applyBackspace()
        #expect(processor.getComposed() == "ㅋ")
        _ = processor.applyBackspace()
        #expect(processor.getComposed() == "ㄱ")
    }
}
