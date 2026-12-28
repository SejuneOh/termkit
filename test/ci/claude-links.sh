#!/usr/bin/env bash
#
# ~/.claude 연결 규칙 시험. 임시 HOME 에서만 돌아 개발 PC 에서도 안전하다.
#
#   bash test/ci/claude-links.sh
#
# skill-hub 가 만든 링크(깨진 것 포함)는 그대로 두고, 그 밖의 것은 백업한 뒤 저장소로 연결하는지 본다.

set -uo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
export HOME="$TMP/home"
unset XDG_CONFIG_HOME XDG_DATA_HOME TERMKIT_HOME

SKILLS="$HOME/.claude/skills"
STORE="$HOME/.local/share/skill-hub/store/repo/skills"
mkdir -p "$SKILLS" "$STORE/readable" "$TMP/elsewhere"
ln -s "$STORE/readable" "$SKILLS/readable"
ln -s "$STORE/pr-draft" "$SKILLS/pr-draft" # 깨진 링크
ln -s "$TMP/elsewhere" "$SKILLS/obsidian"

# 마지막 줄(main 실행)만 빼고 함수를 불러온다
mkdir -p "$TMP/repo/bin"
cp "$SRC/install.sh" "$TMP/repo/"
grep -v '^main "\$@"' "$SRC/bin/termkit" >"$TMP/repo/bin/termkit"
# shellcheck disable=SC1091
. "$TMP/repo/bin/termkit"
REPO="$SRC"
DRY_RUN=0
apply_claude || exit 1

bad=0
expect() { # 이름 링크위치 기대하는 대상
  if [ "$(readlink "$2")" = "$3" ]; then echo "통과: $1"; else echo "실패: $1 ($2 → $(readlink "$2"))"; bad=1; fi
}
expect "skill-hub 링크를 그대로 둠" "$SKILLS/readable" "$STORE/readable"
expect "skill-hub 의 깨진 링크도 그대로 둠" "$SKILLS/pr-draft" "$STORE/pr-draft"
expect "다른 링크는 저장소로 바꿈" "$SKILLS/obsidian" "$SRC/claude/skills/obsidian"
expect "없던 것은 연결함" "$HOME/.claude/hooks" "$SRC/claude/hooks"
n="$(find "$SKILLS" -name '*.backup-*' | wc -l | tr -d ' ')"
if [ "$n" = 1 ]; then echo "통과: 백업은 바꾼 것 하나뿐"; else echo "실패: 백업 $n개"; bad=1; fi
exit "$bad"
