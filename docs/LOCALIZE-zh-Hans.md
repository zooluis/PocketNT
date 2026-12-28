# PocketNT 汉化与定制（做成“自己的”开源应用）

## 1. 先说结论：这个项目**已经自带简体中文**，不需要补翻译

实测（0.2.5 主分支）：

| 项 | 数值 |
| --- | --- |
| `app/res/values/strings.xml` 条目 | 240 |
| `values-b+zh+Hans/strings.xml`（简体） | 236 |
| `values-b+zh+Hant/strings.xml`（繁体） | 236 |
| 差额 4 条 | `app_name`(PocketNT)、`language_sign`(🌐 %1$s)、`help_discord`(Discord)、`help_telegram`(Telegram)——全部标了 `translatable="false"`，本来就不该翻 |

- 共 25 种语言（含 `zh-Hans`、`zh-Hant`、`ja`、`ko`、`ru`…），由 `xml/locales_config.xml` 声明。
- Android 13+ 可在系统设置里改 App 语言（`Language.java` 用 `LocaleManager`），13 以下跟随系统。
- CI 用 `scripts/check_tree.py` 强制“翻译必须完整、占位符必须一致、引号必须转义”，所以**任何漏翻都会让 CI 红**。
- Windows 侧的中文是镜像决定的（PocketNT 支持英文与简体中文 Windows，官方测试两种都跑）。

⚠️ 因此“汉化”这个目标，在本项目里实际等于：**改品牌、改措辞风格、加自己的文案**，而不是补空缺翻译。硬要塞一份“新语言”反而会因为 CI 规则和占位符校验而失败。

---

## 2. 做成自己的应用：四个层次，由浅到深

### 层次 A：只换包名（10 秒，能共存安装）

```bash
POCKETNT_APP_ID=com.zooluis.pocketnt ./scripts/build_apk.sh
```

- 新包名 = 独立 App，可以和官方版同时装、各自一套 rootfs（互不干扰）。
- 脚本自动改 manifest 里的 `com.pocketnt.app.files` → `<新ID>.files`（这是 rootfs 的存储目录前缀），并用 `aapt2 --rename-manifest-package` 改包名。
- Java 类仍叫 `com.pocketnt.app.*`（manifest 里的 Activity 是全限定名），不影响启动；代码里没有硬编码“用包名当 authority”。

### 层次 B：换应用名 + 版本号（品牌化）

改 `app/res/values/strings.xml`：

```xml
<string name="app_name" translatable="false">口袋NT</string>
```

再改 `app/AndroidManifest.xml` 的 `android:versionName="0.2.5-cn1"`（`versionCode` 往上加，方便覆盖升级）。

> 为什么 `app_name` 只改 `values/` 就够：它标了 `translatable="false"`，所有语言共用一条，改一处全局生效。
> 本分支已把这步写成幂等脚本：`scripts/build-cn.sh`，每次构建自动改。

### 层次 C：换图标（不改 Java，只换 drawable）

图标是**纯 XML 矢量**，无 PNG：

```
app/res/drawable/ic_launcher.xml            → adaptive-icon，引用下面两个
app/res/drawable/ic_launcher_background.xml
app/res/drawable/ic_launcher_foreground.xml → 前景图形（替换这层最省事）
app/res/drawable/ic_launcher_monochrome.xml → Android 13 主题图标
```

最小改法：只重写 `ic_launcher_foreground.xml` 的 `<path>`；想彻底换就重写三个文件，保持 `viewportWidth/Height = 108`、前景留出中心 66×66 的安全区。

### 层次 D：加自己的文案 / 功能入口

- 文案：在 `values-b+zh+Hans/strings.xml` 增条，**同时**在 `values/` 加同名英文条（否则 `check_tree.py` 报翻译缺失）。
- 功能入口：`MainActivity` / `Setup` 的菜单项，或 `Session.java` 里加启动参数（例如把手机目录挂成盘符：内核已支持 `--drive D=/sdcard=Phone`）。

---

## 3. 发布流程（GPL-3.0 的硬要求）

1. **保留版权与许可证**：`LICENSE` 不得删除，README 里注明“基于 everettjf/PocketNT”。
2. **公开源码**：分发 APK 就必须能拿到对应源码（含你的修改）。最省事就是把自己的分支/仓库公开。
3. **标注修改**：改过的文件在提交信息或文件头写清改了什么。
4. **别用官方包名发布**：`com.pocketnt.app` 是上游的，改包名既是技术需要也是礼貌。
5. **别把 Windows 镜像、DLL、EXE 提交进仓库**：`check_tree.py` 会直接判红（MZ / MSWIM / ELF / regf 魔数、>3MB 文件都会被拒）。所以 APK 本体不要入仓，放到 Release 里。

---

## 4. 本分支的仓库结构

```
zooluis/PocketNT            （fork 上游，默认跟 main 同步）
└── 分支 cn-0.2.5
    ├── app/res/drawable/ic_launcher_foreground.xml   自有图标（口袋里的四格窗口）
    ├── app/res/drawable/ic_launcher_monochrome.xml   同款单色图标
    ├── scripts/build-cn.sh                           一条命令出 口袋NT 的 APK
    ├── README-CN.md                                  中文说明 + 差异清单
    ├── docs/CODEMAP-zh-Hans.md                       代码地图（中文）
    ├── docs/BUILD-zh-Hans.md                         打包手册（中文）
    └── docs/LOCALIZE-zh-Hans.md                      本文档
```

好处：上游更新时 `git rebase main` 即可，改动集中在 5–6 个文件，冲突极小。
