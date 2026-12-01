# Spooky LED — 参考手册

[返回安装](../README.zh-CN.md)

## LED 检测与诊断

`spooky-led leds` 列出 LED、亮度上限及内核触发器。`spooky-led detect` 仅在找到唯一的蓝色和黄色/橙色状态 LED 对时给出建议，不修改配置。`spooky-led doctor` 检查已保存配置和 ZMS 可用性。启动前检查 LED 对及核心轮询参数。可选触发器或暂时不可用的 ZMS 不阻止启动。手动升级保留原服务状态及开机启动设置。可在 LuCI 中应用建议、检查兼容性、保存后重启。当前仍需要两个不同的 LED 通道。

## 配置

安装与首次使用：[新手指南](START.zh-CN.md#setup)。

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

## 选择你的风格

**Heartbeat** — 日常使用。蓝色心跳、测试时白色呼吸、故障时橙色快闪。

*机器内部似乎有什么活着。*

**Ghost** — 安静的桌面。白色呼吸、测试时白色波动、故障时橙色双闪。

*幽灵住进了外壳。*

**Stealth** — 适合卧室和暗光环境。正常与测试时熄灭，故障时橙色短脉冲。

*无人看见，却始终值守。*

**Cyberpunk** — 适合个性化设备。蓝色不规则脉冲、测试时白色波动、故障时橙色三闪。

*夜之城来电，路由器拒绝连接。*

**Minimal** — 适合不喜欢持续闪烁的人。蓝色常亮、测试时白色慢闪、故障时橙色常亮。

*更少灯光，更多信息。*

**Network Monitor** — 观察网络接口链路和活动。蓝色 netdev、测试时白色心跳、故障时橙色快闪。需支持 netdev 触发器。

*用数据包测量心跳。*

预设修改四个主要配置，不修改监控模式或其他事件。白色启用两个通道，实际颜色取决于硬件。Stealth 不会关闭所有其他事件。Network Monitor 需要 netdev。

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

[Installation / удаление / 卸载](START.zh-CN.md)

## 注意事项

- 仅支持开关的 GPIO LED 使用脉冲波模拟呼吸效果。可用效果取决于内核触发器。
- VPN 状态来自 Steer，不是独立的流量检测或断网保护。
- 安装前建议备份路由器配置。完整软件包尚未进行全面硬件测试。

## 免责声明

项目创意及需求由用户提出，源代码及文档由 ChatGPT（OpenAI）辅助生成。非官方实验性软件，按现状提供。

[更新日志](../CHANGELOG.md) · [参与贡献](../CONTRIBUTING.md)
