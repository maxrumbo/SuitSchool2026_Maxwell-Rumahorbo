# SuitSchool 2026 — Mobile Developer Intern Test (Flutter)

A 3-screen Flutter mobile application built with **Provider** state management and integrated with the **ReqRes** (`https://reqres.in/api/users`) REST API for the **Suitmedia Mobile Developer Intern Test (SuitSchool 2026)**.

## Screenshots

| First Screen | Second Screen | Third Screen |
| :---: | :---: | :---: |
| ![First Screen](docs/screenshots/first_screen.png) | ![Second Screen](docs/screenshots/second_screen.png) | ![Third Screen](docs/screenshots/third_screen.png) |

## Features

1. **First Screen**
   - Input fields for **Name** and **Palindrome** with empty-input validation.
   - **CHECK** button: checks whether the entered sentence is a palindrome (ignoring letter case, whitespace, and punctuation) and shows a dialog with the exact message `"isPalindrome"` or `"not palindrome"`.
   - **NEXT** button: stores the entered name in `UserProvider` and navigates to the Second Screen. Returning to the First Screen keeps the previously selected user if the name is unchanged, and resets it if the name changes.

2. **Second Screen**
   - Static `"Welcome"` label and dynamic name passed from the First Screen.
   - Dynamic **Selected User Name** label centered on screen (defaults to `"Selected User Name"`).
   - **Choose a User** button that navigates to the Third Screen.

3. **Third Screen**
   - Fetches paginated users (`email`, `first_name`, `last_name`, `avatar`) from `https://reqres.in/api/users?page=<page>&per_page=10` using the `x-api-key` request header.
   - **Pull-to-refresh** to reload from page 1 without clearing the selected user on the Second Screen.
   - **Infinite scroll** (plus a fallback `"Load more"` button on tall screens) to load subsequent pages.
   - Dedicated **empty state** and **error state** with retry support.
   - Tapping a user updates **Selected User Name** on the existing Second Screen via `Provider` and pops back (`Navigator.pop`) without creating a new Second Screen route.

## Tech Stack

- **Flutter** `3.32+` (developed & verified on Flutter `3.47.6`, Dart `3.13.5`)
- **State Management:** [`provider`](https://pub.dev/packages/provider)
- **Networking:** [`http`](https://pub.dev/packages/http)
- **Typography:** [`google_fonts`](https://pub.dev/packages/google_fonts) (`Poppins`)

## Prerequisites

1. Install [Flutter SDK](https://docs.flutter.dev/get-started/install) (`3.32` or newer) and Android Studio / Android SDK.
2. Register a free account at [reqres.in](https://reqres.in) and generate your personal **API Key** (`x-api-key`) from the dashboard.

## Getting Started

1. **Clone the repository and install dependencies:**
   ```bash
   git clone https://github.com/maxrumbo/SuitSchool2026_Maxwell-Rumahorbo.git
   cd SuitSchool2026_Maxwell-Rumahorbo
   flutter pub get
   ```

2. **Run on an Android emulator or connected device with your `x-api-key`:**
   ```bash
   flutter run --dart-define=REQRES_API_KEY=YOUR_API_KEY
   ```

3. **Build an Android APK:**
   ```bash
   flutter build apk --debug --dart-define=REQRES_API_KEY=YOUR_API_KEY
   ```
   *(Replace `--debug` with `--release` for a release build.)*

4. **Run static analysis, unit tests, and widget tests:**
   ```bash
   flutter analyze
   flutter test
   ```

> **Security note:** The `REQRES_API_KEY` is injected via `--dart-define` at run/build time so no personal API keys are ever hardcoded or committed to this public repository.

## Project Structure

```text
lib/
├── main.dart
├── core/
│   ├── constants/
│   │   ├── api_config.dart         # ReqRes URL, per_page=10, REQRES_API_KEY via fromEnvironment
│   │   └── app_colors.dart         # Color palette tokens
│   ├── theme/
│   │   └── app_theme.dart          # Material 3 light theme with Poppins
│   └── utils/
│       └── palindrome.dart         # Case/space/punctuation-insensitive palindrome checker
├── data/
│   ├── models/
│   │   ├── user_model.dart         # User entity
│   │   └── users_response.dart     # Paginated API response model
│   └── services/
│       └── user_api_service.dart   # HTTP client for reqres.in with x-api-key header
├── providers/
│   └── user_provider.dart          # Shared app state (name, selected user, pagination)
└── ui/
    ├── widgets/
    │   ├── app_header.dart         # Consistent AppBar with back action and divider
    │   ├── app_snackbar.dart       # Minimalist solid SnackBar with close button
    │   └── primary_button.dart     # Reusable primary action button
    └── screens/
        ├── first_screen.dart
        ├── second_screen.dart
        └── third_screen.dart
test/
├── unit/
│   ├── palindrome_test.dart
│   ├── user_api_service_test.dart
│   ├── user_model_test.dart
│   └── user_provider_test.dart
└── widget/
    └── app_flow_test.dart          # End-to-end 3-screen widget tests
```
