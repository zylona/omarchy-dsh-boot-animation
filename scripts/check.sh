#!/usr/bin/env bash
set -uo pipefail

PROJECT_ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
passed=0
failed=0

pass() {
  printf '  [通过] %s\n' "$1"
  ((passed += 1))
}

fail() {
  printf '  [缺失] %s\n' "$1"
  ((failed += 1))
}

check_file() {
  local rel=$1 description=$2
  if [[ -f "$PROJECT_ROOT/$rel" ]]; then pass "$description"; else fail "$description（$rel）"; fi
}

check_command() {
  local cmd=$1 description=$2
  if command -v "$cmd" >/dev/null 2>&1; then pass "$description"; else fail "$description（命令 $cmd）"; fi
}

printf 'Omarchy video splash 安装条件检查\n'
printf '项目：%s\n\n' "$PROJECT_ROOT"

check_file VERSION '项目版本文件'
check_file assets/first-frame.gif '首帧 GIF 资源'
check_file assets/harness-splash.webm '启动视频资源'
check_file assets/desktop-media/the-frosted-valley.mp4 '可选动态壁纸资源'
check_file assets/desktop-media/harness-splash_trimmed-8x.mp4 '可选锁屏动画资源'
check_file system/usr/share/omarchy/default/splash/ui/Splash.qml '密码界面模板'
check_file system/usr/share/omarchy/default/splash/ui/shell.qml '解密启动界面模板'
check_file system/usr/share/omarchy/shell/startup-cover.qml '系统启动封面模板'
check_file system/etc/initcpio/install/omarchy-splash 'initcpio hook 模板'

check_command omarchy 'Omarchy 命令'
check_command omarchy-update-boot-splash '启动镜像更新命令'
check_command omarchy-hw-platform 'Omarchy 平台检测命令'
check_command pacman 'pacman 包管理器'
check_command ffmpeg 'FFmpeg 工具'

if command -v omarchy >/dev/null 2>&1; then
  version=$(omarchy version 2>/dev/null | head -n 1)
  if [[ "$version" == 4.6.* ]]; then pass "Omarchy 版本 $version"; else fail "需要 Omarchy 4.6.x，检测到：${version:-未知}"; fi
fi

machine=$(uname -m 2>/dev/null || true)
if [[ "$machine" == x86_64 ]]; then pass "CPU 架构 $machine"; else fail "需要 x86_64，检测到：${machine:-未知}"; fi

if command -v omarchy-hw-platform >/dev/null 2>&1; then
  platform=$(omarchy-hw-platform 2>/dev/null || true)
  if [[ "$platform" == x86 ]]; then pass 'Omarchy 启动平台 x86'; else fail "需要 Omarchy x86 启动平台，检测到：${platform:-未知}"; fi
fi

if command -v pacman >/dev/null 2>&1; then
  for pkg in omarchy quickshell qt6-multimedia qt6-multimedia-ffmpeg; do
    if pacman -Q "$pkg" >/dev/null 2>&1; then pass "系统包 $pkg"; else fail "缺少系统包 $pkg"; fi
  done
fi

if [[ -f /usr/lib/qt6/plugins/imageformats/libqgif.so ]]; then
  pass 'Qt GIF 图片插件'
else
  fail '缺少 Qt GIF 图片插件（/usr/lib/qt6/plugins/imageformats/libqgif.so）'
fi

if [[ -f /etc/initcpio/install/omarchy-splash ]]; then
  pass '系统已安装 omarchy-splash initcpio hook'
else
  fail '系统缺少 /etc/initcpio/install/omarchy-splash'
fi

if [[ -f /etc/mkinitcpio.conf ]] && command -v bash >/dev/null 2>&1; then
  hooks=$(bash -c '
    source /etc/mkinitcpio.conf
    shopt -s nullglob
    for file in /etc/mkinitcpio.conf.d/*.conf; do source "$file"; done
    printf " %s " "${HOOKS[*]}"
  ' 2>/dev/null) || hooks=''
  if [[ " $hooks " == *" omarchy-splash "* ]]; then pass 'mkinitcpio 已启用 omarchy-splash'; else fail 'mkinitcpio HOOKS 未启用 omarchy-splash 或配置不可读'; fi
else
  fail '缺少 /etc/mkinitcpio.conf，无法检查启动 hook 配置'
fi

if command -v ffmpeg >/dev/null 2>&1; then
  if ffmpeg -hide_banner -decoders 2>/dev/null | awk '$2 == "vp9" { found = 1 } END { exit !found }'; then
    pass 'FFmpeg 提供 VP9 解码器'
  else
    fail 'FFmpeg 未报告 VP9 解码器'
  fi
fi

printf '\n结果：%d 项通过，%d 项缺失。\n' "$passed" "$failed"
if (( failed > 0 )); then
  printf '请先补齐缺失条件，再运行 ./scripts/install.sh。\n' >&2
  exit 1
fi
printf '当前设备满足项目安装检查。\n'
