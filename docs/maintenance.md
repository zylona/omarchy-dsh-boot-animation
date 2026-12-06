# 维护说明

## 替换视频

将新视频保存为 `assets/harness-splash.webm`，然后重新生成静态首帧：

```bash
./scripts/build-first-frame.sh assets/harness-splash.webm assets/first-frame.gif
```

脚本生成 1280×720 的单帧 GIF。若视频画面比例或希望使用的首帧不同，可以修改该脚本参数或选帧滤镜。

在设备上再次运行安装脚本会保留首次安装时的原始备份，并更新当前定制文件和启动镜像。

桌面动态壁纸由 `scripts/desktop-media.sh` 单独管理。替换 `assets/desktop-media/the-frosted-valley.mp4` 后运行 `apply` 会用 Omarchy 原生命令设置它；`restore` 会恢复应用前的壁纸。`assets/desktop-media/harness-splash_trimmed-8x.mp4` 是配套锁屏动画资源；需要用 LSE 启用解锁动画时，按 LSE 当前文档操作。本项目不集成该配置，也不跟踪维护它。LSE 将来若提供 boot screen 支持，应优先由 LSE 管理。

物理机最初由本项目目录外的部署脚本安装。项目安装脚本会识别设备上的定制文件，并尝试导入 `/var/lib/omarchy-video-splash-backup/` 中的旧式原始备份；导入失败时会停止，避免把当前定制界面错误地当成卸载用的原始备份。

## Omarchy 更新

当前部署文件位于 `/usr/share/omarchy/`，属于 Omarchy 管理的文件。系统升级可能覆盖它们。升级后如定制界面消失，重新从本项目运行安装脚本并重建启动镜像。

卸载还原的是项目**首次安装前**的备份。若 Omarchy 升级改变了这些原始文件，建议先运行卸载脚本，再升级并重新安装项目，以便备份对应的新版本。

## 现场记录

完整的迭代过程、排查结论、备份位置和最终验收记录见 [落地记录](implementation-summary.md)。
