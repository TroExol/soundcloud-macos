<p align="center">
  <img src="https://developers.soundcloud.com/assets/logo_black-8bf7b48b18d16f28d30e1b400e6b2e2a.png" alt="SoundCloud" width="200"/>
</p>

<h1 align="center">SoundCloud for macOS</h1>

<p align="center">
  <strong>Нативный macOS клиент для SoundCloud, написанный на SwiftUI.</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Platform-macOS_14+-blue?style=for-the-badge&logo=apple" alt="macOS 14+"/>
  <img src="https://img.shields.io/badge/Swift-6.0-orange?style=for-the-badge&logo=swift" alt="Swift 6.0"/>
  <img src="https://img.shields.io/badge/UI-SwiftUI-purple?style=for-the-badge" alt="SwiftUI"/>
</p>

---

Полнофункциональный десктопный клиент для стриминга музыки с SoundCloud. Поддержка воспроизведения через HLS/Progressive, интеграция с Media Control macOS, мини-плеер в Menu Bar и тёмный интерфейс в стиле SoundCloud.

## Возможности

| Категория | Что умеет |
|-----------|-----------|
| **Воспроизведение** | Play/Pause, Next/Previous, перемотка, громкость, Repeat (off/track/queue), Shuffle |
| **Главная** | Тренды, топ-чарты с пагинацией |
| **Поиск** | Треки, исполнители, плейлисты — с дебаунсом |
| **Библиотека** | Плейлисты, история прослушивания |
| **Лайки** | Просмотр лайкнутых треков (требуется авторизация) |
| **Профили** | Страница артиста с табами (треки, плейлисты) |
| **macOS интеграция** | Menu Bar мини-плеер, Media Control (Control Center), клавиатурные шорткаты |
| **Сохранение состояния** | Очередь, громкость, режимы repeat/shuffle восстанавливаются при перезапуске |

## Quick Start

```bash
# Клонировать и запустить
git clone <repo-url>
cd soundcloud
swift run SoundCloud
```

Или открыть в Xcode:

```bash
open Package.swift
# Cmd+R для запуска
```

<details>
<summary>Собрать .app бандл</summary>

```bash
swift build -c release

mkdir -p SoundCloud.app/Contents/MacOS
cp .build/release/SoundCloud SoundCloud.app/Contents/MacOS/

open SoundCloud.app
```

</details>

## Требования

- **macOS** 14.0+ (Sonoma)
- **Xcode** 16.0+ (Swift 6.0)
- Подключение к интернету

## Tech Stack

| Слой | Технология |
|------|------------|
| UI | SwiftUI + AppKit (Menu Bar) |
| Реактивность | `@Observable` (Observation framework) |
| Аудио | AVFoundation (AVPlayer) |
| Сеть | URLSession + async/await |
| Хранение | FileManager (JSON) + Keychain |
| Media Control | MediaPlayer (Now Playing) |
| Сеть мониторинг | Network framework (NWPathMonitor) |
| Тесты | swift-testing |
| Сборка | Swift Package Manager |

## Архитектура

```
soundcloud/
├── Sources/
│   ├── SoundCloudCore/           # Библиотека (бизнес-логика)
│   │   ├── API/                  # HTTP клиент, endpoints
│   │   ├── Models/               # Track, User, Playlist, ...
│   │   └── Services/             # AudioPlayer, Auth, Persistence, ...
│   └── SoundCloud/               # Приложение (UI)
│       ├── App/                  # @main, AppState, Router
│       ├── Views/                # Экраны (Home, Search, Library, ...)
│       │   ├── Player/           # PlayerBar, Queue, Waveform
│       │   ├── MenuBar/          # Мини-плеер в Menu Bar
│       │   └── Components/       # TrackCard, TrackRow, CachedImage
│       └── Utilities/            # Theme (design tokens)
└── Tests/
    └── SoundCloudCoreTests/      # Тесты API, моделей, плеера
```

**Паттерны:** MVVM, Dependency Injection, Actors (потокобезопасный кеш), async/await.

## Тестирование

```bash
swift test
```

Покрытие: логика плеера (shuffle, repeat, skip, очередь), API запросы, декодирование моделей, persistence, waveforms.

## Ограничения

- OAuth токен вводится вручную (нет встроенного OAuth flow)
- Только чтение — нет загрузки треков или создания плейлистов
- SoundCloud может ограничивать доступ при rate limiting
- Только macOS (нет iOS версии)

## Лицензия

MIT
