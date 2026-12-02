# Spooky LED

![Spooky LED — Give your router a heartbeat](assets/banner.svg)

[![OpenWrt](https://img.shields.io/badge/OpenWrt-00B5E2?logo=openwrt&logoColor=white)](https://openwrt.org/) ![Shell](https://img.shields.io/badge/Shell-ash-4EAA25) ![Status](https://img.shields.io/badge/status-experimental-orange) ![AI](https://img.shields.io/badge/AI-assisted-blueviolet)

[![CI](https://github.com/Farmilarington/Spooky-LED/actions/workflows/syntax.yml/badge.svg)](https://github.com/Farmilarington/Spooky-LED/actions/workflows/syntax.yml) [![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)

[English](README.md) · [Русский](README.ru.md) · [简体中文](README.zh-CN.md)

OpenWrt LED 控制器：灯光效果、可选 ZMS / Zapret / Steer 集成、本地检测、夜间模式和预设。

**实验性 Beta 0.7.0。** 仅适用于 OpenWrt，需要两个独立可控的 LED 通道。自动测试及两种软件包构建已通过，实机安装与 LuCI 集成尚未全面验证，请先备份。

## 从这里开始

[**安装 Spooky LED →**](https://farmilarington.github.io/Spooky-LED/install.html?lang=zh) · [路由器兼容性 / 提交测试报告](https://farmilarington.github.io/Spooky-LED/compatibility.html?lang=zh)

### 选择安装方式

| 固件 / 目标 | 下载 | 指南 |
| --- | --- | --- |
| OpenWrt 24.10 / opkg | [下载 IPK ZIP](https://github.com/Farmilarington/Spooky-LED/actions/runs/46725535242/artifacts/15530806173) | [IPK 安装](guides/START.zh-CN.md#ipk) |
| OpenWrt 25.12 / apk | [下载 APK ZIP](https://github.com/Farmilarington/Spooky-LED/actions/runs/46725535242/artifacts/15528112932) | [APK 安装](guides/START.zh-CN.md#apk) |
| 其他版本 / 无 GitHub 账号 | [下载已测试源码 ZIP](https://github.com/Farmilarington/Spooky-LED/archive/11c76bfb4a090d81d610286840a0b3b0c33d8718b3a57f478f42df16b2a9b819.zip) | [源码安装](guides/START.zh-CN.md#source) |
| 只想预览效果 | [打开配置工具](https://farmilarington.github.io/Spooky-LED/) | 无需安装 |

软件包 ZIP 包含控制器、可选 LuCI 组件及 SHA256SUMS。下载 GitHub Actions 构建产物需要登录；这些产物于 2026 年 12 月 31 日过期。若无法下载，请打开[构建页面](https://github.com/Farmilarington/Spooky-LED/actions/runs/46725535242)或使用上方长期有效的源码归档。尚未发布正式版本或可信软件源。

**安装后：** LuCI → 服务 → Spooky LED → 选择 LED 和监控模式 → 保存 → 重启。[首次配置步骤](guides/START.zh-CN.md#setup)。

<details>
<summary>六种预设与故事</summary>

## 选择你的风格

<img src="assets/presets/heartbeat.svg" width="30" height="30" alt=""> **Heartbeat** — 日常使用。蓝色心跳、测试时白色呼吸、故障时橙色快闪。

*机器内部似乎有什么活着。*

<img src="assets/presets/ghost.svg" width="30" height="30" alt=""> **Ghost** — 安静的桌面。白色呼吸、测试时白色波动、故障时橙色双闪。

*幽灵住进了外壳。*

<img src="assets/presets/stealth.svg" width="30" height="30" alt=""> **Stealth** — 适合卧室和暗光环境。正常与测试时熄灭，故障时橙色短脉冲。

*无人看见，却始终值守。*

<img src="assets/presets/cyberpunk.svg" width="30" height="30" alt=""> **Cyberpunk** — 适合个性化设备。蓝色不规则脉冲、测试时白色波动、故障时橙色三闪。

*夜之城来电，路由器拒绝连接。*

<img src="assets/presets/minimal.svg" width="30" height="30" alt=""> **Minimal** — 适合不喜欢持续闪烁的人。蓝色常亮、测试时白色慢闪、故障时橙色常亮。

*更少灯光，更多信息。*

<img src="assets/presets/network-monitor.svg" width="30" height="30" alt=""> **Network Monitor** — 观察网络接口链路和活动。蓝色 netdev、测试时白色心跳、故障时橙色快闪。需支持 netdev 触发器。

*用数据包测量心跳。*

预设修改四个主要配置，不修改监控模式或其他事件。白色启用两个通道，实际颜色取决于硬件。Stealth 不会关闭所有其他事件。Network Monitor 需要 netdev。

</details>

[逐步安装指南](guides/START.zh-CN.md) · [全部设置与效果](guides/REFERENCE.zh-CN.md) · [软件包构建](packaging/README.md) · [报告问题](https://github.com/Farmilarington/Spooky-LED/issues/new/choose) · [更新日志](CHANGELOG.md)

[MIT 许可证](LICENSE)。ChatGPT（OpenAI）辅助开发的非官方项目，按现状提供。
