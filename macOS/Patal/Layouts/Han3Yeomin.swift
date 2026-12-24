//
//  Han3Yeomin.swift
//  Patal
//
//  가판 여민 (실험): 신세벌식 P2 에서 받침 네 자리를 바꾼 배열
//

import Foundation

/// 첫소리·홀소리·기호는 신세벌식 P2 그대로이고, 받침만 옮긴다.
///
///     글쇠   P2    여민
///      W     ㄹ     ㄱ
///      A     ㅇ     ㄹ
///      D     ㅎ     ㅇ
///      C     ㄱ     ㅎ
///
/// 겹받침과 옛 끝소리도 같은 낱자를 차례로 치므로 글쇠만 바꿔 P2 표에서 찾는다.
struct Han3YeominLayout: HangulAutomata {
    private var base = Han3ShinP2Layout()

    /// 여민의 받침 글쇠 → 같은 낱자가 있는 P2 글쇠
    private static let toP2: [Character: Character] = ["w": "c", "a": "w", "d": "a", "c": "d"]
    /// P2 글쇠 → 여민 글쇠
    private static let fromP2: [Character: Character] = ["c": "w", "w": "a", "a": "d", "d": "c"]

    private static func translate(_ keys: String, _ table: [Character: Character]) -> String {
        String(keys.map { table[$0] ?? $0 })
    }

    var availableTraits: Set<LayoutTrait> { base.availableTraits }
    var traits: Set<LayoutTrait> {
        get { base.traits }
        set { base.traits = newValue }
    }
    var symbolExtensionConfig: SymbolExtensionConfig? { base.symbolExtensionConfig }
    var chosungMap: [String: 초성] { base.chosungMap }
    var jungsungMap: [String: 중성] { base.jungsungMap }
    var nonSyllableMap: [String: String] { base.nonSyllableMap }

    private static let _jongsungMap: [String: 종성] = Dictionary(
        uniqueKeysWithValues: Han3ShinP2Layout().jongsungMap.map { (translate($0.key, fromP2), $0.value) })
    var jongsungMap: [String: 종성] { Self._jongsungMap }

    func pickChosung(by char: String) -> unichar? { base.pickChosung(by: char) }
    func pickJungsung(by char: String) -> unichar? { base.pickJungsung(by: char) }
    func pickJongsung(by char: String) -> unichar? { base.pickJongsung(by: Self.translate(char, Self.toP2)) }
    func pickNonSyllable(by char: String) -> String? { base.pickNonSyllable(by: char) }
}
