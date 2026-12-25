#!/bin/bash
# 가판의 설치 이름표를 macOS가 알아보는 모양으로 고칩니다. patim 폴더에서 실행하세요.
# kr.or.writer.Gapan  ->  kr.writer.inputmethod.Gapan
set -e
[ -f Makefile ] && [ -d macOS/Patal ] || { echo "patim 폴더에서 실행하세요."; exit 1; }
python3 - <<'PY'
import io, subprocess
OLD, NEW = "kr.or.writer.Gapan", "kr.writer.inputmethod.Gapan"
files = subprocess.run(["grep", "-rIl", OLD, "macOS", "script", "Makefile", "--exclude-dir=build", "--exclude-dir=xcuserdata"],
                       capture_output=True, text=True).stdout.split()
if not files:
    print("바꿀 곳이 없습니다(이미 적용되었거나 rename-gapan.sh 를 먼저 실행하세요).")
for f in files:
    s = io.open(f, encoding="utf8").read()
    io.open(f, "w", encoding="utf8").write(s.replace(OLD, NEW))
    print(f"  {f}: {s.count(OLD)}곳")
PY
echo
echo "다음 순서로 하세요:"
echo "  make test"
echo "  make kill"
echo "  make install-debug"
echo "  (그래도 입력 소스 목록에 안 보이면 로그아웃 후 다시 로그인)"
