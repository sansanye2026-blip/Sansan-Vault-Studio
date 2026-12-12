# 第一次使用全功能内测版

从 [0.5.0-beta.1 内测页](https://github.com/sansanye2026-blip/Sansan-Vault-Studio/releases/tag/v0.5.0-beta.1) 选择你的系统。下载后请确认应用名为 **Sansan Vault Studio Beta**。

| 设备 | 下载 |
| --- | --- |
| Mac · M 系列芯片 | [Apple Silicon 版 DMG](https://github.com/sansanye2026-blip/Sansan-Vault-Studio/releases/download/v0.5.0-beta.1/Sansan-Vault-Studio-0.5.0-beta.1-mac-arm64.dmg) |
| Mac · Intel 芯片 | [Intel 版 DMG](https://github.com/sansanye2026-blip/Sansan-Vault-Studio/releases/download/v0.5.0-beta.1/Sansan-Vault-Studio-0.5.0-beta.1-mac-x64.dmg) |
| Windows x64 | [安装程序](https://github.com/sansanye2026-blip/Sansan-Vault-Studio/releases/download/v0.5.0-beta.1/Sansan-Vault-Studio-0.5.0-beta.1-Windows-x64-Setup.exe) · [便携 ZIP](https://github.com/sansanye2026-blip/Sansan-Vault-Studio/releases/download/v0.5.0-beta.1/Sansan-Vault-Studio-0.5.0-beta.1-Windows-x64-Portable.zip) |

Mac 打开 DMG，把 Sansan Vault Studio Beta 拖到「应用程序」。Windows 便携版请先完整解压。Mac 包为本地签名，尚未完成 Apple 公证。Windows 包尚无发行者数字签名。可用 [SHA-256 清单](https://github.com/sansanye2026-blip/Sansan-Vault-Studio/releases/download/v0.5.0-beta.1/SHA256SUMS.txt) 核对文件。

## 建立独立的素材库

点「使用默认位置」，在系统图片目录下新建 Sansan Vault Studio Beta 素材库。也可以自选文件夹。建议先用素材副本体验，避免让两个版本同时编辑同一个库。

第一次打开可选「先离线使用」。点「体验示例分镜」，试着打开原片、抓取静帧，再从分镜点「来源」回到原片。

## 从图片开始处理

打开图片，点右侧「去处理」。当前图会直接进入工作台。拖动裁切选区，按需要设置人脸遮挡或生成单图深度，结果另存为新素材。深度图用于表现相对远近，不能用来精确测距。

## 一次标注多张图片

在「图片」页点「多选」，选中图片，再点「AI 标注所选图片」。可以通过 Ollama 使用本机视觉模型，或在「AI 连接」里填写自选服务的地址、模型与凭据。连接完成后会回到当前选择。确认图片数量、模型和服务地址后才开始标注。

## 生成深度视频

在视频详情点「去处理」，选择深度处理，按需调整输出长边、深度方向和遮脸开关。处理结束可将结果存回素材库。首次使用逐帧定位或转换视频时，请按提示安装 FFmpeg 和 ffprobe。建议先用短片测试。

## 内测与反馈

点侧栏「内测与反馈」，或直接打开 [GitHub Issues](https://github.com/sansanye2026-blip/Sansan-Vault-Studio/issues)。请注明操作系统、芯片型号、Studio 版本、复现步骤和预期结果。公开截图前，请隐去私人素材、文件路径和 API 密钥。
