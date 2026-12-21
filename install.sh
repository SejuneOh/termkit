#!/usr/bin/env bash
#
# termkit 한 줄 설치
#
#   curl -fsSL https://raw.githubusercontent.com/SejuneOh/termkit/main/install.sh | bash
#   curl -fsSL .../install.sh | bash -s -- --with-claude --dry-run
#   bash install.sh [옵션]                       # 저장소 checkout 에서 실행하면 그 checkout 을 쓴다
#
# 옵션:
#   --with-claude   ~/.claude 를 저장소의 claude/ 로 연결 (기존 항목은 *.backup-<시각> 으로)
#   --dry-run       아무것도 바꾸지 않고 할 일만 출력
#   --ref <브랜치>  clone 할 브랜치·태그 (기본 main)
#   -h, --help
#
# 환경 변수:
#   TERMKIT_HOME    저장소 위치 (기본 ~/.local/share/termkit, checkout 에서 실행하면 그 checkout)
#   TERMKIT_REPO    clone 주소 (기본 https://github.com/SejuneOh/termkit.git)
#
# 하는 일: git·curl 확인 → 저장소 clone(있으면 그대로) → bin/termkit install
#   (mise 와 mise.toml 의 도구 설치, 설정 링크, 셸에 mise activate, 터미널 설정, 플러그인·Mason, termkit 명령, doctor)
# sudo 는 부르지 않는다. 시스템 패키지가 필요하면 설치 명령을 안내한다.

# termkit checkout 인지
termkit_is_checkout() { [ -n "$1" ] && [ -f "$1/bin/termkit" ] && [ -f "$1/mise.toml" ] && [ -d "$1/nvim" ]; }

# 저장소 위치 규칙 (bin/termkit 도 이 함수를 쓴다). $1 = 실행 중인 checkout (없으면 빈 값)
#   TERMKIT_HOME > 실행 중인 checkout > ~/.config/termkit/home 기록(그 폴더가 checkout 일 때) > ~/.local/share/termkit
termkit_find_home() {
  local rec="${XDG_CONFIG_HOME:-$HOME/.config}/termkit/home" r=""
  if [ -n "${TERMKIT_HOME:-}" ]; then
    printf '%s\n' "${TERMKIT_HOME%/}"
    return 0
  fi
  if termkit_is_checkout "${1:-}"; then
    printf '%s\n' "${1%/}"
    return 0
  fi
  [ -f "$rec" ] && r="$(head -1 "$rec")"
  if termkit_is_checkout "$r"; then
    printf '%s\n' "${r%/}"
    return 0
  fi
  printf '%s\n' "${XDG_DATA_HOME:-$HOME/.local/share}/termkit"
}

# 모든 코드를 함수 안에 두고 마지막 줄에서 부른다.
# curl | bash 일 때 bash 가 스크립트를 끝까지 읽은 뒤 실행하게 해서, 중간 명령이 stdin 을 먹어도 안전하다.
termkit_install_main() {
  set -euo pipefail

  local repo_url="${TERMKIT_REPO:-https://github.com/SejuneOh/termkit.git}"
  local ref="main" dry_run=0
  local pass=()

  while [ $# -gt 0 ]; do
    case "$1" in
      --with-claude) pass+=(--with-claude) ;;
      --dry-run) dry_run=1; pass+=(--dry-run) ;;
      --ref) ref="${2:?--ref 에 브랜치·태그를 주세요}"; shift ;;
      -h | --help)
        sed -n '3,21p' "${BASH_SOURCE[0]:-/dev/null}" 2>/dev/null | sed 's/^# \{0,1\}//' ||
          echo "사용법: install.sh [--with-claude] [--dry-run] [--ref <브랜치>]"
        return 0
        ;;
      *) echo "알 수 없는 옵션: $1" >&2; return 2 ;;
    esac
    shift
  done

  say() { printf '\033[1;34m[termkit]\033[0m %s\n' "$*"; }
  die() { printf '\033[1;31m[termkit]\033[0m %s\n' "$*" >&2; exit 1; }

  # 1. git·curl (sudo 없이는 설치할 수 없으므로 안내만)
  local missing=() c
  for c in git curl; do command -v "$c" >/dev/null 2>&1 || missing+=("$c"); done
  if [ "${#missing[@]}" -gt 0 ]; then
    local hint
    if [ "$(uname -s)" = "Darwin" ]; then
      hint="xcode-select --install   (git), curl 은 macOS 기본 포함"
    elif command -v apt-get >/dev/null 2>&1; then
      hint="sudo apt-get update && sudo apt-get install -y ${missing[*]} ca-certificates"
    elif command -v dnf >/dev/null 2>&1; then
      hint="sudo dnf install -y ${missing[*]}"
    elif command -v pacman >/dev/null 2>&1; then
      hint="sudo pacman -S ${missing[*]}"
    else
      hint="패키지 관리자로 ${missing[*]} 설치"
    fi
    die "${missing[*]} 이(가) 없습니다. 먼저 설치한 뒤 다시 실행하세요: $hint"
  fi

  # 2. 저장소 위치 (termkit_find_home 규칙): 이미 설치했다면 기록된 위치를 다시 쓴다
  local self="${BASH_SOURCE[0]:-}" local_checkout="" target
  if [ -n "$self" ] && [ -f "$self" ]; then
    local_checkout="$(cd "$(dirname "$self")" && pwd)"
    termkit_is_checkout "$local_checkout" || local_checkout=""
  fi
  target="$(termkit_find_home "$local_checkout")"

  local code="$target"
  if [ -f "$target/bin/termkit" ] && [ -f "$target/mise.toml" ]; then
    say "저장소: $target (이미 있음, 그대로 씀)"
  elif [ -e "$target" ] && [ -n "$(ls -A "$target" 2>/dev/null)" ]; then
    die "$target 이(가) 이미 있지만 termkit 저장소가 아닙니다. 옮기거나 TERMKIT_HOME 으로 다른 위치를 주세요."
  elif [ "$dry_run" -eq 1 ]; then
    say "[plan] git clone --depth 1 --branch $ref $repo_url $target"
    # 할 일을 보여 주려고 임시 폴더에 받아 그 코드로 dry-run 한다 (실제 설치 때 경로는 $target)
    code="$(mktemp -d)/termkit"
    git clone --quiet --depth 1 --branch "$ref" "$repo_url" "$code"
    say "(dry-run: 임시 clone $code 로 할 일을 출력. 실제 설치 위치는 $target)"
    target="$code"
  else
    say "저장소 받기: $repo_url ($ref) → $target"
    mkdir -p "$(dirname "$target")"
    git clone --quiet --branch "$ref" "$repo_url" "$target"
  fi

  # 3. 나머지는 저장소의 termkit 이 한다
  TERMKIT_HOME="$target" exec bash "$code/bin/termkit" install ${pass[@]+"${pass[@]}"} </dev/null
}

# bin/termkit 이 위 함수만 쓰려고 읽을 때(TERMKIT_SOURCE_ONLY=1)는 설치하지 않는다
if [ "${TERMKIT_SOURCE_ONLY:-0}" != 1 ]; then termkit_install_main "$@"; fi
