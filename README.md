# StoryStream Flutter

A responsive StoryStream client starter for **web, iOS, and Android**. The UI is inspired by the supplied midnight-blue and teal references and includes discovery/search, mixed-format story cards, a customizable reader, audio-player preview controls, a creator studio, a reader profile, and settings.

## Run

Install Flutter 3.13 or newer with the web, Android, or iOS toolchains you plan to use.

```sh
flutter pub get
flutter run -d chrome
flutter run -d android
flutter run -d ios
```

Only the web, iOS, and Android platform folders are generated. iOS builds require macOS and Xcode.

## Backend status and configuration

The selected backend source repository currently contains no API implementation or documented routes. The Flutter app therefore runs with **clearly labeled local preview stories**. It does not claim a live connection, call undocumented paths, or fake sign-in, purchases, playback, uploads, sync, or profile persistence.

An optional base URL can be supplied for future integration:

```sh
flutter run -d chrome --dart-define=API_BASE_URL=https://your-api.example
```

Do not use a production URL until the backend owner publishes its contract, deployment address, and authentication/security requirements. A configured URL only appears in Settings; no request is sent until the documented API client is implemented. Keep credentials and privileged keys out of the Flutter app.

The `StoryRepository` interface and `DemoStoryRepository` keep UI data access replaceable. When endpoint documentation becomes available, add a typed network implementation and tests against that contract rather than guessing routes.

## Preview features

- Discover/search by genre, featured and recommended stories, reading progress previews.
- Reader with adjustable type size, line spacing, and night/paper/sepia palettes.
- Audio controls and creator tools as UI previews; they do not play, upload, publish, or persist data.
- Profile/history/creator dashboard previews and settings for light/dark mode, narration, creator notifications, and offline preferences.
- Account access screen that does not request or store credentials.

Settings and preferences are held in memory only. Sample profile statistics and story progress are illustrative, not account data.

## Security boundaries

Passkeys authenticate a user; they do **not** prevent SQL injection. SQL injection prevention is a server-side responsibility: use parameterized queries or safe ORM bindings and enforce authorization on every protected operation. The client does not collect passwords or passkeys, and it must never ship database/service-role secrets.

The backend repository currently has no API contract, so account creation, passkey enrollment, purchases/payments, creator publishing, voice services, and offline sync are intentionally not represented as working integrations.

## Checks

```sh
dart format lib test
flutter analyze
flutter test
flutter build web
```
