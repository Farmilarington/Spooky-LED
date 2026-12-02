# Hardware testing / Проверка оборудования / 实机测试

[Compatibility center](https://farmilarington.github.io/Spooky-LED/compatibility.html)

<a id="en"></a>
## English

Use a spare OpenWrt router and back up settings through LuCI before changing anything. First use the read-only commands in the compatibility center; check the physical LED names and triggers. Two distinct controllable LED channels are required in 0.7.0. Do not select Wi-Fi radio LEDs.

If the pair is suitable, follow [installation](START.en.md). Test standalone mode before ZMS; leave optional detectors off initially. Verify installation, start, normal LED effects, LuCI save/restart, reboot/autostart (only when safe), then removal. Never deliberately interrupt a production VPN or network. If the device is not suitable, stop and report that result.

To stop the service and restore configured OpenWrt LED rules if the standard service exists:

```sh
/etc/init.d/spooky-led stop
/etc/init.d/spooky-led disable
[ ! -x /etc/init.d/led ] || /etc/init.d/led restart
```

Use the compatibility report builder or issue template. Share only necessary LED names/triggers and sanitized errors. A report should specify model, hardware revision, OpenWrt version and exact package or source commit. Mark untested items as such. Maintainers review reports manually; verified installation means a report documents installation and first start on that revision, not every effect or all firmware versions.

<a id="ru"></a>
## Русский

Используйте запасной роутер с OpenWrt и сделайте резервную копию настроек через LuCI. Сначала выполните команды только для чтения на странице совместимости. Проверьте два физических LED и доступные триггеры. В 0.7.0 нужны два отдельных управляемых канала; не выбирайте LED радиомодулей Wi-Fi.

Если пара подходит, следуйте [инструкции установки](START.ru.md). Сначала проверьте standalone, оставьте детекторы выключенными. Проверьте установку, запуск, обычные эффекты, сохранение и перезапуск в LuCI, перезагрузку и автозапуск (только когда безопасно), удаление. Не отключайте рабочую сеть или VPN ради теста. Если устройство не подходит, остановитесь и сообщите результат.

Чтобы остановить Spooky LED и вернуть настроенные штатные LED-правила, используйте команды выше (если стандартная служба LED существует).

Отправьте отчёт через сайт или шаблон Issue. Указывайте модель, аппаратную ревизию, версию OpenWrt и точный пакет/коммит; непроверенное отмечайте отдельно. Не публикуйте IP/MAC, серийные номера, пароли, VPN-ключи и полные конфиги. Сопровождающий вручную проверяет отчёт. Подтверждённая установка означает проверку установки и первого запуска на указанной ревизии, а не всех эффектов и прошивок.

<a id="zh"></a>
## 简体中文

使用备用 OpenWrt 路由器，先在 LuCI 备份配置。执行兼容性页面的只读命令，确认两个物理 LED 及触发器。0.7.0 需要两个独立可控通道，勿选择 Wi-Fi 无线电 LED。

符合要求后参阅[安装指南](START.zh-CN.md)。先测试独立模式，暂时关闭可选检测器。检查安装、首次启动、灯光、LuCI 保存重启、设备重启与开机启动（安全时）、卸载。不要为了测试而中断生产网络或 VPN。不兼容时停止并报告。

可使用上方命令停止服务，并在标准 LED 服务存在时恢复已有 LED 规则。报告注明型号、硬件版本、OpenWrt 版本及确切软件包或提交。未测试项目标注未测试。不要提交 IP/MAC、序列号、密码、VPN 密钥或完整配置。维护者手动审核报告；已验证安装仅表示该版本设备的安装和首次启动有报告支持，不代表所有效果或固件。
