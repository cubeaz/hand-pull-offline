# Hand Pull Filter Effect

一个完全离线、基于浏览器摄像头和 MediaPipe Hand Landmarker 的双手交互滤镜。画面区域由两只手之间的手指位置实时决定，不上传视频，也不需要云端 API。

## 功能

- 最多同时追踪两只手
- 在对应手指之间生成三条不同风格的滤镜带
- 摄像头优先启动，识别模型在后台加载
- GPU 不可用时自动降级到 CPU
- 摄像头被占用时自动重试
- 所有模型与运行时均包含在仓库中，可完全离线运行

## 本地运行

### Windows

1. 下载仓库或 Release 中的 ZIP 并完整解压。
2. 双击 `start.bat`。
3. 在浏览器中允许摄像头权限。

也可以在 PowerShell 中运行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\server.ps1
```

应用只监听 `127.0.0.1`，不会开放到局域网。

## 浏览器支持

推荐最新版 Microsoft Edge 或 Google Chrome。摄像头 API 只能在 `localhost` 或 HTTPS 页面中使用。

## 常见问题

- 黑屏：关闭其他占用摄像头的网页、OBS、会议软件等；页面会自动重试。
- 没有识别效果：等待模型加载，或确认仓库中的 `models/` 与 `vendor/` 没有缺失。
- 权限被拒绝：在浏览器地址栏重新允许摄像头，再刷新页面。

## 目录结构

```text
.
├── index.html                 # 应用与渲染逻辑
├── models/                    # 本地手部识别模型
├── vendor/mediapipe/          # 本地 MediaPipe Tasks Vision 运行时
├── server.ps1                 # 零依赖本地 HTTP 服务
├── start.bat                  # Windows 快速启动器
└── 使用说明.txt                # 离线用户说明
```

## 隐私

摄像头帧只在当前浏览器页面中处理，不会上传到服务器或第三方服务。

## 许可

项目代码采用 [MIT License](LICENSE)。第三方组件见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。
