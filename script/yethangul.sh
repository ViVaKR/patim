#!/usr/bin/env zsh

# 옛 낱자에 가까운 소리를 외국어 단어로 들어 보기 (macOS 의 say 사용)

command -v say >/dev/null || { echo "macOS 의 say 명령이 필요합니다."; exit 1; }

# pick <언어코드> <선호 음성>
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
# pick() {
#     list=$(say -v '?' | sed -nE "s/^(.*[^ ]) +$1 +#.*/\1/p")
#     echo "$list" | grep -m1 -x "$2" || echo "$list" | head -n 1
# }
# EN=$(pick en_US Samantha)
# ES=$(pick es_ES "Mónica")
# ZH=$(pick zh_CN Tingting)
# pick <언어코드> <선호 음성 정규식>...
# pick() {
#     local list name
#     list=$(say -v '?' | sed -nE "s/^(.*[^ ]) +$1 +#.*/\1/p")
#     shift
#     for name in "$@"; do
#         # 고품질판(괄호 꼬리표)을 먼저, 없으면 기본판
#         echo "$list" | grep -m1 -E "^$name \((Premium|Enhanced|프리미엄|고품질|향상됨)\)$" && return
#         echo "$list" | grep -m1 -E "^$name$" && return
#     done
# }
EN=$(pick en_US Samantha Ava Allison)
ES=$(pick es_ES "M.*nica" Marisol Jorge)
ZH=$(pick zh_CN "Ting.?ting" Lili)

echo "사용 음성: EN=${EN:-없음} / ES=${ES:-없음} / ZH=${ZH:-없음}"

# speak <음성> <단어>
speak() {
    if [ -z "$1" ]; then
        echo "  (이 언어의 음성이 없습니다. 시스템 설정 > 손쉬운 사용에서 음성을 내려받으세요)"
        return
    fi
    say -v "$1" -r 130 "$2"
}

while true; do
    cat <<'MENU'

  1) ㅸ  [β]  스페인어 lobo        (두 입술을 살짝 떼고 내는 ㅂ)
  2) ㅸ  [v]  영어 very / berry    (요즘 외래어 표기 제안)
  3) ㆄ  [f]  영어 fan / pan       (요즘 외래어 표기 제안)
  4) ㅿ  [z]  영어 zoo / Sue
  5) ᄙ  [l]  영어 light / right    (설측음과 r 의 차이, 요즘 표기 제안)
  6) ㆁ  [ŋ]  영어 sing
  7) ㆆ  [ʔ]  영어 uh-oh           (목구멍을 막았다 트는 소리)
  8) ᄼ / ᄾ   중국어 四 (si) / 是 (shi)
  9) ᅎ / ᅐ   중국어 字 (zi) / 至 (zhi)
  q) 끝내기
MENU
read -r "n?번호: " || break
# read -r -p "번호: " n || break # bash

    case "$n" in
        1) speak "$ES" "lobo" ;;
        2) speak "$EN" "very"; speak "$EN" "berry" ;;
        3) speak "$EN" "fan"; speak "$EN" "pan" ;;
        4) speak "$EN" "zoo"; speak "$EN" "Sue" ;;
        5) speak "$EN" "light"; speak "$EN" "right" ;;
        6) speak "$EN" "sing" ;;
        7) speak "$EN" "uh-oh" ;;
        8) speak "$ZH" "四"; speak "$ZH" "是" ;;
        9) speak "$ZH" "字"; speak "$ZH" "至" ;;
        q) break ;;
        *) echo "  1~9 또는 q 를 누르세요." ;;
    esac
done
