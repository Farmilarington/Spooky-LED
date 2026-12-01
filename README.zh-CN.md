# Spooky LED

![Spooky LED — Give your router a heartbeat](assets/banner.svg)

[![OpenWrt](https://img.shields.io/badge/OpenWrt-00B5E2?logo=openwrt&logoColor=white)](https://openwrt.org/) ![Shell](https://img.shields.io/badge/Shell-ash-4EAA25) ![Status](https://img.shields.io/badge/status-experimental-orange) ![AI](https://img.shields.io/badge/AI-assisted-blueviolet)

[![CI](https://github.com/Farmilarington/Spooky-LED/actions/workflows/syntax.yml/badge.svg)](https://github.com/Farmilarington/Spooky-LED/actions/workflows/syntax.yml) [![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)

[English](README.md) · [Русский](README.ru.md) · [简体中文](README.zh-CN.md)

适用于 OpenWrt 路由器的可配置 LED 控制器，支持 ZMS / Zapret / Steer 集成。最初为小米 AX3000T 设计，其他路由器可配置自身的 LED 名称及支持的触发器。

## 功能

- 自定义颜色、动画、闪烁序列和手动控制。
- VPN 状态及 Zapret 策略测试指示。
- 夜间模式、外部事件接口和开机自启。

[下载 ZIP](https://github.com/Farmilarington/Spooky-LED/archive/refs/heads/main.zip) · [报告问题](https://github.com/Farmilarington/Spooky-LED/issues/new/choose)

## 软件包安装（实验性）

[APK/IPK 安装与构建说明](packaging/README.md) · [CI 构建](https://github.com/Farmilarington/Spooky-LED/actions/workflows/packages.yml)。OpenWrt 24.10 使用 IPK，25.12 使用 APK。仅下载成功构建的对应格式。仍可使用下方源码安装方式，实机软件包安装尚未验证。

## 安装

### 在路由器上快速安装

通过 SSH 使用 root 账户执行。先下载并解压归档，可在运行安装脚本前查看代码：

```sh
cd /tmp
wget -O spooky-led.tar.gz https://github.com/Farmilarington/Spooky-LED/archive/refs/heads/main.tar.gz
tar -xzf spooky-led.tar.gz
cd Spooky-LED-main
sh install.sh
```

[打开在线配置工具](https://farmilarington.github.io/Spooky-LED/)。如果未安装 ZMS，请在 `/etc/spooky-led.conf` 中设置 `MONITOR_MODE=standalone` 并重启服务。独立模式支持正常配置、夜间计划和外部事件，不向 ZMS 发送请求。使用 `spooky-led state` 查看当前自动状态。


下载仓库或发布版压缩包，解压后通过 SCP/SFTP 将文件传到 OpenWrt 路由器。使用 root 账户通过 SSH 进入解压目录，执行：

```sh
sh install.sh
```

安装脚本保留现有配置；首次安装通过必要检查后启用并启动服务，升级保留原服务状态。请先停止其他自定义 LED 控制器。自动状态监控需要支持相关 API 的 ZMS；手动效果无需 ZMS。

## LED 检测与诊断

`spooky-led leds` 列出 LED、亮度上限及内核触发器。`spooky-led detect` 仅在找到唯一的蓝色和黄色/橙色状态 LED 对时给出建议，不修改配置。`spooky-led doctor` 检查已保存配置和 ZMS 可用性。启动前检查 LED 对及核心轮询参数。可选触发器或暂时不可用的 ZMS 不阻止启动。手动升级保留原服务状态及开机启动设置。可在 LuCI 中应用建议、检查兼容性、保存后重启。当前仍需要两个不同的 LED 通道。

## 可选 LuCI 界面

安装基础控制器后，在解压目录运行 `sh install-luci.sh`。在 LuCI 中打开 **服务 → Spooky LED**，可编辑配置、管理服务并测试物理 LED。安装会重启 rpcd，必要时请重新登录。[详情与卸载](luci/README.md)。实验性版本，尚待实机验证。

## 配置

### 可视化配置工具

[下载独立配置工具](https://raw.githubusercontent.com/Farmilarington/Spooky-LED/main/docs/index.html)（保存为 `index.html` 后用浏览器打开），或打开压缩包中的 `docs/index.html`。选择事件、颜色、效果和时间，预览后下载 `spooky-led.conf`。支持英语、俄语和简体中文，无需连接路由器、服务器或登录。请备份原配置，将新文件复制到 `/etc/spooky-led.conf`，然后重启服务。也可在 GitHub Pages 中启用 `main` 分支的 `/docs` 目录。


编辑 `/etc/spooky-led.conf`。默认配置如下：

```sh
NORMAL_COLOR=blue
NORMAL_EFFECT=heartbeat
TESTING_COLOR=white
TESTING_EFFECT=breath
ERROR_COLOR=orange
ERROR_EFFECT=fast
PRIORITY=error
POLL_SECONDS=10
```

修改后执行 `/etc/init.d/spooky-led restart`。

其他路由器请将 `BLUE_LED` 和 `ORANGE_LED` 设置为 `/sys/class/leds/` 中的名称。`white` 同时开启两个通道，实际颜色取决于硬件。`REQUIRE_VPN=0` 表示监控 Steer 而不要求主 VPN。

## 外观预设

LuCI 和在线配置工具提供六种预设，可导出或粘贴 JSON。导入仅修改颜色、效果及时间，保留 LED 名称、VPN、检测器及网络地址。预设仅更新表单，需手动保存。Network Monitor 需要 netdev 触发器，当前双通道控制器不支持 RGB。

## 灯光效果

| 效果 | 说明 |
| --- | --- |
| `steady` | 常亮 |
| `heartbeat` | 心跳 |
| `breath` | 呼吸或脉冲波 |
| `wave` | 脉冲波 |
| `slow` | 慢闪 |
| `fast` | 快闪 |
| `double` | 双闪 |
| `triple` | 三闪 |
| `pulse` | 短脉冲 |
| `alternate` | 双色交替 |
| `custom` | 自定义序列 |
| `morse` | SOS |
| `timer` | 自定义定时闪烁 |
| `netdev` | 网络活动 |
| `wifi-rx / wifi-tx` | Wi-Fi 接收 / 发送 |
| `wifi-assoc / wifi-radio` | Wi-Fi 关联 / 无线电状态 |
| `wifi-tpt` | Wi-Fi 流量活动 |
| `activity` | CPU 活动（如支持） |
| `off` | 关闭 |

### 自定义动画与夜间模式

每对数值表示开关状态（1/0）及持续时间（毫秒）。夜间时间留空则禁用定时。

```sh
TESTING_COLOR=white
TESTING_EFFECT=custom
CUSTOM_STEPS='1 150 0 150 1 300 0 150 1 600 0 800'
NIGHT_START='23:00'
NIGHT_END='07:00'
```

## 手动控制

```sh
/etc/init.d/spooky-led stop
spooky-led show white wave
spooky-led show orange fast
spooky-led show blue heartbeat
/etc/init.d/spooky-led start
```

## 自动检测器（可选）

将 `DETECT_CPU`、`DETECT_THERMAL`、`DETECT_DEVICE` 或 `DETECT_INTERNET` 设为 `1`。默认全部关闭，包括网络探测。CPU 根据 `/proc/stat` 差值计算（默认 85%）；温度采用可读热区最高值（默认 80°C），均有 5 点回差。设备提醒依据 dnsmasq DHCP 租约变化，不代表全部在线客户端，启动时不提醒现有租约。ICMP 默认每 30 秒或更久检测指定 IPv4（1.1.1.1），连续两次失败或成功才改变状态，不代表整个互联网或 VPN 可用性。优先级：ZMS 错误/测试/未知 → 温度 → 网络 → CPU → 新租约 → 外部事件 → 夜间 → 正常。仅在正常状态时采样，不记录客户端标识。旧配置保留，缺少的检测选项默认关闭。

## 外部事件

`spooky-led event ssh 30` 请求显示 SSH 事件 30 秒，`spooky-led clear-event` 清除事件。外部脚本可触发 `ssh`、`internet`、`cpu`、`thermal`、`security`、`device`、`update`、`strategy`。这些命令是外部事件接口；CPU、温度、设备和网络也支持可选自动检测。`STRATEGY_ALERT_SECONDS` 可启用策略变更检测。优先级更高的自动状态可覆盖事件。

## 卸载

配置文件 `/etc/spooky-led.conf` 会保留。

```sh
/etc/init.d/spooky-led stop
/etc/init.d/spooky-led disable
rm -f /etc/init.d/spooky-led /usr/sbin/spooky-led
rm -f /tmp/spooky-led.event
/etc/init.d/led restart
```

## 注意事项

- 仅支持开关的 GPIO LED 使用脉冲波模拟呼吸效果。可用效果取决于内核触发器。
- VPN 状态来自 Steer，不是独立的流量检测或断网保护。
- 安装前建议备份路由器配置。完整软件包尚未进行全面硬件测试。

## 免责声明

项目创意及需求由用户提出，源代码及文档由 ChatGPT（OpenAI）辅助生成。非官方实验性软件，按现状提供。

[更新日志](CHANGELOG.md) · [参与贡献](CONTRIBUTING.md)
