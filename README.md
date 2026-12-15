<div align="center">
  <img src="docs/images/01-hero-showcase.png" alt="Sansan Vault Studio 全功能内测版，按文件夹浏览光影参考、收藏和原片" width="100%">
</div>

# Sansan Vault Studio · 全功能内测版

一个给拍片、剪辑和 AI 创作准备的本地素材库。原片、分镜和处理结果放在一起。想找回某个动作时，从截图就能回到原片的同一刻。

**[下载内测版 0.5.0-beta.3](https://github.com/sansanye2026-blip/Sansan-Vault-Studio/releases/tag/v0.5.0-beta.3)**　·　[首次使用](docs/START.md)　·　[内测图文](docs/PROMO.md)　·　[反馈问题](https://github.com/sansanye2026-blip/Sansan-Vault-Studio/issues)

这一版换上了黑色圆角底、蓝白卷页的新图标。原来的素材库、设置和使用方式保持不变。

## 选择你的设备

| 设备 | 下载 |
| --- | --- |
| Mac · M 系列芯片 | [Apple Silicon 版 DMG](https://github.com/sansanye2026-blip/Sansan-Vault-Studio/releases/download/v0.5.0-beta.3/Sansan-Vault-Studio-0.5.0-beta.3-mac-arm64.dmg) |
| Mac · Intel 芯片 | [Intel 版 DMG](https://github.com/sansanye2026-blip/Sansan-Vault-Studio/releases/download/v0.5.0-beta.3/Sansan-Vault-Studio-0.5.0-beta.3-mac-x64.dmg) |
| Windows x64 | [安装程序](https://github.com/sansanye2026-blip/Sansan-Vault-Studio/releases/download/v0.5.0-beta.3/Sansan-Vault-Studio-0.5.0-beta.3-Windows-x64-Setup.exe) · [便携 ZIP](https://github.com/sansanye2026-blip/Sansan-Vault-Studio/releases/download/v0.5.0-beta.3/Sansan-Vault-Studio-0.5.0-beta.3-Windows-x64-Portable.zip) |

Mac 打开 DMG，把 Sansan Vault Studio Beta 拖到「应用程序」。Windows 便携版请先完整解压。Mac 包为本地签名，尚未完成 Apple 公证。Windows 包尚无发行者数字签名。可用 [SHA-256 清单](https://github.com/sansanye2026-blip/Sansan-Vault-Studio/releases/download/v0.5.0-beta.3/SHA256SUMS.txt) 核对文件。

## 从一张分镜回到原片

暂停视频，用上一帧、下一帧微调，再点「抓取静帧」。分镜会带着时间码收在原片下方。下次打开这张图，点「来源」就能回看动作和运镜。

<img src="docs/images/02-video-storyboard.png" alt="从咖啡杯特写回到原片 00:15.082，播放器下方有逐帧按钮和七张带时间的分镜" width="100%">

## 从这张图直接开始处理

点图片详情右边的「去处理」，工作台会自动带入当前图片。自由裁切、人脸遮挡、单图深度都可以在本机完成。处理结果另存，原图保留。

<img src="docs/images/03-image-workbench.png" alt="实机自由裁切，以及同一张人像的原图与深度结果" width="100%">

## 这次内测，所有功能都能用

- **批量 AI 标注**。多选图片，用自己的视觉模型生成检索标签。如果还没配置模型，连接完成后会回到刚才选中的图片。
- **逐帧深度视频**。在视频详情中点「去处理」，将整段动作转为灰度深度视频，再存回原片下方。
- **内测与反馈**。从侧栏查看本版功能，直接前往 GitHub Issues，告诉我遇到了什么。

<img src="docs/images/04-beta-workflow.png" alt="三张参考图的标签示例，以及一段 97 帧雨景视频的原片和实际深度输出" width="100%">

默认设置和素材库目录与旧版分开。建议先用素材副本体验。连接云端 AI 时，确认后会向所选服务发送处理所需的图片预览。首次逐帧定位或转换视频时，请按软件提示安装视频组件。

宣传图使用 SansanYe 的 AI 影像作品。随包演示短片节选自 Blender Foundation 的 *Tears of Steel*。[画面来源与署名](docs/CREDITS.md)
