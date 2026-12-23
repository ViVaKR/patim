//
//  Han3Cheonjiin.swift
//  Patal
//
//  천지인 세벌식 (실험)
//

import Foundation

/// 양손 자음을 같은 3x3 순서로 놓고, 두 번 치거나 이어 쳐서 나머지 낱자를 만든다.
///
///     Q ㄱ  W ㄴ  E ㄷ   R ㅓ  T ㅣ      U ㄱ  I ㄴ  O ㄷ
///     A ㅂ  S ㅅ  D ㅈ   F ㅏ  G ㅡ      J ㅂ  K ㅅ  L ㅈ
///     Z ㅇ  X ㅁ  C ㅎ   V ㅗ  B ㅜ      M ㅇ  , ㅁ  . ㅎ
///
/// 왼손은 받침과 홀소리, 오른손은 첫소리. H 는 쉼표, N 은 마침표.
struct Han3CheonjiinLayout: HangulAutomata {
    let availableTraits: Set<LayoutTrait> = [.글자단위삭제, .빠른마침표, .옵션라틴, .ESC라틴]
    var traits: Set<LayoutTrait> = []

    private static let _chosungMap: [String: 초성] = [
        "u": .기역,
        "i": .니은,
        "o": .디귿,
        "j": .비읍,
        "k": .시옷,
        "l": .지읒,
        "m": .이응,
        ",": .미음,
        ".": .히읗,
        "uu": .키읔,
        "ii": .리을,
        "oo": .티긑,
        "jj": .피읖,
        "ll": .치읓,
        "U": .쌍기역,
        "O": .쌍디귿,
        "J": .쌍비읍,
        "K": .쌍시옷,
        "L": .쌍지읒,
    ]
    var chosungMap: [String: 초성] { Self._chosungMap }

    private static let _jungsungMap: [String: 중성] = [
        "r": .어,
        "f": .아,
        "v": .오,
        "t": .이,
        "g": .으,
        "b": .우,
        "rr": .여,
        "ff": .야,
        "vv": .요,
        "bb": .유,
        "ft": .애,
        "rt": .에,
        "fft": .얘,
        "rrt": .예,
        "vf": .와,
        "vft": .왜,
        "vt": .외,
        "br": .워,
        "brt": .웨,
        "bt": .위,
        "gt": .의,
    ]
    var jungsungMap: [String: 중성] { Self._jungsungMap }

    private static let _jongsungMap: [String: 종성] = [
        "q": .기역,
        "w": .니은,
        "e": .디귿,
        "a": .비읍,
        "s": .시옷,
        "d": .지읒,
        "z": .이응,
        "x": .미음,
        "c": .히흫,
        "qq": .키읔,
        "ww": .리을,
        "ee": .티긑,
        "aa": .피읖,
        "dd": .치읓,
        "Q": .쌍기역,
        "S": .쌍시옷,
        "ss": .쌍시옷,
        "qs": .기역시옷,
        "wd": .니은지읒,
        "wc": .니은히읗,
        "wwq": .리을기역,
        "wwx": .리을미음,
        "wwa": .리을비읍,
        "wws": .리을시옷,
        "wwe": .리을티긑,
        "wwee": .리을티긑,
        "wwaa": .리을피읖,
        "wwc": .리을히읗,
        "as": .비읍시옷,
    ]
    var jongsungMap: [String: 종성] { Self._jongsungMap }

    private static let _nonSyllableMap: [String: String] = [
        "h": ",",
        "n": ".",
    ]
    var nonSyllableMap: [String: String] { Self._nonSyllableMap }
}
