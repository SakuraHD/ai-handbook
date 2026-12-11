# 项目地图

## 知格星光（sightline）—— 主要项目

射击场馆训练系统，一套三端：平板采集、服务器、网页。

| 项 | 值 |
|---|---|
| 本地路径 | `D:\AI\deepseek工作站\成绩查询` |
| GitHub | `SakuraHD/sightline`（私有） |
| 当前分支 | `feat/web-night-sky` |
| 线上 | `https://czshooting.cn`，服务器是阿里云轻量 8.163.56.240 |
| 入口文档 | 项目根 `AGENTS.md`；深度材料在 `docs/` |

三端分别是：

- **采集端**：`android-starlight/`（星光 App，Java，用 `build.ps1` 编译，不用 Gradle）
- **服务端**：`server/`（FastAPI + SQLite，uvicorn 跑在 8000）
- **网页端**：`web/`（React + Vite）
- 旧采集端 `android/` 已停用归档，源码在 tag `legacy-android-20261204`

当前状态：

- 优化清单 41 条：15 条修完、3 条半、15 条未动、8 条确认不修
- App 版本号有 1.0.47，但线上实际发过 1.0.55，两头不一致，待统一
- 服务器 8000 端口仍对采集端开放，不要贸然关；App 里硬编码了 `http://8.163.56.240:8000`

## 学员 NFC 打卡（student-nfc-checkin）

| 项 | 值 |
|---|---|
| 本地路径 | `C:\Users\Administrator\projects\student-nfc-checkin` |
| GitHub | `SakuraHD/student-nfc-checkin`（私有） |
| 分支 | `sprint/default` |

## 家长预约（parent-booking）

| 项 | 值 |
|---|---|
| 本地路径 | `C:\Users\Administrator\projects\parent-booking` |
| GitHub | `SakuraHD/parent-booking`（私有） |
| 分支 | `sprint/default` |

## 加新项目的时候

1. 在上面加一段：本地路径、GitHub、分支、线上地址
2. 在那个项目根目录放一份 `AGENTS.md`，可以直接拿 sightline 那份改
3. 如果它有自己的历史包袱，单独写一页放在这个仓库里
