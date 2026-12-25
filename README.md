# Flyme 小米钱包适配（Android 16 / SDK 36 · Redmi K70 Pro / manet）

作者：**情非得己a**  
上游项目：[shuoYun114/lunaris-aosp-mi-wallet](https://github.com/shuoYun114/lunaris-aosp-mi-wallet)（v0.3.2，原作者：烁云辉霞）

本项目基于上游 `lunaris-aosp-mi-wallet v0.3.2`，针对 **Redmi K70 Pro（`manet`）移植版 Flyme（Android 16 / SDK 36）** 进行深度兼容修复，使小米账号、小米钱包（`com.mipay.wallet`）、小米智能卡（`com.miui.tsmclient`）、门禁卡、交通卡、eSE 安全元件通道及双击电源键快捷刷卡在 Flyme 上完整可用。

> **免责与版权说明**：本仓库内所有自研适配脚本、补丁代码与文档采用 MIT License 开源；Release 整合包内附带的小米钱包、小米智能卡、小米账号等组件版权归小米科技有限责任公司所有，仅供个人设备学习研究与兼容适配使用。

---

## 一、相对上游（v0.3.2）新增的 Flyme 适配修复

1. **修复 Android 16 Flyme 卡第二屏（特权白名单补齐）**
   - 原版 `privapp-permissions-syhx-tsm.xml` 仅白名单了 3 条权限，在严格校验 priv-app 白名单的 Flyme Android 16 上会导致 `system_server` 在 `systemReady` 阶段抛出 `IllegalStateException` 循环重启。
   - 已补齐缺失的 4 条特权权限：`REAL_GET_TASKS`、`SCHEDULE_EXACT_ALARM`、`CLEAR_APP_CACHE`、`UWB_PRIVILEGED`。
2. **修复小米账号（`com.xiaomi.account`）缺 `miui.*` 框架类闪退**
   - 在模块自带的 `/system_ext/framework/RtMiCloudSDK.apk` 中加入 `classes2.dex`，补充 6 个精简无外部依赖的兼容类（`miui.os.Build`、`miui.os.UserHandle`、`miui.accounts.ExtraAccountManager`、`miui.securityspace.CrossUserUtils`、`miui.telephony.exception.IllegalDeviceException`、`miui.util.HapticFeedbackUtil`），仅作用于声明了 `micloud-sdk` 的小米组件，不污染 Flyme 全局 `BOOTCLASSPATH`。
3. **修复小米账号登录页调用 MIUI 扩展方法崩溃（`FlymeAccountCompat`）**
   - 在 `lunaris-aosp-compat.apk` 中为 `com.xiaomi.account` 补齐对 `MiuiIntent.getMiuiFlags`、`MiuiSettings.getDeviceName`、`MiuiTelephonyManager` 以及 `MiuiBuild.getMiuiVersionCode/getMiuiVersion/getMiOSVersion` 的兜底 Hook。
4. **修复刷卡/同步 eSE 报 `1010004 设备信息有误`（`FlymeTsmDeviceCompat`）**
   - 仅在 `com.miui.tsmclient` 进程内将 `android.os.Build`（`BRAND/MANUFACTURER/MODEL/DEVICE/PRODUCT`）及 `DeviceInfoImpl.getDeviceModel()` 修正为 K70 Pro 原厂标识（`Redmi` / `Xiaomi` / `23113RKC6C` / `manet`），不影响 Flyme 全局机型。
5. **修复开卡报「无法获取账号信息」（`FlymeAmsCompat`）**
   - 绕过 Flyme `AccountManagerService.getAuthToken()` 对 `com.xiaomi` 账号的 500ms 连续调用限频（`getAuthToken too frequently: tsm-auth`），避免并发请求 `tsm-auth` 被系统取消。
6. **Flyme 双击电源键劫持 + KernelSU 一键切换（`FlymePowerCompat` + `action.sh`）**
   - Hook Flyme 实际的双击电源键入口 `com.android.server.GestureLauncherService.handleCameraGesture(boolean, int)`（仅 `source == 1`），通过 `mWakeLock` + `mHandler.postDelayed(180ms)` 异步唤醒并拉起 `com.miui.tsmclient/.ui.quick.DoubleClickActivity`，避免与熄屏/锁屏状态竞争。
   - 内置 KernelSU `action.sh`，在 **KernelSU 管理器 → 模块卡片点「操作」** 即可实时开关（`settings global syhx_tsm_power_shortcut`），无需重启。
7. **开机后台自启与保活白名单（`service.sh`）**
   - 开机完成后自动将 `com.xiaomi.account`、`com.miui.tsmclient`、`com.mipay.wallet` 加入省电/后台运行白名单，并在后台静默拉起 `XmAuthenticationService` 与 `MipayService`（不弹前台窗口），确保开机后无需先手动打开钱包即可直接双击电源键刷卡。

---

## 二、环境前置要求

- **设备与系统**：Redmi K70 Pro（`manet`）移植版 Flyme Android 16（SDK 36），具备硬件 NFC + eSE（`android.hardware.nfc`、`android.hardware.nfc.ese`）。
- **Root 与模块框架**：
  - **KernelSU**（需配合挂载类元模块，如 `meta-overlayfs`）或 **Magisk v27+**。
  - **Zygisk** + 支持 Android 16 的 **LSPosed**。

---

## 三、安装与使用

### 1. 刷入模块
1. 前往本仓库 **Releases** 下载 `flyme_mi_wallet-0.3.2-qfdy.zip`。
2. 如之前装过原版 `syhx_lunaris_wallet`，请先在 KernelSU 管理器中停用或卸载旧模块（**切勿清除 `com.miui.tsmclient` / `com.mipay.wallet` 的应用数据**）。
3. 在 KernelSU / Magisk 管理器中选择从本地安装 `flyme_mi_wallet-0.3.2-qfdy.zip`。

### 2. 关闭 KernelSU「卸载模块」（KernelSU 用户必做）
如果 KernelSU 开启了「默认卸载模块」，以下 3 个应用会看不到 `/system_ext/framework/RtMiCloudSDK.apk`，导致小米账号点击登录无界面/闪退。

打开 **KernelSU 管理器** → 底部「**超级用户**」→ 右上角勾选「**显示系统应用**」，分别点进以下 3 个应用 → 开启「自定义」→ **关闭「卸载模块」**（无需授予 Root 权限，设置一次即永久保留）：
- **小米账号**（`com.xiaomi.account`）
- **小米智能卡**（`com.miui.tsmclient`）
- **小米钱包**（`com.mipay.wallet`）

### 3. 启用 LSPosed 模块与作用域（必做）
打开 **LSPosed 管理器** → 模块 → 启用兼容模块（`Flyme 小米钱包适配 · 情非得己a`，包名 `cn.syhx.lunariswalletcompat`），勾选以下 **全部 4 个作用域**：
- **系统框架**（`android`）
- **安全元件服务**（`com.android.se`，如未显示请点右上角菜单 → 隐藏 → 取消勾选「系统应用」）
- **小米账号**（`com.xiaomi.account`）
- **小米智能卡**（`com.miui.tsmclient`）

勾选完成后**重启手机**。

### 4. 登录与使用
1. 打开「小米账号」完成登录。
2. 打开「小米钱包」，进入交通卡 / 门卡·钥匙 / Mi Pay 正常使用。
3. **切换双击电源键劫持**：在 KernelSU 管理器模块列表中点击本模块的「**操作**（Action）」按钮即可实时开启或关闭，无需重启。

---

## 四、目录结构

```text
├── README.md
├── LICENSE
└── module/
    ├── module.prop
    ├── post-fs-data.sh
    ├── service.sh
    ├── action.sh
    └── system/system_ext/etc/permissions/
        ├── micloud-sdk.xml
        └── privapp-permissions-syhx-tsm.xml
```

> **重要提醒**：测试或更新模块期间，切勿直接对 `com.miui.tsmclient` 或 `com.mipay.wallet` 执行“清除数据”或卸载，避免尚未迁出云端的本地交通卡信息受损。
