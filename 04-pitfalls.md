# 踩坑总账

跨项目通用。踩过一次的，不要踩第二次。

## Windows 编码

- 控制台默认 GBK。Python 打印中文，或者 `−`（U+2212）这类字符，会直接崩。脚本顶部加：

  ```python
  for s in (sys.stdout, sys.stderr):
      try: s.reconfigure(encoding="utf-8", errors="replace")
      except Exception: pass
  ```

- PowerShell 5.1 读 `.ps1` 是按 GBK 解析的：**文件必须存成 UTF-8 带 BOM**，否则中文报「字符串未终止」
- `alembic.ini` 必须纯 ASCII。alembic 按系统 locale 读它，中文注释会让它崩

## 行尾

- Python 用 `open(path, "w")` 写文件会把 `\n` 变成 `\r\n`，整篇转成 CRLF，git 会显示上千行假改动
- 正确做法：读 bytes 改 bytes 再 `write_bytes`，或者 `open(..., newline="\n")`
- 提交前用 `git diff -w --stat` 看真实改动行数，发现 CRLF 污染就恢复行尾再提交

## git push 失败

- PATH 里的 `git` 是 niugit 2.56，它的 schannel 是坏的，push 会报 SSL 错
- 用官方 Git 配 token 头，或者走已经登录好的 `gh`
- 仓库都是私有的，对外只有 `main` 分支

## 沙箱（DSH 环境）

- 工作区外的路径写不进去：`~/.gemini`、`D:\AI\` 下新建目录都报 `Permission denied`，即使放开 DSH 权限也一样，是 Windows 那层在拦
- 所以：要往工作区外写东西，让用户自己在终端跑，不要硬试

## Python 子进程

- bash 读 Python 输出时按 GBK 解码会报 `UnicodeDecodeError`，加 `PYTHONIOENCODING=utf-8`
- 这通常是读取端的问题，不是脚本本身坏了，别急着改脚本

## 中文路径

- 用 PowerShell 调 COM（WPS / Word）时，`.ps1` 里的中文路径会按 GBK 读成乱码，导致「文档打开失败」
- 解决：脚本里只写 ASCII 路径，或者改用 Python
- **跨机器同步的文件名用英文**。中文文件名在 Mac 上是 NFD 编码，跟 Windows 的 NFC 对不上，git 会造出重复文件

## 长连接

- 服务端用 SSE 推实时数据时，nginx 必须 `proxy_buffering off`，并且把 `proxy_read_timeout` 调大，否则前端收不到推送

## DSH 记忆库

- 项目记忆目录名 = `sha1(项目根绝对路径, 反斜杠形式)` 的前 12 位
- 在 git worktree 里跑脚本时，算出来的是 worktree 的 hash，对不上主工作区。要逐级向上找带 `KEY.md` 的祖先目录
