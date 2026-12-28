# PocketNT 打包 APK 手册（Linux/macOS 实测版）

> 项目**不用 Gradle**：`scripts/build_apk.sh` 直接用 `aapt2 + javac + d8 + zipalign + apksigner` 手工组包。
> 下面是本机（Linux x86_64 云主机、2 核）从零到出 APK 的完整过程，含踩坑记录。

---

## 1. 需要什么

| 组件 | 版本 | 说明 |
| --- | --- | --- |
| JDK | **21**（Temurin） | 脚本用 `javac --release 17`，JDK 11 不行 |
| Android SDK | build-tools **36.0.0**、platforms **android-37** | `aapt2`、`d8`、`android.jar`；主分支已用到 API 37 的 `View.POINTER_CAPTURE_MODE_ABSOLUTE`，**android-36 会编不过** |
| NDK | **29.0.14206865** | 编内核（CMake + Ninja，`ANDROID_ABI=arm64-v8a`、`ANDROID_PLATFORM=android-29`） |
| Zig | **0.17.0** | 交叉编 Windows PE：`pntshell.exe`、`pntd3d/pntaudio/pntvk*.dll` |
| CMake + Ninja | 任意较新版 | 内核构建 |
| debug.keystore | 自动生成即可 | `apksigner` 签名，密码 `android` |

---

## 2. 装工具链（Linux，可复制）

```bash
export T=/home/user/toolchain && mkdir -p $T

# 1) JDK 21
curl -sSL -o $T/jdk21.tar.gz "https://api.adoptium.net/v3/binary/latest/21/ga/linux/x64/jdk/hotspot/normal/eclipse"
mkdir -p $T/jdk21 && tar xzf $T/jdk21.tar.gz -C $T/jdk21 --strip-components=1

# 2) Android SDK 包（直接下 zip，比 sdkmanager 稳）
cd /tmp
curl -sSLO https://dl.google.com/android/repository/build-tools_r36_linux.zip
curl -sSLO https://dl.google.com/android/repository/platform-37.0_r02.zip
curl -sSLO https://dl.google.com/android/repository/android-ndk-r29-linux.zip     # 783MB
SDK=$T/android-sdk; mkdir -p $SDK/build-tools $SDK/platforms $SDK/ndk
unzip -q build-tools_r36_linux.zip -d x_bt && mv x_bt/* $SDK/build-tools/36.0.0
unzip -q platform-37.0_r02.zip      -d x_p  && mv x_p/* $SDK/platforms/android-37
unzip -q android-ndk-r29-linux.zip -d x_ndk && mv x_ndk/android-ndk-r29 $SDK/ndk/29.0.14206865

# 3) Zig（pip 包最省事，不要用系统包管理器）
python3 -m pip install --target $T/pyzig --upgrade ziglang==0.17.0
printf '#!/bin/sh\nexec "%s" "$@"\n' "$(find $T/pyzig -name zig -type f | head -1)" > $T/bin/zig
chmod +x $T/bin/zig && $T/bin/zig version
```

> **坑 1：`sdkmanager` 报 `MalformedURLException: no protocol:`**
> 环境里存在**空值的 `HTTP_PROXY`/`HTTPS_PROXY`**（不是未设置，而是等于空串），Java 解析失败。
> 解决办法：`unset HTTP_PROXY HTTPS_PROXY http_proxy https_proxy ALL_PROXY all_proxy PROXY`。
>
> **坑 2：`sdkmanager` 报 `Failed to download any source lists` / `Failed to find package 'ndk;29…'`**
> 直接访问不通 + 清单拉不下来时，别硬刚，按上面第 2 步手动下 zip。版本对应关系查
> `https://dl.google.com/android/repository/repository2-3.xml`（`android-ndk-r29-linux.zip` 正是 `29.0.14206865`）。
>
> **坑 3：下载龟速**
> 有代理链路时单连接可能被限速（实测 ~50KB/s）。同一文件用前台单线程 `curl` 反而能跑到 **20–29MB/s**；NDK 783MB 约 30 秒。别开后台多任务同时拉。
>
> **坑 4：javac 报 `cannot find symbol: POINTER_CAPTURE_MODE_ABSOLUTE`**
> 主分支已用到 Android 17（API 37）的接口，`platforms;android-37` 没装就会挂；另外 `build_apk.sh` 会自取 `platforms/android-*` 里版本号最大的一个，装好后无需改脚本。

---

## 3. 一条命令出包

```bash
export JAVA_HOME=$T/jdk21
export ANDROID_HOME=$T/android-sdk
export ANDROID_NDK_HOME=$T/android-sdk/ndk/29.0.14206865
export PATH="$JAVA_HOME/bin:$T/bin:$ANDROID_HOME/platform-tools:$PATH"

# 首次：生成 debug 签名
mkdir -p ~/.android
keytool -genkeypair -keystore ~/.android/debug.keystore -storepass android -keypass android \
  -alias androiddebugkey -keyalg RSA -keysize 2048 -validity 10900 \
  -dname "CN=Android Debug,O=Android,C=US"

cd PocketNT
./scripts/build_apk.sh          # 产物：build-apk/PocketNT.apk
```

`build_apk.sh` 内部顺序（也可单独跑）：

1. `scripts/build_kernel.sh` → CMake/Ninja 编 `pocketnt`、`pntgpu`、`pntsound`、`pntsetup`
2. 有 zig 就跑 `build_shell.sh` + `build_driver.sh` → `build/guest/*.exe|dll`（没 zig 会被跳过，APK 就没有桌面和驱动）
3. `aapt2 compile/link`（`--debug-mode` 仅在非 release）、`javac --release 17`、`d8 --min-api 26`
4. 把 `pocketnt`→`lib/arm64-v8a/libpocketnt.so`，`pntgpu`→`libpntgpu.so`，`pntsound`→`libpntsound.so`，`pntsetup`→`libpntsetup.so`
5. `pntshell.exe`、`pntd3d*.dll`、`pntaudio*.dll` 进 `assets/`
6. `llvm-strip --strip-debug`、`zipalign`、`apksigner`

---

## 4. 出包时的两个开关

```bash
POCKETNT_RELEASE=1 ./scripts/build_apk.sh                 # 正式包（去掉 debuggable）
POCKETNT_APP_ID=com.zooluis.pocketnt ./scripts/build_apk.sh  # 换包名 → 可与官方版共存安装
```

`POCKETNT_APP_ID` 的作用：脚本会把 manifest 里的 `com.pocketnt.app.files` 换成 `<新ID>.files`，并用
`aapt2 --rename-manifest-package` 改包名。**自己发版一定要改包名**，否则和官方版签名冲突、互相覆盖。

## 5. 装到手机

```bash
adb install -r build-apk/PocketNT.apk
# 首次启动会自动下载 Windows 镜像（约 6.4GB），也可导入自己做的 rootfs.tar：
adb push rootfs.tar /sdcard/Android/data/<APP_ID>/files/rootfs.tar
```

`scripts/make_rootfs.py` 可以在电脑上从 WIM/ISO 建 rootfs（与手机端 `pntsetup` 产物一致），
`scripts/test_local.sh` 用于本机跑 guest 测试。

---

## 6. 本机实测记录（Linux 2 核 云主机）

| 阶段 | 耗时/体积 |
| --- | --- |
| 工具链下载 | JDK 347MB、SDK 包约 130MB、NDK 783MB（约 1 分钟，25MB/s+） |
| 内核 CMake 编 124 个目标 | 约 5 分钟（2 核） |
| Zig 编 shell/driver（3 架构 × 4 个 DLL + shell） | 首次要现编 libc/libc++，约 30 分钟；有 cache 后第二次全部重编只要 2 分钟 |
| 最终 APK | **3.8MB**（含 libpocketnt 4.2MB 压缩后，不含 Windows 镜像） |

> 内存/磁盘：内核编译峰值内存约 2–3GB；这套 SDK+NDK 解压后约 5GB 磁盘。
> 若机器只有 2 核，第一次 `build_shell.sh`/`build_driver.sh` 请单独跑并耐心等；zig 有全局 cache（`/runtime/cache/user/zig`），之后快很多。
