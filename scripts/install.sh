#!/usr/bin/env bash
set -Eeuo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/common.sh"
require_root
"$PROJECT_ROOT/scripts/check.sh"

save_original_snapshot
timestamp=$(date -u +%Y%m%dT%H%M%SZ)
transaction="$STATE_ROOT/backups/install-$timestamp"
capture_snapshot "$transaction"

on_error() {
  local rc=$?
  rollback_transaction "$transaction"
  printf 'omarchy-video-splash: 安装失败；当前文件已从事务备份恢复：%s\n' "$transaction" >&2
  exit "$rc"
}
trap on_error ERR

install_project_files
omarchy-update-boot-splash
touch "$STATE_ROOT/installed"
trap - ERR

printf 'omarchy-video-splash: 安装完成\n'
printf '原始文件备份：%s\n' "$ORIGINAL_BACKUP"
printf '事务备份：%s\n' "$transaction"
printf '请手动重启设备进行验收。\n'
