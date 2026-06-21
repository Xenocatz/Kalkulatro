# Repository Guidelines

## Project Structure & Module Organization

This repository is a Flutter app named `kalkulatro2`. Application startup lives in `lib/main.dart` and `lib/app.dart`. Core domain code is organized under `lib/core/`: `config/` for catalogs and game constants, `game/` for gameplay state and controller logic, `math/` for equation parsing and validation, and `save/` for persistence. UI screens are in `lib/screens/`, reusable widgets are in `lib/widgets/`, and compatibility/data models are in `lib/models/` and `lib/data/`. Tests live in `test/`. Declared image and SVG assets are under `assets/`, with paths registered in `pubspec.yaml`.

## Build, Test, and Development Commands

- `flutter pub get`: install dependencies from `pubspec.yaml`.
- `flutter run`: run the app on the selected device or emulator.
- `flutter test`: run all unit and widget tests in `test/`.
- `flutter analyze`: run the Dart analyzer with `flutter_lints`.
- `flutter build apk`: produce an Android release APK.
- `flutter build windows` or `flutter build linux`: build desktop targets when the host platform supports them.

## Coding Style & Naming Conventions

Use standard Dart formatting with two-space indentation; run `dart format lib test` before submitting substantial changes. Follow the lint set from `package:flutter_lints/flutter.yaml`. Use `UpperCamelCase` for classes, enums, and widgets, `lowerCamelCase` for methods and variables, and `snake_case.dart` for Dart file names. Keep game rules and calculations in `lib/core` instead of embedding them in widgets. Prefer small, focused widgets and pass data through constructors rather than using global mutable state.

## Testing Guidelines

The project uses `flutter_test`. Add or update tests when changing equation evaluation, validation, target generation, game state transitions, save data, or visible widget behavior. Test files should end in `_test.dart` and mirror the feature under test, such as `equation_validator_test.dart`. Run `flutter test` before opening a pull request; use targeted commands like `flutter test test/game_controller_test.dart` while iterating.

## Commit & Pull Request Guidelines

The current history uses Conventional Commit style, for example `feat: Add Windows support for kalkulatro2 application`. Prefer short imperative subjects with a type such as `feat:`, `fix:`, `test:`, `refactor:`, or `docs:`. Pull requests should describe the user-visible change, list tests run, link related issues when available, and include screenshots or screen recordings for UI changes.

## Security & Configuration Tips

Do not commit local build output, secrets, keystores, or machine-specific IDE files. Keep new assets referenced in `pubspec.yaml`, and avoid renaming asset files without updating all callers.
