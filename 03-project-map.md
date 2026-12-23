# 项目地图

## 知格星光（starline）—— 主要项目

射击场馆训练系统，一套三端：平板采集、服务器、网页。

| 项 | 值 |
|---|---|
| 本地路径 | Windows：`D:\AI\deepseek工作站\成绩查询`；Mac：`/Users/dairancai/Documents/ChatGPT/星光/starline` |
| GitHub | `SakuraHD/starline`（私有；历史旧名 `sightline`） |
| 主分支 | `main` |
| 线上 | `https://<你的域名>`，服务器是阿里云轻量 `<服务器IP>` |
| 入口文档 | 项目根 `AGENTS.md`（统一开工技能 `starline-start`）；线上版本看 `docs/HANDOVER.md`，待办看 `docs/目标与计划.md` |

三端分别是：

- **平板端**：`android-starlight/`（星光 App，纯 Java 无 Gradle，蓝牙直连靶机；Mac 正式包用 `android-starlight/production/build.sh`，旧 Windows 脚本见 `build.ps1`）
- **服务端**：`server/`（FastAPI + SQLite，uvicorn 跑在 8000）
- **网页端**：`web/`（React + TypeScript + Vite）
- 旧采集端 `android/`（初代截屏识别）已于 2026-12-04 停用归档，源码在 tag `legacy-android-20261204`

当前状态：

- 线上正式版、最新进度和待验项以仓库内 `docs/HANDOVER.md` 和 `docs/目标与计划.md` 为准，不在这里重复记旧版本号
- 服务器 8000 端口仍对老采集端/接口保留兼容，不要贸然关闭；App 默认地址以 `Api.DEFAULT_SERVER` 为准

## 学员 NFC 打卡（student-nfc-checkin）

| 项 | 值 |
|---|---|
| 本地路径 | `C:\Users\<你>\projects\student-nfc-checkin` |
| GitHub | `SakuraHD/student-nfc-checkin`（私有） |
| 分支 | `sprint/default` |

## 家长预约（parent-booking）

| 项 | 值 |
|---|---|
| 本地路径 | `C:\Users\<你>\projects\parent-booking` |
| GitHub | `SakuraHD/parent-booking`（私有） |
| 分支 | `sprint/default` |

## 加新项目的时候

1. 在上面加一段：本地路径、GitHub、分支、线上地址
2. 在那个项目根目录放一份 `AGENTS.md`，可以直接拿 sightline 那份改
3. 如果它有自己的历史包袱，单独写一页放在这个仓库里
