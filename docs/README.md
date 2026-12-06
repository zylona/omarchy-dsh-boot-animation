# Omarchy DSH boot animation

本文件为中文项目说明。英文默认 README 请见项目根目录 [README.md](../README.md)。

这是 DeepSeek Harness 开源启动动画在 Omarchy 上的适配项目：视频来源为 [dsh-boot-animation](https://github.com/lxj5820/dsh-boot-animation)。密码阶段只显示视频首帧；磁盘解锁后，由真实系统的 startup cover 播放完整视频。

## 目录结构

- `assets/`：启动视频、静态首帧，以及可选的桌面动态壁纸和锁屏动画。
- `system/`：要安装到 Omarchy 系统路径的 QML 和 initcpio hook 文件。
- `scripts/`：生成资源、安装和卸载脚本。
- `docs/`：架构、安装说明和实际落地记录。

## 安装前检查

在目标设备上可先运行只读检查，它会汇总版本、启动配置、系统包和媒体解码支持，不需要 root，也不会修改系统：

```bash
./scripts/check.sh
```

安装脚本会自动执行同一检查；检查有缺项时会停止并逐项列出。

## 安装

将整个目录复制到 Omarchy 4.6 x86_64 设备，在设备上从项目根目录运行：

```bash
sudo ./scripts/install.sh
```

脚本检查启动链和运行依赖，备份原文件，安装资源与界面，随后运行 `omarchy-update-boot-splash` 重建启动镜像。安装脚本不会重启设备。

## 卸载

```bash
sudo ./scripts/uninstall.sh
```

卸载脚本从首次安装保存的备份还原文件，并重建启动镜像。它同样不会重启设备。

## 配套壁纸和锁屏动画资源

项目还提供动态壁纸 `the-frosted-valley.mp4` 和配套锁屏动画 `harness-splash_trimmed-8x.mp4`，位于 `assets/desktop-media/`。动态壁纸可通过 Omarchy 原生命令设置；Omarchy 原生锁屏跟随当前壁纸。若要让锁屏动画在解锁时播放，可安装 [Lock Screen Explorer（LSE）](https://plugins.omarchy.org/plugin.html?id=io.github.sirjul1337.lock-explorer)，并在 LSE 中选择/导入该视频。项目提供媒体资源，但不集成或维护 LSE 的锁屏动画配置和应用流程。

本项目之所以单独实现 Omarchy 开机动画，是因为目前 LSE 的 boot screen 实现尚未适配 Omarchy 4.6 引入的新启动界面实现，因此 LSE 中选择的 boot 动画在 Omarchy 4.6 上无法生效。项目暂时提供兼容 Omarchy 4.6 的启动动画实现。LSE 后续可能更新并支持新的 boot screen；届时这类功能由 LSE 提供，本项目的开机动画定制可能不再需要。

壁纸不会被 `install.sh` 自动应用。登录 Omarchy 桌面后，以普通用户运行：

```bash
./scripts/desktop-media.sh apply
```

脚本只通过 Omarchy 原生 `omarchy-theme-bg-set` 命令设置动态壁纸。要恢复运行脚本前的壁纸：

```bash
./scripts/desktop-media.sh restore
```

也可使用 `make desktop-media` 和 `make desktop-media-restore`。状态保存在 `~/.local/state/omarchy-dsh-boot-animation/`。脚本要求在桌面图形会话中以普通用户运行。

详细说明见 [安装指南](installation.md)、[启动架构](architecture.md)、[维护说明](maintenance.md) 和 [落地记录](implementation-summary.md)。
