#!/usr/bin/env bash
#
# 설치 시험 (CI 와 docker 가 같이 쓴다). 이 checkout 의 코드로 설치하고 점검한다.
#
#   bash test/ci/run.sh
#
# 0. claude 링크 test/ci/claude-links.sh (임시 HOME 에서 ~/.claude 연결 규칙만 확인)
# 1. install.sh   이 checkout 에서 실행 (원격 main 을 받지 않으므로 PR 의 변경이 그대로 시험된다)
# 2. doctor       termkit doctor 종료 코드 0 (경고는 통과, [fail] 만 실패)
# 3. Lazy restore nvim --headless "+Lazy! restore" +qa 가 오류 없이 끝나고 lazy-lock.json 이 바뀌지 않을 것
# 4. nvim 실행    test/ci/nvim-check.lua 로 headless 로 띄워 파일 몇 개를 열고 :messages·stderr 에 오류가 없을 것
#
# 단계 하나가 실패해도 나머지를 끝까지 돌려 한 번에 모두 보이고, 마지막에 하나라도 실패면 종료 코드 1.
# 깨끗한 환경(새 컨테이너·CI 러너)에서 돌린다. 이 기기의 ~/.config, 셸 rc 를 바꾸므로 개발 PC 에서는 돌리지 않는다.
#
# 환경 변수: GITHUB_TOKEN 이 있으면 MISE_GITHUB_TOKEN 으로 넘겨 GitHub API 한도를 피한다.

set -uo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"

# 이 checkout 을 쓰게 한다 (TERMKIT_HOME 이 있으면 install.sh 가 그쪽을 쓴다)
unset TERMKIT_HOME
if [ -n "${GITHUB_TOKEN:-}" ] && [ -z "${MISE_GITHUB_TOKEN:-}" ]; then
  export MISE_GITHUB_TOKEN="$GITHUB_TOKEN"
fi
export PATH="$HOME/.local/bin:${MISE_DATA_DIR:-$DATA_HOME/mise}/shims:$PATH"

# GitHub Actions 면 단계를 접어서 보이게
group() { if [ -n "${GITHUB_ACTIONS:-}" ]; then echo "::group::$*"; else printf '\n######## %s ########\n' "$*"; fi; }
endgroup() { if [ -n "${GITHUB_ACTIONS:-}" ]; then echo "::endgroup::"; fi; }
fail_note() { if [ -n "${GITHUB_ACTIONS:-}" ]; then echo "::error::$*"; else echo "[실패] $*"; fi; }

# 오류로 보는 줄: E123: (Vim 오류), Error (Lua 오류 "Error executing ..." 등), LSP 서버가 죽음
ERR_RE='(^|[^A-Za-z0-9])E[0-9]+:|Error|quit with exit code'

R_LINKS=0 R_INSTALL=0 R_DOCTOR=0 R_RESTORE=0 R_NVIM=0

group "0. claude 링크"
bash "$REPO/test/ci/claude-links.sh" || R_LINKS=$?
endgroup
[ "$R_LINKS" -eq 0 ] || fail_note "claude 링크 시험 실패"

group "1. install.sh ($REPO)"
bash "$REPO/install.sh" || R_INSTALL=$?
endgroup
[ "$R_INSTALL" -eq 0 ] || fail_note "install.sh 종료 코드 $R_INSTALL"

TERMKIT="$HOME/.local/bin/termkit"
if [ ! -x "$TERMKIT" ]; then
  fail_note "termkit 명령이 설치되지 않음 ($TERMKIT)"
  exit 1
fi

group "2. termkit doctor"
"$TERMKIT" doctor || R_DOCTOR=$?
endgroup
[ "$R_DOCTOR" -eq 0 ] || fail_note "termkit doctor 종료 코드 $R_DOCTOR (위 [fail] 줄)"

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

group "3. nvim --headless \"+Lazy! restore\" +qa"
lock="$REPO/nvim/lazy-lock.json"
cp "$lock" "$WORK/lazy-lock.before"
(cd "$WORK" && TERMKIT_NO_AUTO_INSTALL=1 nvim --headless "+Lazy! restore" +qa) >"$WORK/restore.log" 2>&1 || R_RESTORE=$?
if [ "$R_RESTORE" -ne 0 ] || grep -qE "$ERR_RE" "$WORK/restore.log"; then
  cat "$WORK/restore.log"
  fail_note "Lazy restore 가 실패했거나 출력에 오류가 있음 (종료 코드 $R_RESTORE)"
  R_RESTORE=1
else
  tail -5 "$WORK/restore.log"
fi
if ! cmp -s "$lock" "$WORK/lazy-lock.before"; then
  fail_note "Lazy restore 가 nvim/lazy-lock.json 을 바꿈 (설치된 플러그인이 잠금 파일과 다름)"
  diff "$WORK/lazy-lock.before" "$lock" || true
  cp "$WORK/lazy-lock.before" "$lock"
  R_RESTORE=1
fi
echo "플러그인 $(ls "$DATA_HOME/nvim/lazy" 2>/dev/null | wc -l | tr -d ' ')개"
endgroup

group "4. nvim headless 실행 점검 (test/ci/nvim-check.lua)"
mkdir -p "$WORK/files"
printf 'local t = { a = 1 }\nreturn t\n' >"$WORK/files/sample.lua"
printf 'def main():\n    return 1\n' >"$WORK/files/sample.py"
printf 'export const a: number = 1;\n' >"$WORK/files/sample.ts"
printf '# 제목\n\n- 항목\n' >"$WORK/files/sample.md"
printf '#!/usr/bin/env bash\necho hi\n' >"$WORK/files/sample.sh"
printf '{ "a": 1 }\n' >"$WORK/files/sample.json"
printf 'a: 1\n' >"$WORK/files/sample.yaml"
(cd "$WORK/files" && TERMKIT_NO_AUTO_INSTALL=1 nvim --headless -c "luafile $REPO/test/ci/nvim-check.lua" \
  sample.lua sample.py sample.ts sample.md sample.sh sample.json sample.yaml) \
  >"$WORK/nvim.out" 2>"$WORK/nvim.err" || R_NVIM=$?
cat "$WORK/nvim.out"
if [ -s "$WORK/nvim.err" ]; then
  echo "---- stderr ----"
  cat "$WORK/nvim.err"
  echo
fi
if ! grep -q '^NVIM-CHECK 오류' "$WORK/nvim.out"; then
  fail_note "nvim 점검이 끝까지 돌지 않음 (종료 코드 $R_NVIM)"
  R_NVIM=1
elif [ "$R_NVIM" -ne 0 ]; then
  fail_note "nvim 시작·플러그인 로드 중 오류 (NVIM-CHECK-ERROR 줄)"
fi
if grep -qE "$ERR_RE" "$WORK/nvim.err"; then
  fail_note "nvim stderr 에 오류가 있음"
  R_NVIM=1
fi
endgroup

echo
echo "결과: links=$R_LINKS install=$R_INSTALL doctor=$R_DOCTOR restore=$R_RESTORE nvim=$R_NVIM"
[ "$R_LINKS" -eq 0 ] && [ "$R_INSTALL" -eq 0 ] && [ "$R_DOCTOR" -eq 0 ] && [ "$R_RESTORE" -eq 0 ] && [ "$R_NVIM" -eq 0 ]
