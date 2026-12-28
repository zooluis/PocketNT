# 口袋NT（PocketNT-CN）

> 基于 [everettjf/PocketNT](https://github.com/everettjf/PocketNT)（GPL-3.0）的品牌化分支，由 `zooluis` 维护。
> 在 Android 手机上原生跑 Windows 程序：不模拟 x86、不整机虚拟化，而是一个**用户态 NT 内核**直接执行 ARM64 的 Windows 代码。

## 和上游有什么不同

| 项 | 上游 `com.pocketnt.app` | 本分支 口袋NT `com.zooluis.pocketnt` |
| --- | --- | --- |
| 应用名 | PocketNT | 口袋NT |
| 包名 | `com.pocketnt.app` | `com.zooluis.pocketnt`（可与官方版共存安装，各自独立的 Windows 目录） |
| 版本号 | `0.2.5` (30) | `0.2.5-cn1` |
| 图标 | 上游机器人图标 | 自有矢量图标（口袋里的四格窗口） |
| 中文文档 | 无（英文为主） | `docs/CODEMAP-zh-Hans.md`、`docs/BUILD-zh-Hans.md`、`docs/LOCALIZE-zh-Hans.md` |
| 一条命令出包 | `scripts/build_apk.sh` | `scripts/build-cn.sh`（自动改应用名/版本号/包名） |

**功能代码零改动**：内核、驱动、桌面、安装器与上游完全一致，所以上游的每一次修复都可以 `git rebase main` 收进来；本分支只改品牌资源与文档。

## 关于“汉化”

上游已经**自带完整简体中文**（`values-b+zh+Hans`，236/240 条，缺的 4 条是 `translatable="false"` 的专有名词），CI 还会强制“翻译必须完整”。所以本分支的“汉化”= 中文品牌名 + 中文文档 + 中文 README，而不是补翻译。详见 `docs/LOCALIZE-zh-Hans.md`。

## 自己编一个

```bash
# 依赖：JDK 21、Android build-tools 36 / platforms android-37 / NDK 29.0.14206865、CMake+Ninja、zig 0.17.0
export JAVA_HOME=/path/to/jdk21
export ANDROID_HOME=/path/to/android-sdk
export ANDROID_NDK_HOME=$ANDROID_HOME/ndk/29.0.14206865
export PATH="$JAVA_HOME/bin:$PATH"

./scripts/build-cn.sh          # → build-apk/PocketNT.apk
adb install -r build-apk/PocketNT.apk
```

完整步骤与踩坑（sdkmanager 代理报错、手动下 NDK、Zig 版本）见 `docs/BUILD-zh-Hans.md`。

## 跑起来需要什么

- ARM64 手机、Android 10 以上、约 14GB 空闲空间
- 一份合法的 Windows 11 ARM64 授权（镜像由 App 从微软服务器下载，约 6.4GB）
- 免 root

## 想读懂代码

从 `docs/CODEMAP-zh-Hans.md` 开始：仓库骨架 → 运行时全景 → 系统调用拦截（seccomp + `svc`）→ 进程/session → win32k → 图形栈 → shell → App 层 → 二次开发入口。

## 许可

GPL-3.0，与上游一致。分发二进制时必须同时提供对应源码，保留 `LICENSE` 与上游版权声明，并标注本分支的修改。
