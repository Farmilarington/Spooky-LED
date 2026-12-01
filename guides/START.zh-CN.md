# 安装与首次使用（新手指南）

[返回下载](../README.zh-CN.md) · [English](START.en.md) · [Русский](START.ru.md)

无需刷机或安装 ZMS。需要 OpenWrt、管理员权限、两个独立可控的物理 LED 通道及足够空间。建议先在备用路由器上测试。

## 1. 准备

1. 手机或电脑连接路由器 LAN/Wi-Fi，打开平时使用的 LuCI 地址（常见为 http://192.168.1.1，实际地址可能不同）。
2. LuCI → **系统 → 备份/升级 → 生成备份**，将配置备份下载到自己的设备。此备份不是完整固件镜像。停止其他自定义 LED 控制器。
3. 在状态页面查看 OpenWrt 版本，或通过 SSH 执行：

```sh
cat /etc/openwrt_release
command -v apk
command -v opkg
ls /sys/class/leds
df -h /overlay
```

SSH：Windows 使用 PowerShell 或 PuTTY，macOS/Linux 使用终端，手机使用 SSH 客户端。将示例 IP 换成实际地址：

```sh
ssh root@192.168.1.1
```

首次连接核对主机密钥指纹，输入管理员密码（输入时不显示字符）。出现路由器命令提示符后再执行路由器命令。标注「电脑端」的命令在本地终端执行。

若已安装 Spooky LED，先单独备份配置：

```sh
if [ -f /etc/spooky-led.conf ]; then
  cp -p /etc/spooky-led.conf /root/spooky-led-before-install.conf
fi
```

选择一种安装方式，勿混用软件包和手动安装；切换前请备份并移除旧安装。

<a id="ipk"></a>
## 2A. IPK — OpenWrt 24.10（LuCI）

1. [下载 IPK ZIP](https://github.com/Farmilarington/Spooky-LED/actions/runs/46725535242/artifacts/15530806173)，登录 GitHub 后解压。[构建页面](https://github.com/Farmilarington/Spooky-LED/actions/runs/46725535242)；若过期请使用 2C。
2. 对照 SHA256SUMS 校验文件：Linux/macOS 使用 `sha256sum -c SHA256SUMS`（macOS 也可用 `shasum -a 256 -c SHA256SUMS`）；Windows 对每个文件运行 `Get-FileHash -Algorithm SHA256` 并比较。
3. LuCI → **系统 → 软件包**，更新列表，再选择上传软件包，上传并安装 `spooky-led_0.7.0-r1_all.ipk`。不要上传 ZIP 或强制安装。
4. 如需网页界面，再安装 `luci-app-spooky-led_0.7.0-r1_all.ipk`。重新打开 LuCI，必要时重新登录。

也可用 SCP 客户端（例如 WinSCP 的 SCP 模式）将两个 IPK 和 SHA256SUMS 上传至 /tmp，或在解压目录的**电脑端**运行：

```sh
scp -O spooky-led_0.7.0-r1_all.ipk luci-app-spooky-led_0.7.0-r1_all.ipk SHA256SUMS root@192.168.1.1:/tmp/
```

SSH 登录后在**路由器端**运行：

```sh
cd /tmp
sha256sum -c SHA256SUMS && opkg update && \
  opkg install ./spooky-led_0.7.0-r1_all.ipk ./luci-app-spooky-led_0.7.0-r1_all.ipk
```

仅需控制器时可省略第二个软件包。

<a id="apk"></a>
## 2B. APK — OpenWrt 25.12（SSH）

1. [下载 APK ZIP](https://github.com/Farmilarington/Spooky-LED/actions/runs/46725535242/artifacts/15528112932) 并解压，需要 GitHub 账号。[构建页面](https://github.com/Farmilarington/Spooky-LED/actions/runs/46725535242)；若过期请使用 2C。
2. 将两个 APK 和 SHA256SUMS 通过 SCP 上传到 /tmp（例如 WinSCP 的 SCP 模式），或在解压目录的**电脑端**执行：

```sh
scp -O spooky-led-0.7.0-r1.apk luci-app-spooky-led-0.7.0-r1.apk SHA256SUMS root@192.168.1.1:/tmp/
```

3. SSH 登录后在**路由器端**执行：

```sh
cd /tmp
sha256sum -c SHA256SUMS && apk update && \
  apk add --allow-untrusted ./spooky-led-0.7.0-r1.apk ./luci-app-spooky-led-0.7.0-r1.apk
```

软件包未由路由器已信任的密钥签名。仅对本次安装使用 `--allow-untrusted`，不要全局关闭签名验证。请核对来源和校验值，校验和本身不能证明发布者身份。部分 LuCI 版本无法上传安装此类 APK，因此建议 SSH。仅需控制器时可省略第二个 APK。

<a id="source"></a>
## 2C. 源码安装（无需 GitHub 账号）

适用于软件包不可用或其他固件版本，SDK 以外的兼容性尚未验证。路由器可联网时，SSH 登录后运行：

```sh
cd /tmp
work=$(mktemp -d /tmp/spooky-install.XXXXXX) && cd "$work" && \
  wget -O spooky-led.tar.gz https://github.com/Farmilarington/Spooky-LED/archive/11c76bfb4a090d81d610286840a0b3b0c33d8718b3a57f478f42df16b2a9b819.tar.gz && \
  tar -xzf spooky-led.tar.gz && cd Spooky-LED-11c76bfb4a090d81d610286840a0b3b0c33d8718b3a57f478f42df16b2a9b819
```

下载的是已成功构建软件包的固定源码版本。第一段命令只下载和解压。检查代码后单独执行安装命令：

```sh
sh install.sh
```

安装程序保留已有配置。若已安装现代 LuCI，可在同一解压目录运行：

```sh
sh install-luci.sh
```

若路由器无法下载 GitHub，请在手机/电脑[下载 TAR.GZ](https://github.com/Farmilarington/Spooky-LED/archive/11c76bfb4a090d81d610286840a0b3b0c33d8718b3a57f478f42df16b2a9b819.tar.gz)，改名为 `spooky-led.tar.gz`，通过 SCP 上传到 /tmp，然后执行：

```sh
cd /tmp
work=$(mktemp -d /tmp/spooky-install.XXXXXX) && cd "$work" && \
  tar -xzf /tmp/spooky-led.tar.gz && cd Spooky-LED-11c76bfb4a090d81d610286840a0b3b0c33d8718b3a57f478f42df16b2a9b819 && \
  sh install.sh
```

需要时再执行 `sh install-luci.sh`。

已下载源码 ZIP？在电脑解压，将解压目录改名为 `spooky-led-install`，通过 SCP 将整个目录上传至路由器 /tmp，再通过 SSH 执行 `cd /tmp/spooky-led-install && sh install.sh`。无需重新下载。

<a id="setup"></a>
## 3. 首次配置

1. 打开 LuCI → **服务 → Spooky LED**。若菜单未出现，退出后重新登录并检查 LuCI 组件是否安装。不要与系统 LED 配置混淆。
2. 选择两个不同的物理 LED。AX3000T 通常为 `blue:status` 和 `yellow:status`；其他设备可采用检测建议或手动选择。不要选 Wi-Fi 无线电 LED。若只有一个通道或没有合适的组合，请停止，本版本尚不支持。
3. 无 ZMS 时选择 `MONITOR_MODE=standalone`；有兼容 ZMS/Steer 时选择 `zms`。其他参数暂时保持默认。
4. 选择 Heartbeat 或 Minimal，查看诊断与触发器警告。white 同时开启两个通道，颜色取决于硬件。
5. 新界面点击保存并重启，旧界面先保存配置再重启。按需开启开机启动。若需保持服务停止，请仅保存。检查服务状态及 LED。

无 LuCI 时先执行只读诊断：

```sh
spooky-led leds
spooky-led detect
spooky-led doctor
spooky-led check
```

使用 `vi /etc/spooky-led.conf`（i 编辑，Esc 后输入 :wq 并回车保存），按上述规则修改 BLUE_LED、ORANGE_LED、MONITOR_MODE，缺少模式参数时添加。然后执行：

```sh
spooky-led check && /etc/init.d/spooky-led enable && /etc/init.d/spooky-led restart
/etc/init.d/spooky-led status
```
doctor 的警告可能是可选触发器缺失；check 失败则表示启动必要条件不满足，请先修复。

## 4. 使用方法

在线配置工具分为三步：风格 → 路由器 → 下载。选择 AX3000T 自动填入默认 LED 名称，其他路由器需手动填写两个物理 LED 名称。无 ZMS 或不确定时选择否（独立模式）。选择风格卡片、确认监控模式及两个物理 LED 名称，然后下载配置。展开高级设置可编辑全部选项及分享 JSON。网站不会读取路由器原有配置。

- 预设：点击风格卡片 → 保存并重启（旧界面需先应用预设）。JSON 仅交换外观，不是完整备份。
- 效果：修改配置组的颜色和效果后保存、重启。实机预览前先停止服务，结束后启动。
- 检测器默认关闭，基础功能正常后逐项开启；ICMP 会探测配置的外部地址，DHCP 不代表全部在线客户端。
- [在线配置工具](https://farmilarington.github.io/Spooky-LED/) 可预览并导出完整配置，不直接连接路由器。先备份旧配置，将新文件上传到 /tmp/spooky-led.conf，SSH 执行 `cp /tmp/spooky-led.conf /etc/spooky-led.conf && chmod 600 /etc/spooky-led.conf`，检查 LED 名称与模式后重启。

SSH 实机预览（停止服务且支持触发器时）：

```sh
/etc/init.d/spooky-led stop
spooky-led show blue steady
spooky-led show orange fast
spooky-led show white breath
/etc/init.d/spooky-led start
```

## 5. 故障与卸载

停止 Spooky LED 并在标准 LED 服务存在时恢复 OpenWrt 已配置的 LED 规则：

```sh
/etc/init.d/spooky-led stop
/etc/init.d/spooky-led disable
[ ! -x /etc/init.d/led ] || /etc/init.d/led restart
```

执行 `spooky-led doctor`、`spooky-led state`、`logread -e spooky-led` 诊断。state 显示基础监控状态，不是当前动画。在 [Issues](https://github.com/Farmilarington/Spooky-LED/issues/new/choose) 提供设备型号、固件版本及脱敏输出，不要发布 VPN 密钥或完整配置备份。

软件包安装使用对应管理器卸载（仅卸载已安装组件）：

```sh
opkg remove luci-app-spooky-led spooky-led
```

或

```sh
apk del luci-app-spooky-led spooky-led
```

源码安装请返回解压目录，仅在已安装 LuCI 组件时运行其卸载脚本，再移除控制器：

```sh
sh uninstall-luci.sh  # 仅在安装了 LuCI 组件时执行
/etc/init.d/spooky-led stop
/etc/init.d/spooky-led disable
rm -f /etc/init.d/spooky-led /usr/sbin/spooky-led /tmp/spooky-led.event
[ ! -x /etc/init.d/led ] || /etc/init.d/led restart
```

手动卸载保留配置；软件包卸载前请备份。参见[全部设置与效果](REFERENCE.zh-CN.md)、[软件包](../packaging/README.md)、[LuCI](../luci/README.md)。
