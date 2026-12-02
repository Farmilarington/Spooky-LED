# Spooky LED

![Spooky LED — Give your router a heartbeat](assets/banner.svg)

[![OpenWrt](https://img.shields.io/badge/OpenWrt-00B5E2?logo=openwrt&logoColor=white)](https://openwrt.org/) ![Shell](https://img.shields.io/badge/Shell-ash-4EAA25) ![Status](https://img.shields.io/badge/status-experimental-orange) ![AI](https://img.shields.io/badge/AI-assisted-blueviolet)

[![CI](https://github.com/Farmilarington/Spooky-LED/actions/workflows/syntax.yml/badge.svg)](https://github.com/Farmilarington/Spooky-LED/actions/workflows/syntax.yml) [![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)

[English](README.md) · [Русский](README.ru.md) · [简体中文](README.zh-CN.md)

Настраиваемая индикация OpenWrt: эффекты LED, интеграция ZMS / Zapret / Steer, локальные события, ночной режим и пресеты.

**Экспериментальная бета 0.7.0.** Только OpenWrt, не заводская прошивка. Нужны два отдельных управляемых LED-канала. Автотесты и обе сборки успешны, установка на реальных роутерах и интеграция LuCI ещё не проверены полностью. Сначала сделайте резервную копию.

## Начать отсюда

[**Установить Spooky LED →**](https://farmilarington.github.io/Spooky-LED/install.html?lang=ru) · [Совместимость роутеров / отправить отчёт](https://farmilarington.github.io/Spooky-LED/compatibility.html?lang=ru)

### Выберите способ установки

| Прошивка / задача | Скачать | Инструкция |
| --- | --- | --- |
| OpenWrt 24.10 / opkg | [Скачать IPK ZIP](https://github.com/Farmilarington/Spooky-LED/actions/runs/46725535242/artifacts/15530806173) | [Установка IPK](guides/START.ru.md#ipk) |
| OpenWrt 25.12 / apk | [Скачать APK ZIP](https://github.com/Farmilarington/Spooky-LED/actions/runs/46725535242/artifacts/15528112932) | [Установка APK](guides/START.ru.md#apk) |
| Другая версия / нет аккаунта GitHub | [Скачать проверенные исходники ZIP](https://github.com/Farmilarington/Spooky-LED/archive/11c76bfb4a090d81d610286840a0b3b0c33d8718b3a57f478f42df16b2a9b819.zip) | [Установка из архива](guides/START.ru.md#source) |
| Просто попробовать эффекты | [Открыть конфигуратор](https://farmilarington.github.io/Spooky-LED/) | Без установки |

В ZIP с пакетами находятся контроллер, необязательный LuCI и SHA256SUMS. Для скачивания артефактов GitHub Actions нужен вход в GitHub; эти артефакты доступны до 31 декабря 2026 года. Если ссылка не работает, откройте [страницу сборки](https://github.com/Farmilarington/Spooky-LED/actions/runs/46725535242) либо используйте постоянный архив исходников выше. Отдельного релиза и доверенного пакетного репозитория пока нет.

**После установки:** LuCI → Службы → Spooky LED → выбрать LED и режим мониторинга → сохранить → перезапустить. [Подробная инструкция первого запуска](guides/START.ru.md#setup).

<details>
<summary>Шесть пресетов и их истории</summary>

## Найди свой стиль

<img src="assets/presets/heartbeat.svg" width="30" height="30" alt=""> **Heartbeat** — На каждый день. Синее сердцебиение, белое дыхание при тесте, быстрое оранжевое мигание при ошибке.

*Кажется, внутри что-то живое.*

<img src="assets/presets/ghost.svg" width="30" height="30" alt=""> **Ghost** — Для спокойного сетапа. Белое дыхание, белая волна при тесте и двойная оранжевая вспышка при ошибке.

*Призрак поселился в оболочке.*

<img src="assets/presets/stealth.svg" width="30" height="30" alt=""> **Stealth** — Для спальни и тёмного рабочего места. В норме и при тесте свет выключен, ошибка — короткие оранжевые импульсы.

*Никто не видит. Но он на посту.*

<img src="assets/presets/cyberpunk.svg" width="30" height="30" alt=""> **Cyberpunk** — Для кастомной сборки и ночного сетапа. Неровные синие импульсы, белая волна при тесте, тройная оранжевая вспышка при ошибке.

*Найт-Сити звонил. Роутер отклонил соединение.*

<img src="assets/presets/minimal.svg" width="30" height="30" alt=""> **Minimal** — Для тех, кому нужен понятный статус без постоянного мигания. Синий свет, медленный белый при тесте, постоянный оранжевый при ошибке.

*Меньше света, больше смысла.*

<img src="assets/presets/network-monitor.svg" width="30" height="30" alt=""> **Network Monitor** — Для наблюдения за линком и активностью интерфейса. Синий netdev, белое сердцебиение при тесте, быстрая оранжевая ошибка. Нужен триггер netdev.

*Пульс, измеряемый пакетами.*

Пресеты меняют четыре основных профиля, но не режим мониторинга и не дополнительные события. Белый включает оба канала; фактический цвет зависит от железа. Stealth не отключает все дополнительные события. Network Monitor требует netdev.

</details>

[Пошаговая инструкция](guides/START.ru.md) · [Все настройки и эффекты](guides/REFERENCE.ru.md) · [Сборка пакетов](packaging/README.md) · [Сообщить об ошибке](https://github.com/Farmilarington/Spooky-LED/issues/new/choose) · [История изменений](CHANGELOG.md)

[Лицензия MIT](LICENSE). Неофициальный проект, созданный с помощью ChatGPT (OpenAI), предоставляется как есть.
