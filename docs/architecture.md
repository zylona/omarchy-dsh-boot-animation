# 启动架构

启动流程分为两个界面阶段和桌面交接：

```text
initramfs 解密界面 → 已解密系统 startup cover → 桌面
```

## Initramfs 解密界面

此阶段根磁盘尚未解锁。Omarchy 的 Quickshell/Sway 运行在 initramfs 中，显示静态首帧 GIF、圆角密码框和解密进度条。GIF 解码器由 Omarchy 的 Qt GIF 插件提供；initcpio hook 额外打包 `first-frame.gif`。

密码验证成功后，`shell.qml` 写入 `/run/omarchy-splash-unlocked`。`/run` 在 switch_root 交接后仍可供真实系统读取。

## 已解密系统 startup cover

真实系统中的 `startup-cover.qml` 检查成功标记，然后通过 Qt Multimedia 和 FFmpeg 播放 `splash.webm`。此时完整系统已解锁，视频无需进入 initramfs。

启动 cover 从 `/run/omarchy-splash-progress` 读取密码阶段留下的进度。进度时钟在启动动画期间不受 Hyprland 的减少动画设置影响；视频播放超时后会释放启动交接，避免 cover 挡住桌面。

视频结束后保留末帧，直到 Omarchy shell 通知桌面就绪，再补满进度并淡出。

## 资源和运行依赖

- `assets/first-frame.gif`：1280×720 单帧 GIF，供密码阶段显示。
- `assets/harness-splash.webm`：用户原始视频，3840×2160、24 FPS、VP9。
- initramfs：Quickshell、Sway、Qt GIF 插件和单帧 GIF。
- 已解密系统：Quickshell、Qt Multimedia、Qt Multimedia FFmpeg 后端和 VP9 解码支持。

## 重要状态文件

| 路径 | 写入方 | 用途 |
| --- | --- | --- |
| `/run/omarchy-splash-unlocked` | initramfs `shell.qml` | 通知真实系统密码正确 |
| `/run/omarchy-splash-progress` | initramfs `stop` | 交接密码阶段进度 |
