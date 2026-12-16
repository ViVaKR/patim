# 패치노트


| 낱자 | 코드 | 글쇠 (제안) |
|---|---|---|
| `ㅸ` | `112B` | `;` → `j` (ㅂ+ㅇ) |
| `ㆄ` | `1157` | `p` → `j` (ㅍ+ㅇ) |

```bash

cd ..
git switch feature/old-hangul
git apply ~/Downloads/old-hangul-sungyeong.patch
make test
```

` [pat.im/1231](https://pat.im/1231)의 규칙과 대조. 
