# Spooky LED

![Spooky LED — Give your router a heartbeat](assets/banner.svg)

[![OpenWrt](https://img.shields.io/badge/OpenWrt-00B5E2?logo=openwrt&logoColor=white)](https://openwrt.org/) ![Shell](https://img.shields.io/badge/Shell-ash-4EAA25) ![Status](https://img.shields.io/badge/status-experimental-orange) ![AI](https://img.shields.io/badge/AI-assisted-blueviolet)

[![CI](https://github.com/Farmilarington/Spooky-LED/actions/workflows/syntax.yml/badge.svg)](https://github.com/Farmilarington/Spooky-LED/actions/workflows/syntax.yml) [![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)

[English](README.md) · [Русский](README.ru.md) · [简体中文](README.zh-CN.md)

Настраиваемая LED-индикация для OpenWrt с интеграцией ZMS / Zapret / Steer. Изначально создана для Xiaomi AX3000T, но имена светодиодов и доступные эффекты можно адаптировать к другим роутерам.

## Возможности

- Цвета, анимации, свои последовательности и ручное управление.
- Индикация VPN и автоподбора стратегий Zapret.
- Ночной режим, внешние события и автозапуск.

[Скачать ZIP](https://github.com/Farmilarington/Spooky-LED/archive/refs/heads/main.zip) · [Сообщить об ошибке](https://github.com/Farmilarington/Spooky-LED/issues/new/choose)

## Установка пакетами (экспериментально)

[Инструкция по APK/IPK](packaging/README.md) · [Сборки GitHub Actions](https://github.com/Farmilarington/Spooky-LED/actions/workflows/packages.yml). IPK для OpenWrt 24.10, APK для 25.12. Скачивайте артефакты только успешной сборки нужного формата. Установка из исходников ниже остаётся доступной. Установка пакетов на реальном роутере ещё не проверена.

## Установка

### Быстрая установка с роутера

Выполните через SSH от root. Архив скачивается и распаковывается перед запуском установщика, поэтому код можно предварительно изучить:

```sh
cd /tmp
wget -O spooky-led.tar.gz https://github.com/Farmilarington/Spooky-LED/archive/refs/heads/main.tar.gz
tar -xzf spooky-led.tar.gz
cd Spooky-LED-main
sh install.sh
```

[Открыть онлайн-конфигуратор](https://farmilarington.github.io/Spooky-LED/). Если ZMS не установлен, укажите `MONITOR_MODE=standalone` в `/etc/spooky-led.conf` и перезапустите службу. В этом режиме обычный профиль, ночное расписание и внешние события работают без запросов к ZMS. Команда `spooky-led state` показывает текущее автоматическое состояние.


Скачайте архив репозитория или релиза, распакуйте и перенесите файлы на роутер (SCP/SFTP). Откройте каталог через SSH под root и выполните:

```sh
sh install.sh
```

Установщик скопирует файлы и включит службу. Сначала остановите другие контроллеры LED. Для автоматической индикации нужен ZMS с соответствующим API, для ручных эффектов ZMS не нужен.

## Обнаружение LED и диагностика

`spooky-led leds` показывает имена LED, максимальную яркость и триггеры. `spooky-led detect` предлагает пару только при однозначном совпадении синего и жёлтого/оранжевого статусных LED; конфигурацию не изменяет. `spooky-led doctor` проверяет профили и наличие ZMS. При предупреждениях установщик не запускает и не включает службу автоматически. В LuCI можно подставить найденную пару в форму, проверить совместимость, сохранить и перезапустить службу. Пока требуются два разных канала; неподдерживаемые эффекты необходимо перенастроить вручную.

## Интерфейс LuCI (опционально)

Установите основной контроллер, затем выполните `sh install-luci.sh` из распакованного архива. В LuCI откройте **Службы → Spooky LED**. Доступны настройки, профили, управление службой и проверка реальных LED. При установке перезапускается rpcd; при необходимости войдите снова. [Подробности и удаление](luci/README.md). Экспериментальная версия, аппаратная проверка впереди.

## Настройка

### Визуальный конфигуратор

[Скачать конфигуратор](https://raw.githubusercontent.com/Farmilarington/Spooky-LED/main/docs/index.html) (сохраните как `index.html` и откройте в браузере) или откройте `docs/index.html` из архива. Выберите событие, цвет и эффект, настройте скорость и скачайте `spooky-led.conf`. Доступны русский, английский и китайский. Подключение к роутеру, сервер и регистрация не нужны. Сохраните старый конфиг, перенесите новый в `/etc/spooky-led.conf` и перезапустите службу. Для онлайн-версии можно включить GitHub Pages из папки `/docs` ветки `main`.


Измените `/etc/spooky-led.conf`. Стандартный профиль:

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

После изменения настроек: `/etc/init.d/spooky-led restart`.

Для другого роутера укажите `BLUE_LED` и `ORANGE_LED` из `/sys/class/leds/`. `white` включает оба канала; фактический цвет зависит от оборудования. `REQUIRE_VPN=0` проверяет Steer без требования основного VPN.

## Пресеты оформления

Heartbeat, Ghost, Stealth, Cyberpunk, Minimal и Network Monitor доступны в LuCI и онлайн-конфигураторе. Экспортируйте оформление в JSON или вставьте чужой пресет. Импорт меняет только цвета, эффекты и тайминги; имена LED, VPN, детекторы и адреса сохраняются. Пресет меняет форму, сохранение выполняется отдельно. Network Monitor требует netdev; RGB пока не поддерживается двухканальным контроллером.

## Эффекты

| Эффект | Описание |
| --- | --- |
| `steady` | Постоянное свечение |
| `heartbeat` | Сердцебиение |
| `breath` | Дыхание или волна импульсов |
| `wave` | Волна импульсов |
| `slow` | Медленное мигание |
| `fast` | Быстрое мигание |
| `double` | Двойная вспышка |
| `triple` | Тройная вспышка |
| `pulse` | Короткий импульс |
| `alternate` | Чередование каналов |
| `custom` | Своя анимация |
| `morse` | SOS |
| `timer` | Настраиваемый таймер |
| `netdev` | Сетевая активность |
| `wifi-rx / wifi-tx` | Приём / передача Wi-Fi |
| `wifi-assoc / wifi-radio` | Ассоциация / радио Wi-Fi |
| `wifi-tpt` | Активность Wi-Fi |
| `activity` | Активность CPU (при поддержке) |
| `off` | Выключено |

### Свои анимации и ночной режим

Каждая пара — состояние (1/0) и время в миллисекундах. Пустое время отключает ночной режим.

```sh
TESTING_COLOR=white
TESTING_EFFECT=custom
CUSTOM_STEPS='1 150 0 150 1 300 0 150 1 600 0 800'
NIGHT_START='23:00'
NIGHT_END='07:00'
```

## Ручное управление

```sh
/etc/init.d/spooky-led stop
spooky-led show white wave
spooky-led show orange fast
spooky-led show blue heartbeat
/etc/init.d/spooky-led start
```

## Автоматические детекторы (опционально)

Установите `DETECT_CPU`, `DETECT_THERMAL`, `DETECT_DEVICE` или `DETECT_INTERNET` в `1` через конфиг, LuCI или онлайн-конфигуратор. По умолчанию всё выключено, включая сетевые запросы. CPU измеряется по `/proc/stat` (порог 85%), температура — максимум доступных термозон Linux (80°C); гистерезис 5 пунктов. Новые устройства определяются по изменению DHCP-аренд dnsmasq, не по всем активным клиентам; при старте существующие аренды не вызывают вспышку. ICMP проверяет заданный IPv4 (1.1.1.1) каждые 30 секунд или реже, требуется две последовательные ошибки/успеха. Это не проверка всего интернета или VPN. Приоритет: ошибка/тест/неизвестный статус ZMS → температура → интернет → CPU → новая аренда → внешнее событие → ночь → норма. Детекторы опрашиваются только при нормальном состоянии мониторинга. Идентификаторы клиентов не записываются детекторами на диск или в журнал. Старые конфиги сохраняются, отсутствующие детекторы выключены.

## Внешние события

`spooky-led event ssh 30` запрашивает индикацию SSH на 30 секунд; `spooky-led clear-event` отменяет событие. Внешние скрипты могут вызывать `ssh`, `internet`, `cpu`, `thermal`, `security`, `device`, `update`, `strategy`. Эти команды являются внешними хуками; для CPU, температуры, устройств и интернета также доступны автоматические детекторы. `STRATEGY_ALERT_SECONDS` включает опциональное обнаружение смены стратегии. Приоритетные состояния могут перекрывать события.

## Удаление

Конфигурация остаётся в `/etc/spooky-led.conf`.

```sh
/etc/init.d/spooky-led stop
/etc/init.d/spooky-led disable
rm -f /etc/init.d/spooky-led /usr/sbin/spooky-led
rm -f /tmp/spooky-led.event
/etc/init.d/led restart
```

## Примечания

- GPIO без регулировки яркости имитирует дыхание волной импульсов. Эффекты зависят от триггеров ядра.
- Статус VPN берётся из Steer, это не независимая проверка трафика и не kill switch.
- Сохраните конфигурацию роутера. Итоговая сборка не прошла полное аппаратное тестирование.

## Дисклеймер

Идея и требования предложены пользователем. Код и документация созданы с помощью ChatGPT (OpenAI). Неофициальный экспериментальный проект, предоставляется как есть.

[История изменений](CHANGELOG.md) · [Участие в проекте](CONTRIBUTING.md)
