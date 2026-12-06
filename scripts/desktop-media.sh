#!/usr/bin/env bash
set -Eeuo pipefail

PROJECT_ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
WALLPAPER_SOURCE="$PROJECT_ROOT/assets/desktop-media/the-frosted-valley.mp4"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/omarchy-dsh-boot-animation"
STATE_FILE="$STATE_DIR/desktop-wallpaper.env"
CURRENT_BACKGROUND_LINK="$HOME/.local/state/omarchy/current/background"

usage() {
  cat <<'EOF'
Usage:
  ./scripts/desktop-media.sh apply   # set the bundled video as the Omarchy wallpaper
  ./scripts/desktop-media.sh restore # restore the previous wallpaper
EOF
}

die() {
  printf 'desktop-media: %s\n' "$*" >&2
  exit 1
}

require_user_session() {
  [[ $EUID -ne 0 ]] || die '请以桌面登录用户运行，不要使用 sudo。'
  [[ -n ${XDG_RUNTIME_DIR:-} ]] || die '未检测到图形会话（XDG_RUNTIME_DIR 为空）。'
  command -v omarchy-theme-bg-set >/dev/null 2>&1 || die '缺少 Omarchy 原生壁纸命令 omarchy-theme-bg-set。'
  [[ -f $WALLPAPER_SOURCE ]] || die "缺少壁纸资源：$WALLPAPER_SOURCE"
}

current_wallpaper() {
  if [[ -L $CURRENT_BACKGROUND_LINK ]]; then
    readlink -f -- "$CURRENT_BACKGROUND_LINK" || true
  fi
}

save_previous_wallpaper() {
  local previous temp
  previous=$(current_wallpaper)
  mkdir -p -- "$STATE_DIR"
  temp="$STATE_FILE.tmp.$$"
  printf 'previous_wallpaper=%q\n' "$previous" > "$temp"
  chmod 600 "$temp"
  mv -f -- "$temp" "$STATE_FILE"
}

apply_wallpaper() {
  require_user_session
  if [[ ! -f $STATE_FILE ]]; then
    save_previous_wallpaper
  fi
  omarchy-theme-bg-set "$WALLPAPER_SOURCE"
  printf '已使用 Omarchy 原生命令设置动态壁纸：%s\n' "$WALLPAPER_SOURCE"
  printf 'Omarchy 原生锁屏会跟随当前壁纸；视频在锁屏上显示静态海报帧。\n'
  printf '恢复之前的壁纸：./scripts/desktop-media.sh restore\n'
}

restore_wallpaper() {
  require_user_session
  [[ -f $STATE_FILE ]] || die "没有保存此前壁纸的记录：$STATE_FILE"
  # This is our own shell-created file with mode 600.
  # shellcheck disable=SC1090
  source "$STATE_FILE"
  if [[ -n ${previous_wallpaper:-} && -f $previous_wallpaper ]]; then
    omarchy-theme-bg-set "$previous_wallpaper"
  else
    die '此前壁纸路径为空或文件已不存在，无法自动恢复。'
  fi
  rm -f -- "$STATE_FILE"
  printf '已恢复此前壁纸：%s\n' "$previous_wallpaper"
}

case ${1:-} in
  apply) apply_wallpaper ;;
  restore) restore_wallpaper ;;
  -h|--help|help) usage ;;
  *) usage >&2; exit 2 ;;
esac
