# Spooky LED

![Spooky LED — Give your router a heartbeat](assets/banner.svg)

[![OpenWrt](https://img.shields.io/badge/OpenWrt-00B5E2?logo=openwrt&logoColor=white)](https://openwrt.org/) ![Shell](https://img.shields.io/badge/Shell-ash-4EAA25) ![Status](https://img.shields.io/badge/status-experimental-orange) ![AI](https://img.shields.io/badge/AI-assisted-blueviolet)

[![CI](https://github.com/Farmilarington/Spooky-LED/actions/workflows/syntax.yml/badge.svg)](https://github.com/Farmilarington/Spooky-LED/actions/workflows/syntax.yml) [![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)

[English](README.md) · [Русский](README.ru.md) · [简体中文](README.zh-CN.md)

Настраиваемая индикация OpenWrt: эффекты LED, интеграция ZMS / Zapret / Steer, локальные события, ночной режим и пресеты.

**Экспериментальная бета 0.7.0.** Только OpenWrt, не заводская прошивка. Нужны два отдельных управляемых LED-канала. Автотесты и обе сборки успешны, установка на реальных роутерах и интеграция LuCI ещё не проверены полностью. Сначала сделайте резервную копию.

## Начать отсюда

### Выберите способ установки

| Прошивка / задача | Скачать | Инструкция |
| --- | --- | --- |
| OpenWrt 24.10 / opkg | [Скачать IPK ZIP](https://github.com/Farmilarington/Spooky-LED/actions/runs/46661613218/artifacts/15495655871) | [Установка IPK](guides/START.ru.md#ipk) |
| OpenWrt 25.12 / apk | [Скачать APK ZIP](https://github.com/Farmilarington/Spooky-LED/actions/runs/46661613218/artifacts/15494507962) | [Установка APK](guides/START.ru.md#apk) |
| Другая версия / нет аккаунта GitHub | [Скачать проверенные исходники ZIP](https://github.com/Farmilarington/Spooky-LED/archive/4c80c5f7fce99e14c961c43cdf4a83f2b90ded6140e6ff1b32704517e31b478b.zip) | [Установка из архива](guides/START.ru.md#source) |
| Просто попробовать эффекты | [Открыть конфигуратор](https://farmilarington.github.io/Spooky-LED/) | Без установки |

В ZIP с пакетами находятся контроллер, необязательный LuCI и SHA256SUMS. Для скачивания артефактов GitHub Actions нужен вход в GitHub; эти артефакты доступны до 31 декабря 2026 года. Если ссылка не работает, откройте [страницу сборки](https://github.com/Farmilarington/Spooky-LED/actions/runs/46661613218) либо используйте постоянный архив исходников выше. Отдельного релиза и доверенного пакетного репозитория пока нет.

**После установки:** LuCI → Службы → Spooky LED → выбрать LED и режим мониторинга → сохранить → перезапустить. [Подробная инструкция первого запуска](guides/START.ru.md#setup).

[Пошаговая инструкция](guides/START.ru.md) · [Все настройки и эффекты](guides/REFERENCE.ru.md) · [Сборка пакетов](packaging/README.md) · [Сообщить об ошибке](https://github.com/Farmilarington/Spooky-LED/issues/new/choose) · [История изменений](CHANGELOG.md)

[Лицензия MIT](LICENSE). Неофициальный проект, созданный с помощью ChatGPT (OpenAI), предоставляется как есть.
