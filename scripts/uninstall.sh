#!/usr/bin/env bash
set -Eeuo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/common.sh"
require_root

[[ -f "$ORIGINAL_BACKUP/.complete" ]] || die "未找到首次安装备份：$ORIGINAL_BACKUP"
timestamp=$(date -u +%Y%m%dT%H%M%SZ)
transaction="$STATE_ROOT/backups/uninstall-$timestamp"
capture_snapshot "$transaction"

on_error() {
  local rc=$?
  rollback_transaction "$transaction"
  printf 'omarchy-video-splash: 卸载失败；当前文件已恢复：%s\n' "$transaction" >&2
  exit "$rc"
}
trap on_error ERR

restore_snapshot "$ORIGINAL_BACKUP"
omarchy-update-boot-splash
rm -f "$STATE_ROOT/installed"
trap - ERR

printf 'omarchy-video-splash: 已恢复首次安装前的启动文件。\n'
printf '恢复后的启动镜像已重建。请手动重启设备。\n'
