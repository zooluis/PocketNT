# PocketNT 代码地图（简体中文版）

> 依据 `everettjf/PocketNT` 主分支源码与 `docs/architecture.md` 整理，本地实测版本 `0.2.5`（versionCode 30）。
> 一句话定位：**PocketNT 不是模拟器**——它不翻译指令、不跑完整 NT 内核镜像，而是自己写了一个“用户态 NT 内核”（`pocketnt`），让真正的 Windows 程序（ARM64 原生 / x64 走系统自带 Prism / x86 走 WOW64）在 Android 上以普通 Linux 进程的形态跑起来。

---

## 1. 仓库骨架

```
PocketNT/
├── kernel/     ~5.0 万行 C++  用户态 NT 内核（核心，产出 libpocketnt.so）
├── driver/     ~1.35 万行     给 Windows 用的“驱动”：显卡/声音/Vulkan，编成 Windows DLL
├── shell/      ~0.48 万行     自研 Windows 桌面 pntshell.exe（开始菜单、任务栏、切换器）
├── setup/      ~0.19 万行     pntsetup：解 WIM/ISO 建 rootfs（LZX/LZMS、UDF、ISO9660）
├── app/        33 个 Java 类   Android 外壳（无 Gradle，aapt2+javac+d8 打包）
├── scripts/    构建与校验脚本（build_*.sh、check_tree.py、check_api.py、make_rootfs.py）
├── tests/      设备上的行为测试
├── docs/       架构、开发、安装、程序兼容、路线图
└── site/       官网静态页
```

依赖关系（谁编出什么）：

```
kernel/  --CMake + NDK-->  pocketnt, pntgpu, pntsound, pntsetup   （Android ELF）
driver/  --Zig-->          pntd3d.dll / pntaudio.dll / pntvk.dll  ×3 架构（64/32/arm64）
shell/   --Zig-->          pntshell.exe                            （Windows PE）
app/     --aapt2+d8-->     PocketNT.apk（把上面全部塞进去）
```

---

## 2. 运行时全景

```
Android App (Java)
  └─ Session（前台服务保活，起 kernel）
       └─ pocketnt --session …            ← 用户态 NT 内核（libpocketnt.so）
            ├─ 每个 Windows 进程 = 一个 Linux 进程，各跑一份 pocketnt
            ├─ session 共享内存：窗口、GDI 对象、注册表改动、跨进程内核对象
            ├─ zygote（spawn.hpp）：启动时 fork 出的干净副本，之后按 BootSpec 再 fork
            ├─ pntgpu（Android 程序）← D3D11 → pntd3d.dll → 环形缓冲 → Vulkan
            ├─ pntsound（Android 程序）← pntaudio.dll( WASAPI/wave ) → AAudio
            └─ pntshell.exe（Windows 程序）= 桌面本身
```

窗口画面走共享内存交给 App：`MainActivity` 显示桌面，`ProgramActivity` 单独显示某个程序的“视图”（view）。

---

## 3. 核心机制（吃透这几处，等于吃透整个项目）

### 3.1 系统调用怎么被接管

- Windows ARM64 用 `svc #0` 进内核，服务号在 `x8`。
- `kernel/src/trap.cpp` 装 seccomp 过滤器：**内核自己（含 libc）的 `svc` 放行**，其余 `svc` 一律触发 `SIGSYS`。
- SIGSYS handler 保存 Windows 寄存器、切 `x18`（Windows 把 TEB 放这里）、按号分发到 C++ 处理函数。
- 服务号**不写死**：启动时 `bind_syscalls`（`syscall.hpp`）读 `ntdll` 里每个 `Nt*` stub 的 `svc` 立即数，按名字绑定到 `NTSYS(NtXxx)` 注册的处理函数；`win32u` 同理。没实现的调用会连参数一起打日志——这就是兼容性排查的入口。
- `kernel/src/enter.S` 的 `pn_enter()`：把 Windows 寄存器上下文装回 CPU 再 `br x17` 跳进去（x16/x17 在 Windows ABI 里是 scratch，不携带状态）。
- `oldcpu.cpp`：ARMv8.0 机器没有 v8.1 的原子指令，生成共享镜像时把这类指令换成跳转桩，用 load/store-exclusive 模拟。

### 3.2 进程与内存

- `vm.hpp / vm.cpp`：`AddressSpace` 维护“Windows 眼中的地址空间”（分配基址、状态、保护、类型），再映射到宿主。
- `image.cpp`：`C:\Windows`、`C:\Program Files` 里的 PE 不能直接 mmap（段对齐不是页对齐），于是在 root 旁生成 `rootfs.images` 副本，按内存布局排好并固定到统一基址——DLL 的代码页全机只驻留一份（官方数据：桌面 13 个进程 255MB vs 620MB）。
- ARM64X 双视图 DLL、ARM64EC 代码位图（`EcCodeBitMap`）、x64 程序的内存序问题、WOW64 的 32 位布局（`g_wow`）都在这一层处理。

### 3.3 进程创建

- `spawn.hpp`：会话启动时 fork 一个“zygote”（在任何线程和 seccomp 之前），之后要新进程就 fork 它再跑一份新内核；父进程用 `BootSpec` + 控制 socket 传继承句柄的 fd，随后走 ready / resume / exit 三段握手。
- `boot.cpp`：映射 `ntdll` 和程序本体，搭 PEB、首线程 TEB、KUSER_SHARED_DATA、进程参数、API set schema、NLS 表，然后跳 `LdrInitializeThunk`，交给真正的 Windows 加载器。

### 3.4 NT 子系统（`kernel/src/nt/`，54 个文件）

| 领域 | 文件 |
| --- | --- |
| 虚拟内存/段/镜像 | `nt/vm.cpp` + `vm.cpp`、`image.cpp` |
| 对象、句柄、对象命名空间 | `object.cpp` |
| 文件系统（C:=root，Z:=宿主 `/`，其余靠 `--drive`；大小写不敏感、大目录名字缓存、inotify 监听） | `fs.cpp`、`nt/file.cpp` |
| 注册表（hive 原地读，改动写旁边 journal） | `registry.cpp`、`nt/registry.cpp` |
| 同步对象与等待（每进程一把锁 + Waiter 登记） | `object.cpp`、`nt/sync.cpp` |
| 目录变更通知 | `nt/notify.cpp` |
| IOCP、命名管道 | `nt/iocp.cpp`、`nt/pipe.cpp` |
| 进程/线程 | `nt/process.cpp`、`nt/spawn.cpp` |
| 控制台（终端用 `console.cpp`；桌面用 `nt/condrv.cpp` 拉起真 `conhost.exe`） | 二者 |
| CSRSS（就地应答） | `nt/csr.cpp` |
| ALPC（本地 RPC/COM 底座，每端口一个 futex；实测服务往返 0.7–1.7ms） | `nt/alpc.cpp` |
| 网络：socket/网卡/DNS/ping | `nt/afd.cpp`、`nt/nsi.cpp`、`nt/dns.cpp`、`nt/icmp.cpp` |
| 令牌、访问检查、安全驱动 | `nt/token.cpp`、`nt/ksec.cpp` |
| 声音流、MMCSS | `nt/sound.cpp`、`nt/mmcss.cpp` |
| 用户账户（`pntshell.exe logon` 建 `user` 管理员并登录） | `nt/accounts.cpp` |
| 时区（tz 数据库 ↔ Windows 时区表，用 1 月/7 月偏移校验） | `timezone.cpp` |
| 安全描述符（存文件里，不强制） | `nt/security.cpp` |
| WNF、文件锁/共享模式、挂载管理器 | `nt/wnf.cpp`、`nt/lock.cpp`、`nt/mount.cpp` |
| 光盘：ISO9660/Joliet、UDF、USB 光驱 | `nt/iso9660.cpp`、`nt/udf.cpp`、`nt/usb_optical.cpp`、`nt/disc.cpp` |

### 3.5 win32k（`kernel/src/win32k/`，约 60 个文件）

`user32`/`gdi32`/`win32u` 期待的内核半边：

- **连接**：`shared.cpp`、`thread.cpp`——直接映射 SHAREDINFO、系统度量/颜色/画刷、句柄表、桌面堆（按 `user32` 读的布局排）。
- **窗口与消息**：`window.cpp`、`class.cpp`、`message.cpp`、`defwnd.cpp`；给窗口过程发消息是“用户态回调”，用 `NtCallbackReturn` 回结果。
- **钩子**：`hook.cpp`、`events.cpp`（线程钩子只在该线程、全局钩子只在设置者的进程里跑，不往别人进程塞 DLL）。
- **绘制**：`paint.cpp`、`dc.cpp`、`draw.cpp`、`gdi.cpp`；每个顶层窗口在 session 里有一块 surface。
- **会话宿主**：`host.cpp`——一个没有 Windows 代码的进程，负责合成、收输入、加载视觉样式、清理死进程，结束时先发 `WM_QUERYENDSESSION`。画面通过共享内存（或 BMP 文件）交给 App。
- **视图**：`view.cpp`——程序主窗口可以“离开桌面”变成独立 view，App 就把它显示成安卓窗口。
- **文本**：`font.cpp`——自写 TrueType 解析 + 扫描线栅格化，缺字回退到微软雅黑。
- **输入/DPI/光标**：`input.cpp`、`sysparams.cpp`、`drawncaret.cpp`（靠像素变化猜出程序自绘的插入符位置，喂给手机输入法）。

### 3.6 图形栈

```
程序 → d3d11.dll → pntd3d.dll (driver/umd) ─环形缓冲+共享显存─► pntgpu (driver/gpu) → 手机 Vulkan
       微软的     我们的 UMD                            Android 程序
```

- `pntgpu` 必须是独立 Android 程序（Vulkan 驱动要 bionic libc，不能塞进 Windows 布局的进程）。
- 显存必须“GPU 与程序都能访问”，按 4 种方案依次试：Vulkan 导出（PowerVR/Adreno）→ 不告知的 buffer（Xclipse）→ dma-buf → Linux 分配（`/dev/dma_heap` 或 `/dev/ion`）再 import（Mali）。
- DXBC（SM4/5）→ SPIR-V 一次性翻译：`driver/gpu/dxbc.cpp`。
- D3D12、D3D9 走 WARP（CPU 绘制）；D2D/DWrite/DComp 是微软自己的 DLL，只向内核要 DXGK（`win32k/dxgk.cpp`）的分配/呈现。
- 已知短板：GPU 上无 D3D12/D3D9、跨进程不共享纹理、无 pipeline statistics、部分 BC 格式回读不支持等（详见 `docs/architecture.md` 末段）。

### 3.7 shell（`shell/`，Windows 程序，Zig 编译）

`pntshell.exe` 用公开接口（`shell32` 的桌面 + 自己画）：开始菜单（`start.cpp`/`programs.cpp`）、任务栏与吸附（`taskbar.cpp`）、实时缩略图切换器（`switcher.cpp`）、托盘（`tray.cpp`）、壁纸（`wallpaper.cpp`）、文件关联与“打开方式”（`files.cpp`）、图片查看器（`viewer.cpp`）、建号登录（`logon.cpp`）、空闲时调 `ngen.exe` 预编译 .NET 库（`native.cpp`）。Explorer 以“普通程序”身份陪跑，不当 shell（它的任务栏是 App 包）。

### 3.8 App 层（`app/src/com/pocketnt/app`）

- `Kernel.java`：以子进程方式跑 `nativeLibraryDir/libpocketnt.so`（Android 只允许从 native lib 目录执行自带文件），rootfs 在 `filesDir/rootfs`，支持“导入 rootfs.tar”。
- `Session.java` + `SessionService.java`：前台服务保活，`--session` 起内核。
- `MainActivity`（桌面）、`ProgramActivity`（单程序窗口）、`PanelView`/`Link`（socket 收帧、发输入）。
- `Setup.java` + `WindowsImage.java` + `Download.java`：从微软服务器下载 Windows 镜像（校验 SHA-256），交给 `pntsetup` 解包；新 root 完整后才顶替旧 root（`Kernel.replaceRoot`）。
- `Gpu.java`：先跑 `pntgpu --probe` 自检，失败/超时就 `POCKETNT_GPU=0` 退回 WARP。
- `SevenZip`/`Unpacker`/`UsbOptical`/`Report`/`Updates`：解压、解包、USB 光驱、问题报告、更新检查。

### 3.9 内核命令行（排障必用）

`kernel/src/main.cpp` 支持的参数：

| 参数 | 作用 |
| --- | --- |
| `--root <dir>` | Windows 根目录（rootfs） |
| `--drive D=/sdcard=Phone` | 映射盘符，**这就是“把手机目录挂成 D 盘”的官方做法** |
| `--iso <file>` | 挂 ISO（只读，出 E 盘） |
| `--cwd <dir>` | 程序工作目录 |
| `--session <socket>` | 会话 socket（App 用） |
| `--acp <n>` | 代码页 |
| `--log <file>` | 日志文件 |
| `--system` | 以 SYSTEM 令牌跑系统程序 |
| `--console` / `--no-console` | 控制台行为 |
| `--child` | 内部：子内核 |
| `-v/-vv/-vvv` | 详细度 |

adb 触发示例（README 亦给出）：

```bash
adb shell am start -n com.pocketnt.app/.MainActivity --es run notepad.exe
adb shell am start -n com.pocketnt.app/.MainActivity --es gpu "no test"
adb shell am start -n com.pocketnt.app/.MainActivity --es own 'C:\Windows\regedit.exe'
```

---

## 4. 想二次开发，从哪下手

| 目标 | 建议起点 |
| --- | --- |
| 加一个 `Nt*` 调用 | 在 `kernel/src/nt/*.cpp` 用 `NTSYS(NtXxx)` 注册；先 `-vv` 看“未处理调用”日志的编号与参数 |
| 修某程序崩溃 | `--log` + `-vvv`，看 seccomp 分发、`BootSpec`、`image.cpp` 的 ARM64X/EC 处理 |
| 加盘符/挂载手机目录 | 已支持 `--drive`；要做成 UI 开关就改 `app/.../Session.java` 传参 + `Kernel.java` |
| 改桌面外观 | `shell/`（Zig 编 Windows PE），`wallpaper.cpp`、`theme.cpp`（内核侧视觉样式） |
| 加图形特性 | `driver/umd`（DDI 实现）+ `driver/gpu/server.cpp`（Vulkan 兜底） |
| 支持新镜像格式 | `setup/`（WIM/LZX/LZMS 已在，可参考加 ESD） |
| 换品牌/包名/图标 | 见 `docs/LOCALIZE-zh-Hans.md`；构建时用 `POCKETNT_APP_ID` 即可共存安装 |

---

## 5. 硬约束（别踩）

- 只支持 **arm64 + Android 10(API 29) 以上**，APK minSdk 26 但实际运行要求见 `Older.java`。
- 需要 **约 14GB 空间**、合法 Windows 11 ARM64 授权（镜像从微软服务器下载，6.4GB）。
- **免 root**：所有能力都靠 Android 公开 API + 自建内核。
- 许可证 **GPL-3.0**：二次分发必须开源、保留版权与许可证，修改文件需标注。
