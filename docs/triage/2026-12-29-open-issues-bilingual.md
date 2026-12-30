# PocketNT open-issue digest — 2026-12-29 / PocketNT 未解决 issue 汇总（截至 2026-12-29）

## Scope / 统计口径

**EN.** All issues with `state = open` in `everettjf/PocketNT`, read on 2026-12-29 (UTC): **140 open**, 154 closed. Issue numbers are written without a leading `#` so reporters are not pinged; the figures are a snapshot and move as issues arrive and close.

**中文.** 通过 GitHub API 读取 `everettjf/PocketNT` 中 `state=open` 的全部 issue，时间点 2026-12-29（UTC）：**未关闭 140 条**，已关闭 154 条。文中编号一律写纯数字、不加井号，避免给报告者发通知；数字是快照，会随新增和关闭变化。

## Labels / 标签分布

Labels overlap, so the column does not sum to 140. 一条 issue 可带多个标签，故合计不等于 140。

| Label / 标签 | Count / 条数 |
|---|---|
| `device` | 79 |
| `needs info` | 58 |
| `program` | 29 |
| `graphics` | 20 |
| `ended by Android` | 10 |
| `setup` | 8 |
| `game` | 8 |
| `bug` | 8 |
| `help wanted` | 7 |
| `enhancement` | 6 |
| `desktop` | 3 |
| `input` | 2 |
| `language` | 1 |
| no label / 完全无标签 | 17 |

**EN.** Separately, 38 of the 140 titles carry no information at all — just `[Device]`, a model name, `error`, `bug`, or `67`.

**中文.** 另外，140 条里有 38 条标题等于没有，只写 `[Device]`、机型名、`error`、`bug`、`67`。

## Themes / 主题归类

Mutually exclusive; together they equal 140. 互斥归类，合计 140。

| Theme / 主题 | Count / 条数 | Representative issues / 代表编号 |
|---|---|---|
| Insufficient information / 信息不足 | 62 | 430, 429, 428, 413, 407, 403, 353, 347, 297, 1 |
| Cannot install or open a program / 程序装不上、打不开 | 25 | 416, 414, 302, 288, 209, 195, 152, 157, 342, 367 |
| GPU support and rendering / GPU 支持与渲染 | 12 | 405, 404, 382, 300, 294, 277, 245, 238, 148, 146 |
| Feature requests / 功能请求 | 9 | 406, 379, 282, 247, 132, 131, 130, 124, 91 |
| Session killed by Android, phone reboot / 会话被 Android 杀掉、手机重启 | 6 | 409, 390, 300, 99, 94, 79 |
| Games / 游戏 | 6 | 310, 250, 243, 229, 202, 158 |
| Boot failure / 启动失败、进不了桌面 | 5 | 398, 330, 287, 103, 6 |
| 32-bit, .NET and JVM runtimes / 32 位、.NET、JVM 运行时 | 5 | 427, 392, 381, 258, 235 |
| Desktop UI, theme and layout / 桌面界面、主题与排版 | 5 | 417, 408, 183, 176, 126 |
| Network and account sign-in / 网络与账号登录 | 3 | 307, 246, 230 |
| Input and pointer / 输入与指针 | 2 | 400, 129 |

## Theme by theme / 逐主题

### Insufficient information — 62 (44 %) / 信息不足（62 条，44%）

**EN.** Most are one line: a title reading `[Device]`, a model name, or `error`. No Android version, no SoC, no GPU, no PocketNT version, no screenshot, no log — impossible to triage and awkward to close; 58 of them already carry `needs info`.

**中文.** 绝大多数只有一行：标题写 `[Device]`、写个机型、或者写 `error`。没有 Android 版本、没有 SoC、没有 GPU、没有 PocketNT 版本、没有出错截图、没有日志，既无法分诊，也无法体面地关掉；其中 58 条已挂着 `needs info`。

### Cannot install or open a program — 25 / 程序装不上、打不开（25 条）

**EN.** Office loudest (414 Office 2021, 302 Office 2016 MSI with Error 1410 "not enough registry space", 280), then installers and runtimes (209, 195 "nothing installs", 152 "most exes won't open", 157 IDM, 416 DeepSeek exits after a few seconds on 0.2.9, 411 Geekbench 7, 412 PowerShell/CMD without admin, 288 MetaTrader 4/5 installers exiting with 0xDEADC0DE), then Electron/store apps (342 Discord, 367 ShareX, 352 OBS, 361 OnlyOffice, 373, 371 VC++ 2008, 396 RSCode/DevC++, 248 Nitro PDF, 242 MetaTrader 5, 165 VS Code, 49 CPU-Z slow start, 292, 401, 17 remote desktop).

**中文.** Office 家族最吵：414（Office 2021）、302（Office 2016 MSI 报 Error 1410「注册表空间不足」）、280。接着是安装器与运行库：209、195（什么都装不上）、152（大部分 exe 打不开）、157（IDM）、416（DeepSeek 客户端在 0.2.9 上出现几秒就退）、411（Geekbench 7）、412（非管理员权限下的 PowerShell/CMD）、288（MetaTrader 4/5 安装器以 0xDEADC0DE 退出）。再往下是 Electron/商店一类：342（Discord）、367（ShareX）、352（OBS）、361（OnlyOffice）、373、371（VC++ 2008）、396（RSCode/DevC++）、248（Nitro PDF）、242（MetaTrader 5）、165（VS Code）、49（CPU-Z 启动很慢）、292、401、17（远程桌面）。

### GPU support and rendering — 12 / GPU 支持与渲染（12 条）

**EN.** 405 (Adreno 619: cannot create a pipeline, -13; system freezes after D3D11 games and Bilibili), 404 (Mali-G610: UE4 titles crash at launch, UE4PrereqSetup MSI 0x80070643), 382 (Snapdragon 6s Gen 2 unsupported), 294 (Mali-G76 support requested), 146 (Maleoon 910: desktop works but the GPU is never used), 148 (Edge white screen), 245 (all windows flicker), 238 (GPU missing in Task Manager), 137 (low frame rate), 86, 277, 410. The shape is per-device driver gaps, not one shared bug — each needs its own `pntgpu --probe` log.

**中文.** 405（Adreno 619：pipeline 建不出来，-13；跑完 D3D11 游戏和 B 站后系统卡死）、404（Mali-G610：UE4 游戏启动即崩，UE4PrereqSetup MSI 报 0x80070643）、382（骁龙 6s Gen 2 无 GPU 支持）、294（请求支持 Mali-G76）、146（Maleoon 910：桌面能跑但 GPU 没被用上）、148（Edge 白屏）、245（所有窗口闪烁）、238（任务管理器里看不到 GPU）、137（帧率低）、86、277、410。特征是按设备区分的驱动缺口，而不是一个共同的 bug：每条都需要它自己的 `pntgpu --probe` 日志。

### Feature requests — 9 / 功能请求（9 条）

**EN.** 406 (expose phone GPS to Windows programs), 379 (MIDI / USB HID bridge), 282 (camera), 247 (PocketNT on Linux), 132/131/130 (roadmap-style: games and emulators, settings/store/packaged apps, more languages), 124 (USB optical drive), 91 (Turnip driver). 132, 131 and 130 duplicate `docs/roadmap.md` and can be closed once folded into it.

**中文.** 406（把手机 GPS 位置给 Windows 程序）、379（MIDI / USB HID 桥）、282（摄像头）、247（PocketNT 跑在 Linux 上）、132/131/130（路线图式的「游戏与模拟器」「设置、商店与打包应用」「更多语言」）、124（USB 光驱）、91（Turnip 驱动）。132、131、130 与 `docs/roadmap.md` 重复，合并进路线图后可以关闭。

### Session killed by Android — 6 / 会话被 Android 杀掉（6 条）

**EN.** 409 and 390 (Huawei Enjoy 70X, Adreno 619: shutting down from the Start menu then rebooting freezes and reboots the phone), 300 (Lenovo Tab M9, no GPU acceleration, killed at random), 99 (Xiaomi 15T Pro: opening Edge kills the session, exit code 137), 94 (Android ended Windows after a few seconds), 79 (literally "Android ended Windows, most likely to free memory"). This is the fastest group to conclude from logs — 99 already carries an exit code.

**中文.** 409 与 390（华为畅享 70X、Adreno 619：从开始菜单关机后再启动会卡死并重启手机）、300（联想 Tab M9 无 GPU 加速、随机被杀）、99（小米 15T Pro：打开 Edge 后会话被杀，退出码 137）、94（几秒后 Android ended Windows）、79（就是那句「Android ended Windows, most likely to free memory」）。这一类最快能从日志里拿到结论——99 已经带了退出码。

### Games — 6 / 游戏（6 条）

**EN.** 310 (HMCL and PCL2 stutter), 250 (PES 4 has no selectable resolution), 243 (Kerbal Space Program), 229, 202 (DirectX 11), 158 (Roblox installer crash).

**中文.** 310（HMCL 与 PCL2 卡顿）、250（PES 4 设置里没有可选分辨率）、243（坎巴拉太空计划）、229、202（DirectX 11）、158（Roblox 安装崩溃）。

### Boot failure — 5 / 启动失败（5 条）

**EN.** 398 (stuck at booting), 330 (black screen), 287 (Android 11 / Snapdragon 625: illegal instruction at pc=1f00176dec), 103 (Redmi Note 5 never reaches the desktop), 6 (Redmi Note 9 Pro Max, 0xc0000145).

**中文.** 398（卡在 booting）、330（黑屏）、287（Android 11 / 骁龙 625：pc=1f00176dec 处非法指令）、103（红米 Note 5 进不去桌面）、6（红米 Note 9 Pro Max 报 0xc0000145）。

### 32-bit, .NET and JVM — 5 / 32 位、.NET 与 JVM（5 条）

**EN.** 427 (32-bit Java 6 JVM dies with EXCEPTION_GUARD_PAGE on the Finalizer thread), 235 (Bitwig: JVM MinTLABSize underflow plus Skia's D3D12/Vulkan/GL), 381 (32-bit CEF app: `NtUserDisableProcessWindowsGhosting` unimplemented), 258 (WebView2 ARM64 package misdetected as 32-bit x86), 392 (.NET TargetInvocationException dialog).

**中文.** 427（32 位 Java 6 的 JVM 在 Finalizer 线程以 EXCEPTION_GUARD_PAGE 崩溃）、235（Bitwig：JVM MinTLABSize 下溢，加上 Skia 的 D3D12/Vulkan/GL）、381（CEF 包着的 32 位程序：`NtUserDisableProcessWindowsGhosting` 未实现）、258（WebView2 ARM64 安装包被误判成 32 位 x86）、392（.NET TargetInvocationException 对话框）。

### Desktop UI, theme and layout — 5 / 桌面界面、主题与排版（5 条）

**EN.** 277 (dark theme, appearance settings, desktop icons and Start menu flicker), 408 (navigation bar flicker, Winrust cannot become default), 183, 176 (landscape punch-hole overlapping the taskbar), 126 (Resource Monitor does nothing).

**中文.** 277（深色主题、外观设置、桌面图标与开始菜单闪烁）、408（导航栏闪烁、Winrust 无法设为默认）、183、176（横屏挖孔与任务栏重叠）、126（资源监视器没反应）。

### Network and account sign-in — 3 / 网络与账号登录（3 条）

**EN.** 246 (Edge sign-in with a Microsoft account fails), 230 (browser never hands back the default browser after sign-in), 307 (MoreLogin stuck at "Logging in").

**中文.** 246（Edge 用微软账号登录失败）、230（浏览器登录后没交回默认浏览器）、307（MoreLogin 卡在「Logging in」）。

### Input and pointer — 2 / 输入与指针（2 条）

**EN.** 400 (virtual mouse cursor size should follow display scaling), 129 (an external keyboard controls Android instead of Windows).

**中文.** 400（虚拟鼠标指针大小与显示缩放同步）、129（外接键盘控制的是 Android 而不是 Windows）。

## Observations / 观察到什么

1. **EN.** Device reports dominate and most are empty: 79 issues carry `device`, yet 62 yield nothing actionable. The tracker is being used as a first-contact support form rather than a bug tracker. / **中文.** 设备类报告占多数，而且大多是空的：79 条带 `device`，但 62 条拿不到任何可操作信息。仓库被当成「第一次接触的客服表单」在用，而不是 bug 追踪器。
2. **EN.** GPU is the technical centre of gravity: 20 issues carry `graphics`, 15 of them also `device`, and failures split by driver (Adreno 619, Mali-G610, Mali-G76, Maleoon 910). That matches the architecture — `pntgpu` already falls back to WARP on a bad driver, so the real question per device is why `probe` fails. / **中文.** GPU 是技术重心：20 条带 `graphics`，其中 15 条同时带 `device` 和 `graphics`；失败按驱动分（Adreno 619、Mali-G610、Mali-G76、Maleoon 910）。这与架构一致：`pntgpu` 在驱动不合适时本来就会退回 WARP，所以每台设备真正要回答的是「probe 为什么失败」。
3. **EN.** Office and installer failures recur: 1410 on MSI Office, 0xDEADC0DE on MetaTrader, "no exe opens" (152) all point at the installer/WOW64 path rather than individual programs — cheaper to fix as one class. / **中文.** Office 与安装器失败反复出现：MSI 版 Office（1410）、MetaTrader（0xDEADC0DE）、以及「exe 都打不开」（152）指向的是安装器/WOW64 这条路径，而不是单个程序；作为一类问题一起修更省。
4. **EN.** Android killing the session is a separate failure mode: 10 issues carry `ended by Android` — memory pressure and process limits, not a Windows bug, and worth its own troubleshooting note. / **中文.** Android 侧杀进程是独立的失败模式：10 条带 `ended by Android`，这是内存压力与进程数限制，不是 Windows 的 bug，值得单开一篇排障文档。
5. **EN.** 17 issues have no labels at all, so any label-based statistic here is an undercount. / **中文.** 17 条完全没有标签，所以任何按标签的统计其实都是低估的。

## Suggestions / 建议（按成本从低到高）

1. **EN.** Make the issue form require model, SoC, GPU, Android version, PocketNT version, Windows version, repro steps and the in-app report bundle; ask for those fields with one canned sentence on the 62 empty ones. / **中文.** 把 issue 表单做成必填（机型、SoC、GPU、Android 版本、PocketNT 版本、Windows 版本、复现步骤、应用内报告包），对那 62 条「信息不足」用一句固定话术一次性索要。
2. **EN.** Add a `gpu-probe` label and request `pntgpu --probe` output on 405, 404, 382, 294, 146, 238 and 148 — the next step for those is a log, not code. / **中文.** 增加 `gpu-probe` 标签，并在 405、404、382、294、146、238、148 上索要 `pntgpu --probe` 输出——这些单子的下一步是日志，不是改代码。
3. **EN.** Merge the MSI/installer class (414, 302, 280, 288, 195, 152) into one tracking issue with sub-tasks so the WOW64/installer path is fixed once. / **中文.** 把 MSI/安装器类（414、302、280、288、195、152）合成一个跟踪 issue 加子任务，让 WOW64/安装器这条路径只修一次。
4. **EN.** Fold 132, 131 and 130 into `docs/roadmap.md` and close them as already tracked. / **中文.** 把 132、131、130 合并进 `docs/roadmap.md`，以「已在路线图中跟踪」关闭。
5. **EN.** Write one "Android kills the session" note covering memory, the phantom process killer, and which log to attach (79, 94, 99, 300, 390, 409). / **中文.** 为 79、94、99、300、390、409 写一篇「Android 把会话杀掉」的说明：内存、phantom process killer、以及该附上哪个日志。

---

*Data read from the public API; every number above is a real issue in `everettjf/PocketNT`. If the figures are stale, re-read with `state=open`. / 数据由公开 API 读取，文中每个编号都是 `everettjf/PocketNT` 里真实存在的 issue；若数字已过时，用 `state=open` 重读即可。*
