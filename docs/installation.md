# 安装指南

## 支持条件

- Omarchy 4.6 系列，x86_64，使用 `omarchy-splash` initcpio hook。
- `omarchy-update-boot-splash` 可用。
- 完整系统安装了 `quickshell`、`qt6-multimedia`、`qt6-multimedia-ffmpeg` 和含 VP9 解码器的 FFmpeg。
- initramfs 中的 Qt 安装带有 `libqgif.so`。

可先运行只读检查汇总设备是否满足条件：

```bash
./scripts/check.sh
```

检查覆盖 Omarchy 版本、CPU 和启动平台、启动命令及 hook、mkinitcpio 配置、必需软件包、Qt GIF 插件和 FFmpeg VP9 解码器。该脚本不需要 root，也不会修改系统。安装脚本会自动执行同一检查；发现缺项时停止，并列出所有检测到的问题。

## 从本机复制到设备

例如从本机把项目复制到目标设备：

```bash
rsync -a --exclude=.git/ ./ thunderobot@192.168.1.187:~/omarchy-dsh-boot-animation/
```

然后在目标设备上：

```bash
cd ~/omarchy-dsh-boot-animation
sudo ./scripts/install.sh
```

也可以通过文件管理器、USB 或其他文件传输方式复制项目；安装脚本不要求固定目录名。

## 安装时的操作

脚本会：

1. 检查 Omarchy、initcpio hook、Qt Multimedia/FFmpeg 和项目资源文件。
2. 将首次安装前的系统文件保存在 `/var/lib/omarchy-video-splash/original/`。
3. 将本项目中的文件安装到 `system/` 对应的绝对路径。
4. 运行 `omarchy-update-boot-splash` 更新 initramfs/UKI。
5. 输出备份路径和构建结果。

脚本不会重启，也不会要求在聊天中提供密码。安装完成后由设备使用者手动重启和输入 LUKS 密码验收。

## 卸载

在项目目录运行：

```bash
sudo ./scripts/uninstall.sh
```

脚本从首次安装备份恢复被覆盖或新增的文件，并再次重建启动镜像。卸载后仍需手动重启才能看到默认启动界面。

## 配套壁纸和锁屏动画资源

项目在 `assets/desktop-media/` 提供动态壁纸 `the-frosted-valley.mp4` 和锁屏动画 `harness-splash_trimmed-8x.mp4`。`./scripts/desktop-media.sh apply` 使用 Omarchy 原生壁纸命令设置动态壁纸；请在登录桌面后以普通用户运行，不要用 `sudo`。

Omarchy 原生锁屏跟随当前壁纸。若要让配套视频在解锁时播放，需要安装 [Lock Screen Explorer（LSE）](https://plugins.omarchy.org/plugin.html?id=io.github.sirjul1337.lock-explorer)，并按 LSE 提供的方式导入/选择视频。本项目只提供视频资源，不负责集成、应用或维护 LSE 的锁屏功能。目前 LSE 的 boot screen 实现尚未适配 Omarchy 4.6 的新启动界面，因此 LSE 里配置的 boot 动画在 4.6 上无法生效；本项目提供当前可用的 4.6 启动动画实现。若 LSE 后续更新支持该实现，本项目的开机动画定制可能不再需要。

运行 `./scripts/desktop-media.sh restore` 可恢复应用前保存的壁纸。脚本状态保存在 `~/.local/state/omarchy-dsh-boot-animation/desktop-wallpaper.env`。该脚本不会改锁屏配置或复制配套视频。
