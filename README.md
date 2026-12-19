# Погодний застосунок

Навчальний Flutter-застосунок з прогнозом погоди на тиждень. Варіант 6, дисципліна «Сучасні технології проєктування». Застосунок зроблено в лабораторній роботі №5, а в роботі №12 стан переведено на Cubit і додано автотести.

Що вміє застосунок:

- показує погоду на вибраний день і прогноз по годинах;
- перемикає температуру між °C і °F;
- змінює місто через поле пошуку;
- бере прогноз із JSON-файлу або зі сховища в пам'яті, залежно від налаштувань.

## Архітектура

Код поділено на чотири шари за Clean Architecture. Стрілка означає «залежить від»: зовнішні шари знають про внутрішні, а навпаки ні.

```mermaid
flowchart TD
    P["Presentation<br/>main.dart, віджети, Cubit"]
    A["Application<br/>use cases"]
    I["Infrastructure<br/>JSON, пам'ять, налаштування"]
    D["Domain<br/>сутності, інтерфейси репозиторіїв"]

    P --> A
    P --> D
    A --> D
    I -.->|"реалізує інтерфейси"| D
    P -.->|"main.dart збирає шари через DI"| I
```

| Шар | Папка | Що містить |
|---|---|---|
| Domain | `lib/domain` | сутності, правила перерахунку температури й назви міста, інтерфейси `WeatherRepository` і `CityRepository` |
| Application | `lib/application` | use cases, які працюють лише через інтерфейси домену |
| Infrastructure | `lib/infrastructure` | `JsonWeatherRepository`, сховища в пам'яті, читання налаштувань |
| Presentation | `lib/presentation`, `lib/main.dart` | екран, віджети, стан на Cubit (flutter_bloc), збирання залежностей |

Domain не імпортує Flutter. Тому стан погоди там описаний переліком `WeatherCondition`, а значки підбирає Presentation. Напрямок залежностей перевіряє тест `test/architecture_test.dart`.

## Структура проєкту

```text
lib/
  main.dart                  точка входу, збирання шарів
  domain/
    entities/                сутності й одиниці температури
    repositories/            інтерфейси сховищ
  application/
    use_cases/               сценарії застосунку
  infrastructure/
    config/                  читання app_settings.json
    repositories/            реалізації сховищ
  presentation/
    mappers/                 значки для станів погоди
    screens/                 головний екран
    cubit/                   CityCubit і WeatherCubit
    widgets/                 віджети екрана
assets/
  config/app_settings.json   налаштування
  data/forecast.json         дані прогнозу
```

## Збірка і запуск

Потрібен Flutter 3.50 або новіший. Для вебверсії потрібен Chrome, для Android — емулятор або телефон.

```bash
flutter pub get
flutter run -d chrome
```


Вебзбірка з'явиться в `build/web`:

```bash
flutter build web
```

## Тестування

| Що | Де | Запуск |
|---|---|---|
| Тест-кейси Gherkin (згенеровані ШІ, переглянуті вручну) | `test_cases/*.feature` | — |
| Unit-тести кубітів (`bloc_test`, `mocktail`) і правил домену | `test/` | `flutter test` |
| E2E-флоу Maestro | `.maestro/*.yaml` | `maestro test .maestro/` |

Теги в `.feature`: `@positive`, `@negative`, `@boundary`. Позначка `@edited` — сценарій змінено людиною, `@added` — дописано людиною.

Для e2e потрібні [Maestro](https://maestro.mobile.dev) і запущений емулятор Android:

```bash
flutter build apk --debug
adb install -r build/app/outputs/flutter-apk/app-debug.apk
maestro test .maestro/
```

CI (`.github/workflows/ci.yml`): на кожен push запускаються `dart analyze` і `flutter test`, на кожен pull request — e2e-флоу Maestro на емуляторі Android.

## Налаштування

Файл `assets/config/app_settings.json`:

| Поле | Значення |
|---|---|
| `dataSource` | `json` читає прогноз із файлу, `memory` бере його зі сховища в пам'яті |
| `forecastAsset` | шлях до JSON-файлу прогнозу |
| `defaultUnit` | `celsius` або `fahrenheit` |
| `defaultCity` | місто під час запуску |

Щоб змінити спосіб зберігання, достатньо поміняти `dataSource`. Use cases і екран при цьому не змінюються.

## Гілки

- `main` — стабільний код.
- `develop` — інтеграційна гілка.
- `feature/*` — окрема гілка під кожну задачу.

Назви комітів оформлені за Conventional Commits: `feat`, `fix`, `test`, `docs`, `chore`.
