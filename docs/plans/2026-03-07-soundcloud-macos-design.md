# SoundCloud macOS Client — Design Document

**Дата:** 2026-03-07
**Статус:** Утверждён

## Обзор

Нативный macOS-клиент SoundCloud на Swift + SwiftUI. Полнофункциональный аудиоплеер с поиском, лентой, лайками, плейлистами, профилями исполнителей, menu bar мини-плеером и интеграцией с media keys.

## Технологический стек

- **Язык:** Swift 5.9+
- **UI:** SwiftUI (macOS 14+)
- **Аудио:** AVFoundation (AVQueuePlayer)
- **Сеть:** URLSession + async/await
- **State:** @Observable (Observation framework)
- **Хранение:** Keychain (токены), UserDefaults (настройки), NSCache (изображения)
- **Сборка:** Xcode + Swift Package Manager

## Архитектура

Monolith SwiftUI приложение с разделением на слои:

```
SoundCloud/
├── App/
│   ├── SoundCloudApp.swift          // @main, WindowGroup + MenuBarExtra
│   └── AppState.swift               // Глобальное состояние, DI контейнер
├── API/
│   ├── SoundCloudAPI.swift          // HTTP клиент, client_id management
│   ├── Endpoints/                   // Search, Tracks, Users, Playlists, Charts
│   └── Models/                      // Codable DTO модели
├── Services/
│   ├── AudioPlayer.swift            // AVQueuePlayer обёртка, очередь, shuffle/repeat
│   ├── AuthService.swift            // OAuth2 через WKWebView
│   ├── ImageCache.swift             // NSCache + диск для обложек
│   └── NowPlayingService.swift      // MPNowPlayingInfoCenter + media keys
├── Views/
│   ├── Sidebar/                     // NavigationSplitView sidebar
│   ├── Home/                        // Чарты, trending, рекомендации
│   ├── Search/                      // Поиск треков/исполнителей/плейлистов
│   ├── Player/                      // Плеер + waveform визуализация
│   ├── Library/                     // Лайки, плейлисты, история
│   ├── Profile/                     // Профиль исполнителя
│   └── MenuBar/                     // Мини-плеер в menu bar
└── Utilities/
    ├── Theme.swift                  // Цвета, шрифты
    └── Extensions/
```

## SoundCloud API (api-v2)

### Получение client_id

1. Загрузка `soundcloud.com` через URLSession
2. Парсинг `<script src="...">` тегов
3. Загрузка JS-бандлов, извлечение `client_id` регуляркой
4. Кеш в UserDefaults с TTL 24 часа
5. При 401 — автоматическая перезагрузка

### Эндпоинты

Базовый URL: `https://api-v2.soundcloud.com`

| Эндпоинт | Метод | Описание |
|---|---|---|
| `/search` | GET | Поиск треков, пользователей, плейлистов |
| `/search/tracks` | GET | Поиск только треков |
| `/tracks/{id}` | GET | Детали трека |
| `/tracks/{id}/related` | GET | Похожие треки |
| `/users/{id}` | GET | Профиль пользователя |
| `/users/{id}/tracks` | GET | Треки пользователя |
| `/users/{id}/likes` | GET | Лайки пользователя |
| `/users/{id}/playlists` | GET | Плейлисты пользователя |
| `/charts` | GET | Чарты (top, trending по жанрам) |
| `/mixed-selections` | GET | Персональные рекомендации |
| `/stream` | GET | Лента подписок (OAuth) |
| `/me` | GET | Текущий пользователь (OAuth) |
| `/me/likes/{track_id}` | PUT/DELETE | Лайк/анлайк (OAuth) |

### Стриминг аудио

Трек содержит `media.transcodings[]` — массив объектов с:
- `url` — эндпоинт для получения прямой ссылки на поток
- `format.protocol` — `hls` или `progressive`
- `format.mime_type` — `audio/mpeg` и т.д.

Запрос: `GET {transcoding_url}?client_id={id}` → ответ `{ "url": "https://..." }` → прямая ссылка для AVPlayer.

### Авторизация

OAuth2 flow:
1. Открытие WKWebView с `https://soundcloud.com/connect?client_id=...&redirect_uri=...&response_type=token`
2. Пользователь логинится
3. Перехват redirect URL с `access_token` в fragment
4. Хранение токена в macOS Keychain

## UI дизайн

### Основное окно

NavigationSplitView:
- **Sidebar:** Home, Search, Library, Likes + секция пользовательских плейлистов
- **Content:** контентная область, зависит от выбранной секции
- **Player Bar:** закреплён внизу окна

### Player Bar

- Обложка трека (кликабельная → переход к треку)
- Название трека + исполнитель
- Кнопки: shuffle, previous, play/pause, next, repeat
- Waveform прогресс-бар (данные из SoundCloud `waveform_url`)
- Таймкод: текущее / общее время
- Громкость (слайдер)
- Кнопка лайка
- Кнопка очереди

### Waveform визуализация

SoundCloud предоставляет `waveform_url` для каждого трека — JSON с массивом значений высоты. Рендерим как кликабельный прогресс-бар: проигранная часть — оранжевая, оставшаяся — серая.

### Menu Bar мини-плеер

`MenuBarExtra` с `.window` стилем:
- Обложка + название + артист
- Previous / Play-Pause / Next
- Прогресс-бар
- Клик по обложке → фокус на основное окно

### Тема

- Фон: `#111111` (основной), `#1a1a1a` (карточки/sidebar)
- Акцент: `#FF5500` (SoundCloud orange)
- Текст: `#FFFFFF` (primary), `#999999` (secondary)
- Blur: `.ultraThinMaterial` для sidebar и player bar
- Скругления: 8px для карточек, 4px для кнопок

## Аудио-движок

- `AVQueuePlayer` для очереди воспроизведения
- HLS (`.m3u8`) как основной формат, progressive (`.mp3`) как fallback
- Shuffle: Fisher-Yates алгоритм, сохранение оригинального порядка
- Repeat: off / track / queue
- Gapless playback через предзагрузку следующего `AVPlayerItem`
- Volume control через `AVPlayer.volume`

## Системная интеграция

- **Now Playing:** `MPNowPlayingInfoCenter` — трек в Control Center и Touch Bar
- **Media Keys:** `MPRemoteCommandCenter` — play, pause, next, previous, seek
- **Обложка:** `MPMediaItemArtwork` из загруженного изображения

## Обработка ошибок

- **API:** Retry с экспоненциальным backoff (3 попытки). 401 → перезагрузка client_id. 429 → ожидание.
- **Сеть:** NWPathMonitor для connectivity. Inline-баннер «Нет соединения» + retry.
- **Аудио:** Fallback HLS → progressive. При ошибке → skip + toast.
- **Auth:** Expired token → refresh. Если невозможно → login экран.

## Тестирование

- **Unit:** API layer (mock URLProtocol), AudioPlayer state machine, JSON decoding
- **UI:** XCUITest — поиск, воспроизведение, навигация
- **Previews:** SwiftUI Previews для всех компонентов с mock-данными
