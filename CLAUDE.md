# SoundCloud macOS Client

## Команды

```bash
swift build                    # Собрать проект
swift run SoundCloud           # Запустить приложение
swift test                     # Запустить тесты (swift-testing, не XCTest)
open Package.swift             # Открыть в Xcode, Cmd+R для запуска
```

## Архитектура

Два таргета SPM:
- `SoundCloudCore` — бизнес-логика, модели, API, сервисы. Без UI-зависимостей.
- `SoundCloud` — SwiftUI приложение, зависит от SoundCloudCore.

```
Sources/SoundCloudCore/
  API/             — HTTP клиент (SoundCloudAPI), endpoints, ClientIDProvider
  Models/          — Track, User, Playlist, Waveform, SearchResult, Transcoding
  Services/        — AudioPlayer, PersistenceService, ImageCache, KeychainHelper, WaveformService

Sources/SoundCloud/
  App/             — SoundCloudApp (@main), AppState (DI контейнер), Router
  Views/           — MVVM: каждый экран = View + ViewModel
  Utilities/       — Theme (design tokens)
```

## Паттерны

- **MVVM**: View + ViewModel для каждого экрана (Home, Search, Profile, Playlist, TrackDetail, Likes)
- **AppState** — `@Observable @MainActor`, центральный DI контейнер, создаётся в @main
- **Observation framework** (`@Observable`) вместо Combine
- **async/await** повсеместно, `Task {}` для запуска из sync контекста
- **swift-testing** для тестов (не XCTest), JSON fixtures в `Tests/SoundCloudCoreTests/Fixtures/`

## Gotchas

- `ClientIDProvider` парсит HTML soundcloud.com, ищет JS бандлы, извлекает `client_id` регулярками. Кеш 24ч. Может ломаться при изменениях SoundCloud.
- `SoundCloudAPI` помечен `@unchecked Sendable` — потокобезопасность вручную
- API retry: exponential backoff (3 попытки) в `performWithRetry`
- OAuth токен вводится вручную — нет OAuth flow
- Persist: состояние плеера и история сохраняются в JSON через FileManager

## Стиль кода

- Swift 6.0 strict concurrency
- macOS 14+ (Sonoma)
- Коммиты и комментарии на русском
- Код и переменные на английском
