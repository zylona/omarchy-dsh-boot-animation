# Omarchy 开机解密动画落地总结

## 最终效果

- 密码输入和早期解密进度阶段使用视频首帧作为静态背景，不在此阶段播放动画。
- 密码框为圆角样式，宽度上限 340 px，已移除左侧锁图标，也不显示 Omarchy 标志。
- 解密成功后，真实系统的 startup cover 从头播放原始视频：`harness-splash.webm`，3840×2160、24 FPS、VP9，约 10.9 MB。
- 第二阶段进度条从解密阶段交接的位置继续推进，桌面准备好后完成并淡出。
- VM 与物理机均已人工验收通过。

## 启动阶段与资源

### 1. initramfs 解密阶段

initramfs 运行 Quickshell/Sway，负责密码输入和解密进度。这里不播放视频，只显示一张 1280×720 的单帧 GIF（约 168 KB），以减少运行时依赖和阶段交接问题。

GIF 解码使用启动镜像原有的 Qt GIF 插件。initcpio hook 将 `first-frame.gif` 和 `libqgif.so` 打入镜像。

解密成功后，initramfs 的 `shell.qml` 写入 `/run/omarchy-splash-unlocked`。停止启动界面时，`stop` 脚本把进度写入 `/run/omarchy-splash-progress`。

### 2. 已解密系统的 startup cover

真实系统检测 `/run/omarchy-splash-unlocked` 后，使用 Qt Multimedia/FFmpeg 播放原始 `splash.webm`。视频文件不放进 initramfs。

startup cover 从 `/run/omarchy-splash-progress` 接续进度。启动进度时钟不受 Omarchy 的“减少动画”设置影响；视频播放异常或未能在 6.5 秒内结束时，封面会停止视频并释放启动交接，避免挡住桌面。视频正常结束后停在末帧，等桌面就绪再完成交接。

### 3. 桌面

startup cover 完成进度和淡出后退出，显示已加载的 Omarchy 桌面。

## 部署位置

物理机 `thunderobot@192.168.1.187`，Omarchy 4.6.0-1：

- `/usr/share/omarchy/default/splash/ui/Splash.qml`：静态背景、密码框及进度条
- `/usr/share/omarchy/default/splash/ui/shell.qml`：解密成功时写入阶段标记
- `/usr/share/omarchy/default/splash/ui/first-frame.gif`：密码阶段的静态首帧
- `/usr/share/omarchy/default/splash/ui/splash.webm`：解密后的原始视频
- `/usr/share/omarchy/shell/startup-cover.qml`：真实系统的视频播放与进度交接
- `/etc/initcpio/install/omarchy-splash`：打包 GIF 插件和首帧资源
- `omarchy-update-boot-splash`：已运行并成功重建 boot image/UKI

视频源文件位于本机：`/home/zylona/Videos/harness-splash.webm`，来源项目为 [DeepSeek Harness dsh-boot-animation](https://github.com/lxj5820/dsh-boot-animation)。

## 已确认的问题与处理

- 最初出现动画播放两次：initramfs 旧 QML 仍会在密码成功后播放整段 GIF，真实系统随后又播放 WebM。将 initramfs 改为静态单帧 GIF 并重建镜像后，重复播放消失。
- 密码界面背景呈灰色：JPEG 文件虽已打入镜像，但 initramfs 没有 Qt JPEG 解码插件。最终改用单帧 GIF，复用现有 GIF 插件，避免增加 JPEG 解码依赖。
- 真实系统进度停在交接点：物理机关闭了桌面动画，startup cover 的时钟与动画时长因此停止或变为零。开机进度改为独立运行，并保留可见的完成时长。
- 4K VP9 曾在 VM 中卡顿：测试过 720p H.264；最终用户希望保留原始高规格 WebM，VM 和物理机的最终人工验收均通过。

## 备份与维护

物理机部署脚本保留的原始文件备份：

- `/var/lib/omarchy-video-splash-backup/20261206T110736Z/`
- `/var/lib/omarchy-video-splash-backup/Splash.qml.20261206T111349Z`

Omarchy 更新可能覆盖 `/usr/share/omarchy/` 下的定制文件。升级后如启动界面恢复默认，需要重新部署这些定制文件并运行 `sudo omarchy-update-boot-splash` 重建启动镜像。
