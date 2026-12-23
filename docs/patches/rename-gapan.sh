#!/bin/bash
# 팥알(Patal) 포크를 "가판(Gapan)"으로 이름 바꾸기. patim 폴더(Makefile이 있는 곳)에서 실행합니다.
# 줄 번호가 아니라 글자를 찾아 바꾸므로, 다른 패치가 먼저 적용되어 있어도 됩니다.
set -e
[ -f Makefile ] && [ -d macOS/Patal ] || { echo "patim 폴더에서 실행하세요."; exit 1; }

python3 - <<'PY'
import re, io

def edit(path, pairs, must=True):
    s = io.open(path, encoding='utf8').read()
    for old, new, *cnt in pairs:
        n = s.count(old)
        if n == 0:
            if new in s:
                print(f"  (이미 적용) {path}: {old[:40]}")
                continue
            if must:
                raise SystemExit(f"찾지 못함: {path}: {old[:60]}")
            continue
        s = s.replace(old, new)
        print(f"  {path}: {old[:40]} -> {new[:40]}  ({n}곳)")
    io.open(path, 'w', encoding='utf8').write(s)

ID = "kr.or.writer.Gapan"

# 1. 설치 이름표 (번들 ID)
edit("macOS/Patal.xcodeproj/project.pbxproj", [
    ("PRODUCT_BUNDLE_IDENTIFIER = com.soomtong.inputmethod.PatalTests;", f"PRODUCT_BUNDLE_IDENTIFIER = {ID}Tests;"),
    ("PRODUCT_BUNDLE_IDENTIFIER = com.soomtong.inputmethod.Patal;", f"PRODUCT_BUNDLE_IDENTIFIER = {ID};"),
    ('INFOPLIST_KEY_CFBundleDisplayName = "팥알입력기";', 'INFOPLIST_KEY_CFBundleDisplayName = "가판";'),
])

# 2. 입력 소스 ID (같은 ID가 둘이면 충돌) 와 메뉴 막대 글자
edit("macOS/Patal/Info.plist", [
    ("com.soomtong.inputmethod.3-p3", f"{ID}.3-p3"),
    ("com.soomtong.inputmethod.shin3-p2", f"{ID}.shin3-p2"),
    ("com.soomtong.inputmethod.shin3-pcs", f"{ID}.shin3-pcs"),
])
s = io.open("macOS/Patal/Info.plist", encoding='utf8').read()
s2 = s.replace("<string>팥</string>", "<string>가</string>")
if s2 != s:
    io.open("macOS/Patal/Info.plist", "w", encoding='utf8').write(s2); print("  Info.plist: 메뉴 막대 글자 팥 -> 가")
import plistlib; plistlib.load(open("macOS/Patal/Info.plist", "rb")); print("  Info.plist 문법 확인: 정상")

# 3. 코드에서 입력 소스 ID를 읽는 곳 (빠뜨리면 자판이 PCS로 바뀝니다)
edit("macOS/Patal/Util.swift", [
    ("com.soomtong.inputmethod.3-p3", f"{ID}.3-p3"),
    ("com.soomtong.inputmethod.shin3-p2", f"{ID}.shin3-p2"),
    ("com.soomtong.inputmethod.shin3-pcs", f"{ID}.shin3-pcs"),
])

# 4. 눈에 보이는 이름
edit("macOS/Patal/OptionMenu.swift", [
    ('"팥알입력기 v\\(version) (\\(commitHash))"', '"가판 v\\(version) (\\(commitHash))"'),
    ('"팥알입력기 v\\(version)"', '"가판 v\\(version)"'),
    ('versionItem.title = "팥알입력기"', 'versionItem.title = "가판"'),
])
edit("macOS/Resource/ko.lproj/InfoPlist.strings", [
    ('CFBundleName = "팥알입력기";', 'CFBundleName = "가판";'),
    ('CFBundleDisplayName = "팥알 입력기";', 'CFBundleDisplayName = "가판 입력기";'),
    ('"한글 세벌식P"', '"가판 세벌식P"'),
    ('"한글 신세벌식P"', '"가판 신세벌식P2"'),
    ('"한글 신세벌식PCS"', '"가판 신세벌식PCS"'),
])
edit("macOS/Resource/en.lproj/InfoPlist.strings", [
    ('CFBundleName = "Patal InputMethod";', 'CFBundleName = "Gapan";'),
    ('CFBundleDisplayName = "Patal Input Method";', 'CFBundleDisplayName = "Gapan Input Method";'),
    ('"Korean 3P"', '"Gapan 3P"'),
    ('"Korean Shin3P"', '"Gapan Shin3P2"'),
    ('"Korean Shin3PCS"', '"Gapan Shin3PCS"'),
])
for p in ("macOS/Patal/ko.lproj/MainMenu.strings", "macOS/Patal/en.lproj/MainMenu.strings", "macOS/Patal/Base.lproj/MainMenu.xib"):
    edit(p, [("팥알 입력기에 관하여", "가판 입력기에 관하여")])

# 5. 설치 위치 이름 (앱 파일 이름만 Gapan.app으로. 안쪽 실행 파일과 시험은 그대로 Patal)
edit("Makefile", [
    ("APP_ROOT = /Library/Input\\ Methods/Patal.app", "APP_ROOT = /Library/Input\\ Methods/Gapan.app"),
    ("APP_USER = /Users/$(USER)/Library/Input\\ Methods/Patal.app", "APP_USER = /Users/$(USER)/Library/Input\\ Methods/Gapan.app"),
    ("sudo xattr -rd com.apple.quarantine /Library/Input\\ Methods/Patal.app", "sudo xattr -rd com.apple.quarantine /Library/Input\\ Methods/Gapan.app"),
])
edit("script/install.sh", [('APP="/Users/$USER/Library/Input Methods/Patal.app"', 'APP="/Users/$USER/Library/Input Methods/Gapan.app"')])
edit("script/packaging.sh", [
    ('APP="/Library/Input Methods/Patal.app"', 'APP="/Library/Input Methods/Gapan.app"'),
    ('--identifier "com.soomtong.inputmethod.Patal"', f'--identifier "{ID}"'),
])
edit("script/distribute.sh", [
    ('APPID="com.soomtong.inputmethod.Patal"', f'APPID="{ID}"'),
    ('TITLE="팥알 입력기"', 'TITLE="가판 입력기"'),
])

# 6. Readme 맨 위에 출처 밝히기
head = """# 가판 (Gapan)

신세벌식 P2를 바탕으로 옛한글과 더 많은 소리를 담으려는 한글 입력기입니다. 이름은 `자판`에서 따왔습니다.

## 바탕이 된 것

- 입력기 코드: [soomtong/patim](https://github.com/soomtong/patim) (팥알 입력기, BSD 2-Clause, 저작권 YoungTaek Joo)
- 자판 배열: 신광식님의 신세벌식, 팥알님([pat.im](https://pat.im/1231))의 신세벌식 P2와 옛한글 조합 방안
- 원본의 라이선스와 저작권 문구는 `LICENSE.md`에 그대로 있으며, 이 저장소의 모든 복제본에 함께 들어 있어야 합니다.

아래부터는 원본 팥알의 설명입니다.

---

"""
s = io.open("Readme.md", encoding='utf8').read()
if not s.startswith("# 가판"):
    s = head + s
    io.open("Readme.md", "w", encoding='utf8').write(s); print("  Readme.md: 출처 머리말 추가")
PY

echo
echo "끝났습니다. 다음 순서로 확인하세요:"
echo "  1) make test"
echo "  2) make kill; make install-debug"
echo "  3) 시스템 설정 > 키보드 > 입력 소스에서 '가판'을 새로 추가 (팥알은 지우기)"
