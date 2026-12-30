<div align="center">
  <img src="assets/images/avatar.png" alt="Suitmedia Mobile Test Icon" width="76" height="76" />
  <h1>SuitSchool 2026 — Mobile Developer Test</h1>
  <p><strong>3-Screen Flutter App · Palindrome Checker · Provider State Management · ReqRes Pagination</strong><br />
  Maxwell Rumahorbo · Flutter <code>3.32+</code> (verified on <code>3.47.6</code>) · Target Android</p>
  <p>
    <a href="#app-preview">App Preview</a> ·
    <a href="#architecture--flow">Architecture</a> ·
    <a href="#verification--quality">Verification</a> ·
    <a href="#project-structure">Structure</a> ·
    <a href="#quick-start">Quick Start</a>
  </p>
</div>

---

<table>
  <tr>
    <td align="center" width="25%"><strong>17 / 17</strong><br /><sub>Unit &amp; Widget Tests Passing</sub></td>
    <td align="center" width="25%"><strong>0 Issues</strong><br /><sub><code>flutter analyze</code> Clean</sub></td>
    <td align="center" width="25%"><strong>3 Screens</strong><br /><sub>Figma-Faithful Flutter UI</sub></td>
    <td align="center" width="25%"><strong>0 Secrets</strong><br /><sub><code>x-api-key</code> via <code>--dart-define</code></sub></td>
  </tr>
</table>

A lightweight, clean-architecture Flutter application built for **Question 1/7 — SuitSchool 2026: Mobile Developer Intern Test**. Designed directly from the official Figma tokens (`Poppins`, exact spacing &amp; palette), powered by **`Provider`**, and connected to **`https://reqres.in/api/users`** with `x-api-key` authentication, pull-to-refresh, and infinite scroll pagination.

---

## App Preview

<table>
  <tr>
    <td align="center" width="33%">
      <img src="docs/screenshots/first_screen.png" alt="First Screen" /><br />
      <sub><strong>First Screen</strong> — Name &amp; Palindrome inputs with <code>CHECK</code> / <code>NEXT</code></sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/second_screen.png" alt="Second Screen" /><br />
      <sub><strong>Second Screen</strong> — Reactive <code>Welcome</code>, user name &amp; selected user</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/third_screen.png" alt="Third Screen" /><br />
      <sub><strong>Third Screen</strong> — Paginated ReqRes users (<code>per_page=10</code>)</sub>
    </td>
  </tr>
</table>

<details>
  <summary><strong>View interactive states (Palindrome dialog &amp; minimalist SnackBar validation)</strong></summary>
  <br />
  <table>
    <tr>
      <td align="center" width="50%">
        <img src="docs/screenshots/palindrome_dialog.png" alt="Palindrome Check Dialog" width="72%" /><br />
        <sub><strong>Palindrome Dialog</strong> — exact <code>isPalindrome</code> / <code>not palindrome</code> result</sub>
      </td>
      <td align="center" width="50%">
        <img src="docs/screenshots/validation_snackbar.png" alt="Minimalist Validation SnackBar" width="72%" /><br />
        <sub><strong>Validation SnackBar</strong> — solid floating notice with borderless close action</sub>
      </td>
    </tr>
  </table>
</details>

---

## Architecture &amp; Flow

```mermaid
flowchart LR
    S1["First Screen<br/>(Name &amp; Palindrome)"] -->|"setUserName() + push"| S2["Second Screen<br/>(Welcome &amp; Selected User)"]
    S2 -->|"push"| S3["Third Screen<br/>(Refresh &amp; Infinite Scroll)"]
    S3 -->|"selectUser() + pop"| S2
    S1 -.-> P["UserProvider<br/>(ChangeNotifier)"]
    S2 <--> P
    S3 <--> P
    P --> API["UserApiService<br/>(http + x-api-key)"]
    API <--> REQ[("ReqRes API<br/>/api/users?page=&amp;per_page=10")]
```

| Layer | Responsibility | Key Files &amp; Packages |
| :--- | :--- | :--- |
| **Core** | API config (`--dart-define`), Figma color tokens, Material 3 `Poppins` theme, palindrome checker | `api_config.dart`, `app_colors.dart`, `app_theme.dart`, `palindrome.dart` (`google_fonts`) |
| **Data** | `UserModel` / `UsersResponse` JSON parsing, `reqres.in` HTTP client with `x-api-key` &amp; typed HTTP errors | `user_model.dart`, `users_response.dart`, `user_api_service.dart` (`http`) |
| **State** | Shared `userName` &amp; `selectedUserName` (auto-resets only if `Name` changes), race-safe pagination &amp; refresh | `user_provider.dart` (`provider`) |
| **UI** | 3 Figma-aligned screens + reusable header, primary button, and minimalist floating SnackBar | `first_screen.dart`, `second_screen.dart`, `third_screen.dart`, `app_header.dart`, `app_snackbar.dart`, `primary_button.dart` |

---

## Verification &amp; Quality

| Check | Result | Coverage &amp; Highlights |
| :--- | :--- | :--- |
| **Unit Tests** (`test/unit/`) | **13 / 13 passed** | `palindrome_test` (3) · `user_model_test` (2) · `user_api_service_test` (4) · `user_provider_test` (4) |
| **Widget Tests** (`test/widget/`) | **4 / 4 passed** | `app_flow_test` (4): empty SnackBar + close, exact palindrome dialog, full 3-screen flow without duplicating Second Screen, empty state |
| **Static Analysis** | **0 issues** | `flutter analyze` clean under `flutter_lints` |
| **Android Build** | **APK built &amp; verified** | Tested end-to-end on Android Emulator (`emulator-5554`) with live `reqres.in` API &amp; offline error states |

<details>
  <summary><strong>Edge cases &amp; UX details handled</strong></summary>
  <ul>
    <li><strong>Palindrome normalization:</strong> Case-insensitive and strips whitespace &amp; punctuation (<code>kasur rusak</code>, <code>step on no pets</code>, <code>put it up</code> &rarr; <code>isPalindrome</code>; <code>suitmedia</code> &rarr; <code>not palindrome</code>).</li>
    <li><strong>Session state hygiene:</strong> Returning to First Screen preserves <code>Selected User Name</code> when <code>Name</code> is unchanged and resets it when <code>Name</code> changes.</li>
    <li><strong>Non-duplicating navigation:</strong> Selecting a user updates <code>UserProvider</code> and calls <code>Navigator.pop()</code> back to the active Second Screen instance.</li>
    <li><strong>Resilient list states:</strong> Pull-to-refresh preserves existing items + shows SnackBar on transient failure; full-screen retry on initial failure; dedicated empty state; infinite scroll plus a <code>Load more</code> fallback for tall screens.</li>
  </ul>
</details>

---

## Project Structure

<details>
  <summary><strong>Expand repository tree</strong></summary>

```text
lib/
├── main.dart
├── core/
│   ├── constants/
│   │   ├── api_config.dart         # ReqRes URL, per_page=10, REQRES_API_KEY via fromEnvironment
│   │   └── app_colors.dart         # Color palette tokens from Figma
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
    │   ├── app_header.dart         # Consistent AppBar with back action and hairline divider
    │   ├── app_snackbar.dart       # Minimalist solid SnackBar with borderless close icon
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
docs/
└── screenshots/                    # App screenshots for README preview
```

</details>

---

## Quick Start

**Prerequisites:** [Flutter SDK `3.32+`](https://docs.flutter.dev/get-started/install), Android SDK / Emulator, and a free personal **API Key** (`x-api-key`) generated from the [reqres.in](https://reqres.in) dashboard.

```bash
# 1. Clone the repository and install dependencies
git clone https://github.com/maxrumbo/SuitSchool2026_Maxwell-Rumahorbo.git
cd SuitSchool2026_Maxwell-Rumahorbo
flutter pub get

# 2. Run on Android with your personal ReqRes x-api-key
flutter run --dart-define=REQRES_API_KEY=YOUR_API_KEY

# 3. Build an Android APK (replace --debug with --release if needed)
flutter build apk --debug --dart-define=REQRES_API_KEY=YOUR_API_KEY

# 4. Run static analysis and all 17 unit + widget tests
flutter analyze
flutter test
```

> **Security note:** `REQRES_API_KEY` is injected at run/build time via `--dart-define` (`String.fromEnvironment`) so personal credentials are never hardcoded or committed to this public repository.
