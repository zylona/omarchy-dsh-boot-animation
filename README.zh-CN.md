# Omarchy DSH 开机动画

这是 DeepSeek Harness 开源启动动画在 Omarchy 上的适配项目，视频来源于 [dsh-boot-animation](https://github.com/lxj5820/dsh-boot-animation)。LUKS 密码界面定格在视频首帧；磁盘解锁后，由真实系统中的 startup cover 播放完整视频。

> [English](README.md)

## 项目背景

目前 Lock Screen Explorer（LSE）尚未支持 Omarchy 4.6 引入的新启动界面实现，因此在 LSE 中选择的 boot 动画无法在 Omarchy 4.6 上生效。本项目为 Omarchy 4.6 提供可用的开机动画实现。

LSE 后续可能会增加对新启动界面的支持。如果届时 LSE 已能满足需求，本项目的开机动画定制可能就不再需要。本项目不集成或维护 LSE 的 boot screen 支持。

## 系统要求

- Omarchy 4.6.x，x86_64
- 已启用 `omarchy-splash` initcpio hook
- 满足 `scripts/check.sh` 检查的依赖

安装前可运行只读检查：

```bash
./scripts/check.sh
```

## 安装

在目标 Omarchy 设备的项目目录中运行：

```bash
sudo ./scripts/install.sh
```

安装器会检查依赖、备份将被替换的文件、安装启动界面资源并重建启动镜像。安装器不会重启设备。

## 卸载

```bash
sudo ./scripts/uninstall.sh
```

卸载器会恢复首次安装前保存的文件并重建启动镜像。请手动重启验收恢复后的启动界面。

## 配套壁纸和锁屏媒体

项目还提供桌面动态壁纸 `the-frosted-valley.mp4` 和配套锁屏动画 `harness-splash_trimmed-8x.mp4`，位于 `assets/desktop-media/`。

使用 Omarchy 原生壁纸命令设置动态壁纸：

```bash
./scripts/desktop-media.sh apply
```

请在桌面登录会话中以普通用户运行，不要使用 `sudo`。恢复应用前的壁纸：

```bash
./scripts/desktop-media.sh restore
```

Omarchy 原生锁屏会跟随当前壁纸。若要将配套视频用作解锁动画，请安装 [Lock Screen Explorer（LSE）](https://plugins.omarchy.org/plugin.html?id=io.github.sirjul1337.lock-explorer)，并在 LSE 中导入、选择视频。本项目提供媒体资源，但不集成或维护 LSE 的锁屏动画配置流程。

## 文档

- [启动架构](docs/architecture.md)
- [安装指南](docs/installation.md)
- [维护说明](docs/maintenance.md)
- [落地记录](docs/implementation-summary.md)
- [媒体来源与使用权说明](docs/media-rights.md)
