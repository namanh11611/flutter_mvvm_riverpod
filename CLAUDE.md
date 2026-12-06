# CLAUDE.md

Flutter app (Flutter 3.50.1, Material 3) using MVVM with Riverpod.

## Stack

- State management & DI: Riverpod (`flutter_riverpod`, `riverpod_annotation` + `riverpod_generator`)
- Routing: GoRouter (`lib/routing/`)
- Models: `freezed`
- Localization: `easy_localization`, strings in `assets/translations/en.json` and `vi.json`, keys in `lib/generated/locale_keys.g.dart`

## Commands

```sh
dart run build_runner build --delete-conflicting-outputs   # after changing freezed/riverpod code
dart run easy_localization:generate -f keys -o locale_keys.g.dart --source-dir assets/translations   # after changing translations
flutter analyze
flutter test
```

## Project structure

```
lib/
  constants/
  environment/
  extensions/
  features/
    <feature_name>/
      model/
      repository/
      ui/
        state/
        view_model/
        widgets/
  generated/
  routing/
  theme/
  utils/
  main.dart
```

## Conventions

- Adapt to the existing architecture; follow the patterns of neighboring features.
- New user-facing strings go in both `en.json` and `vi.json`, referenced via `LocaleKeys`.
- Text styles come from `lib/theme/app_theme.dart`, e.g. `Text('Lorem Ipsum', style: AppTheme.title12)`.
- Background and text colors come from `lib/extensions/build_context_extension.dart`.
- Padding, margin and spacing between widgets are multiples of 8, e.g. `EdgeInsets.all(16)`, `SizedBox(height: 16)`.
- Keep widgets small; use `const` constructors where possible.
