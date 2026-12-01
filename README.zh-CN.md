# Spooky LED

![Spooky LED — Give your router a heartbeat](assets/banner.svg)

[![OpenWrt](https://img.shields.io/badge/OpenWrt-00B5E2?logo=openwrt&logoColor=white)](https://openwrt.org/) ![Shell](https://img.shields.io/badge/Shell-ash-4EAA25) ![Status](https://img.shields.io/badge/status-experimental-orange) ![AI](https://img.shields.io/badge/AI-assisted-blueviolet)

[![CI](https://github.com/Farmilarington/Spooky-LED/actions/workflows/syntax.yml/badge.svg)](https://github.com/Farmilarington/Spooky-LED/actions/workflows/syntax.yml) [![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)

[English](README.md) · [Русский](README.ru.md) · [简体中文](README.zh-CN.md)

OpenWrt LED 控制器：灯光效果、可选 ZMS / Zapret / Steer 集成、本地检测、夜间模式和预设。

**实验性 Beta 0.7.0。** 仅适用于 OpenWrt，需要两个独立可控的 LED 通道。自动测试及两种软件包构建已通过，实机安装与 LuCI 集成尚未全面验证，请先备份。

## 从这里开始

### 选择安装方式

| 固件 / 目标 | 下载 | 指南 |
| --- | --- | --- |
| OpenWrt 24.10 / opkg | [下载 IPK ZIP](https://github.com/Farmilarington/Spooky-LED/actions/runs/46661613218/artifacts/15495655871) | [IPK 安装](guides/START.zh-CN.md#ipk) |
| OpenWrt 25.12 / apk | [下载 APK ZIP](https://github.com/Farmilarington/Spooky-LED/actions/runs/46661613218/artifacts/15494507962) | [APK 安装](guides/START.zh-CN.md#apk) |
| 其他版本 / 无 GitHub 账号 | [下载已测试源码 ZIP](https://github.com/Farmilarington/Spooky-LED/archive/4c80c5f7fce99e14c961c43cdf4a83f2b90ded6140e6ff1b32704517e31b478b.zip) | [源码安装](guides/START.zh-CN.md#source) |
| 只想预览效果 | [打开配置工具](https://farmilarington.github.io/Spooky-LED/) | 无需安装 |

软件包 ZIP 包含控制器、可选 LuCI 组件及 SHA256SUMS。下载 GitHub Actions 构建产物需要登录；这些产物于 2026 年 12 月 31 日过期。若无法下载，请打开[构建页面](https://github.com/Farmilarington/Spooky-LED/actions/runs/46661613218)或使用上方长期有效的源码归档。尚未发布正式版本或可信软件源。

**安装后：** LuCI → 服务 → Spooky LED → 选择 LED 和监控模式 → 保存 → 重启。[首次配置步骤](guides/START.zh-CN.md#setup)。

[逐步安装指南](guides/START.zh-CN.md) · [全部设置与效果](guides/REFERENCE.zh-CN.md) · [软件包构建](packaging/README.md) · [报告问题](https://github.com/Farmilarington/Spooky-LED/issues/new/choose) · [更新日志](CHANGELOG.md)

[MIT 许可证](LICENSE)。ChatGPT（OpenAI）辅助开发的非官方项目，按现状提供。
