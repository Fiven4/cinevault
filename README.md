# 🎬 CineVault - Personal Movie Tracker

![Flutter Version](https://img.shields.io/badge/Flutter-3.19+-02569B?logo=flutter)
![Dart Version](https://img.shields.io/badge/Dart-3.3+-0175C2?logo=dart)
![Architecture](https://img.shields.io/badge/Architecture-MVVM-success)
![State Management](https://img.shields.io/badge/State_Management-Provider-blueviolet)
![Storage](https://img.shields.io/badge/Storage-Hive-orange)

**CineVault** — это современное, высокопроизводительное Flutter-приложение для ведения личного каталога фильмов. Создано с упором на чистую архитектуру, плавный UI (60 FPS) и мгновенный доступ к данным благодаря NoSQL базе данных.

## ✨ Ключевые особенности

*   **⚡️ Мгновенное сохранение (Hive):** Использование легковесной NoSQL базы данных для zero-latency операций CRUD.
*   **🎨 Адаптивный UI/UX (Material 3):** Полная поддержка светлой и темной тем с кастомными цветовыми палитрами.
*   **📱 State Management:** Реактивное обновление UI с использованием паттерна `Provider`, исключающее лишние ребилды виджетов.
*   **🖼️ Умный кэш изображений:** Поддержка сетевых, локальных и SVG изображений с плавными fallback-анимациями.
*   **🔒 Устойчивость к ошибкам (Fail-safe):** Валидация форм, защита от сломанных ссылок на изображения и обработка пустых состояний.

---


## 🛠 Технический стек и Архитектура

Приложение построено с соблюдением принципов разделения ответственности (Separation of Concerns).

*   **UI Framework:** [Flutter](https://flutter.dev/) (Material 3 Design).
*   **State Management:** [Provider](https://pub.dev/packages/provider) (Оптимизированный DI и реактивность).
*   **Local Storage:** [Hive](https://pub.dev/packages/hive_flutter) (Синхронное чтение, бинарное хранение) + `SharedPreferences` (хранение настроек темы).
*   **Assets:** [flutter_svg](https://pub.dev/packages/flutter_svg) для векторной графики.

### Почему Hive, а не SQLite?
Для структуры данных вроде "Каталог фильмов" не требуются сложные реляционные связи (JOIN-ы). Hive обеспечивает чтение/запись со скоростью `O(1)`, что делает рендеринг списка на UI моментальным даже при наличии тысяч записей.

---

## 📂 Структура проекта

Для масштабируемости проект логически разделен на следующие слои:

~~~text
lib/
├── main.dart                  # Точка входа, DI setup
├── core/
│   ├── theme.dart             # Настройки Material 3 Theme
│   └── constants.dart         # Цвета, дефолтные пути, константы
├── models/
│   └── movie.dart             # Data-модель фильма
├── providers/
│   ├── movies_provider.dart   # Бизнес-логика (CRUD CRUD + Cache)
│   └── theme_provider.dart    # Логика переключения тем
└── screens/
    ├── home_screen.dart       # Главный список
    ├── add_edit_screen.dart   # Форма создания/редактирования
    └── settings_screen.dart   # Настройки
~~~

---

## 🚀 Быстрый старт

### Требования
* Flutter SDK: `>=3.19.0`
* Dart SDK: `>=3.3.0`

### Установка

1. Клонируйте репозиторий:
~~~bash
git clone https://github.com/yourusername/cinevault.git
~~~
2. Перейдите в папку проекта:
~~~bash
cd cinevault
~~~
3. Установите зависимости:
~~~bash
flutter pub get
~~~
4. Запустите проект:
~~~bash
flutter run
~~~
5. Сборка APK файла (Release):
~~~bash
flutter build apk --release
~~~

---

## 🤝 Вклад в проект (Contributing)
Pull requests приветствуются! Для значительных изменений, пожалуйста, сначала откройте Issue для обсуждения.

## 📄 Лицензия
Этот проект распространяется под лицензией MIT.