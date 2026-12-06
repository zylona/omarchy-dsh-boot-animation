#!/usr/bin/env bash
set -Eeuo pipefail

PROJECT_ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
STATE_ROOT=/var/lib/omarchy-video-splash
ORIGINAL_BACKUP="$STATE_ROOT/original"

TARGETS=(
  /usr/share/omarchy/default/splash/ui/Splash.qml
  /usr/share/omarchy/default/splash/ui/shell.qml
  /usr/share/omarchy/default/splash/ui/first-frame.gif
  /usr/share/omarchy/default/splash/ui/splash.webm
  /usr/share/omarchy/shell/startup-cover.qml
  /etc/initcpio/install/omarchy-splash
)

die() {
  printf 'omarchy-video-splash: %s\n' "$*" >&2
  exit 1
}

require_root() {
  (( EUID == 0 )) || die "请在项目根目录运行：sudo ./scripts/$(basename -- "$0")"
}

capture_snapshot() {
  local snapshot=$1 target rel destination
  mkdir -p "$snapshot"
  : > "$snapshot/.missing"
  for target in "${TARGETS[@]}"; do
    rel=${target#/}
    destination="$snapshot/$rel"
    if [[ -e "$target" || -L "$target" ]]; then
      mkdir -p "$(dirname -- "$destination")"
      cp -a -- "$target" "$destination"
    else
      printf '%s\n' "$rel" >> "$snapshot/.missing"
    fi
  done
}

restore_snapshot() {
  local snapshot=$1 target rel saved
  [[ -d "$snapshot" ]] || die "备份不存在：$snapshot"
  for target in "${TARGETS[@]}"; do
    rel=${target#/}
    saved="$snapshot/$rel"
    if [[ -e "$saved" || -L "$saved" ]]; then
      rm -f -- "$target"
      mkdir -p "$(dirname -- "$target")"
      cp -a -- "$saved" "$target"
    elif [[ -f "$snapshot/.missing" ]] && grep -Fqx -- "$rel" "$snapshot/.missing"; then
      rm -f -- "$target"
    fi
  done
}

save_original_snapshot() {
  local temp
  if [[ -f "$ORIGINAL_BACKUP/.complete" ]]; then
    return
  fi
  mkdir -p "$STATE_ROOT"

  if project_matches_installed_files; then
    adopt_legacy_backup || die "当前文件已是本项目版本，但未找到可导入的原始备份；为避免把定制版误作原始版，停止安装"
    return
  fi

  temp="$STATE_ROOT/original.tmp.$$"
  rm -rf -- "$temp"
  capture_snapshot "$temp"
  touch "$temp/.complete"
  rm -rf -- "$ORIGINAL_BACKUP"
  mv -- "$temp" "$ORIGINAL_BACKUP"
}

project_matches_installed_files() {
  local spec source target
  for spec in \
    "$PROJECT_ROOT/system/usr/share/omarchy/default/splash/ui/Splash.qml|/usr/share/omarchy/default/splash/ui/Splash.qml" \
    "$PROJECT_ROOT/system/usr/share/omarchy/default/splash/ui/shell.qml|/usr/share/omarchy/default/splash/ui/shell.qml" \
    "$PROJECT_ROOT/assets/first-frame.gif|/usr/share/omarchy/default/splash/ui/first-frame.gif" \
    "$PROJECT_ROOT/assets/harness-splash.webm|/usr/share/omarchy/default/splash/ui/splash.webm" \
    "$PROJECT_ROOT/system/usr/share/omarchy/shell/startup-cover.qml|/usr/share/omarchy/shell/startup-cover.qml" \
    "$PROJECT_ROOT/system/etc/initcpio/install/omarchy-splash|/etc/initcpio/install/omarchy-splash"; do
    source=${spec%%|*}
    target=${spec#*|}
    [[ -f "$source" && -f "$target" ]] || return 1
    cmp -s -- "$source" "$target" || return 1
  done
}

adopt_legacy_backup() {
  local legacy_root=/var/lib/omarchy-video-splash-backup
  local candidate temp target rel line complete
  [[ -d "$legacy_root" ]] || return 1

  for candidate in "$legacy_root"/*; do
    [[ -d "$candidate" && -f "$candidate/missing.list" ]] || continue
    temp="$STATE_ROOT/original.import.$$"
    rm -rf -- "$temp"
    mkdir -p "$temp"
    cp -a -- "$candidate/." "$temp/"
    : > "$temp/.missing"
    while IFS= read -r line; do
      [[ -n "$line" ]] || continue
      rel=${line#/}
      for target in "${TARGETS[@]}"; do
        [[ "$rel" == "${target#/}" ]] && printf '%s\n' "$rel" >> "$temp/.missing"
      done
    done < "$temp/missing.list"
    rm -f "$temp/missing.list"

    complete=true
    for target in "${TARGETS[@]}"; do
      rel=${target#/}
      if [[ ! -e "$temp/$rel" ]] && ! grep -Fqx -- "$rel" "$temp/.missing"; then
        complete=false
        break
      fi
    done
    if [[ "$complete" == true ]]; then
      touch "$temp/.complete"
      rm -rf -- "$ORIGINAL_BACKUP"
      mv -- "$temp" "$ORIGINAL_BACKUP"
      printf '已导入旧版部署备份：%s\n' "$candidate"
      return 0
    fi
    rm -rf -- "$temp"
  done
  return 1
}

install_project_files() {
  install -o root -g root -m 0644 \
    "$PROJECT_ROOT/system/usr/share/omarchy/default/splash/ui/Splash.qml" \
    /usr/share/omarchy/default/splash/ui/Splash.qml
  install -o root -g root -m 0644 \
    "$PROJECT_ROOT/system/usr/share/omarchy/default/splash/ui/shell.qml" \
    /usr/share/omarchy/default/splash/ui/shell.qml
  install -o root -g root -m 0644 \
    "$PROJECT_ROOT/assets/first-frame.gif" \
    /usr/share/omarchy/default/splash/ui/first-frame.gif
  install -o root -g root -m 0644 \
    "$PROJECT_ROOT/assets/harness-splash.webm" \
    /usr/share/omarchy/default/splash/ui/splash.webm
  install -o root -g root -m 0644 \
    "$PROJECT_ROOT/system/usr/share/omarchy/shell/startup-cover.qml" \
    /usr/share/omarchy/shell/startup-cover.qml
  install -o root -g root -m 0644 \
    "$PROJECT_ROOT/system/etc/initcpio/install/omarchy-splash" \
    /etc/initcpio/install/omarchy-splash
}

rollback_transaction() {
  local snapshot=$1
  trap - ERR
  set +e
  restore_snapshot "$snapshot"
  omarchy-update-boot-splash
}
