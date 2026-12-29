# StoryStream Flutter

A responsive StoryStream client for **web, iOS, and Android**. It includes discovery/search, mixed-format story cards, a customizable reader, local likes/ratings/comments, optional Python TTS narration, a creator studio, a reader profile, and settings.

## Run

Install Flutter 3.50 or newer with the web, Android, or iOS toolchains you plan to use.

```sh
flutter pub get
flutter run -d chrome
flutter run -d android
flutter run -d ios
```

Only the web, iOS, and Android platform folders are generated. iOS builds require macOS and Xcode.

## Backend status and configuration

Story catalogs, account access, purchases, story publishing, and social data still use **clearly labeled local preview data**. Likes, ratings, comments, and onboarding consent are persisted only in device preferences. The separate Python voice service does document a TTS endpoint, which the app can call when configured.

An optional base URL can be supplied for future integration:

```sh
flutter run -d chrome --dart-define=API_BASE_URL=https://your-api.example
```

The existing `API_BASE_URL` setting remains informational for future story API integration; it does not call undocumented routes. Configure the Python voice API independently:

```sh
flutter run -d chrome \
  --dart-define=VOICE_API_BASE_URL=http://localhost:8000
```

The client uses the documented `POST /api/v1/voice/text-to-speech` contract and requires the Python service to be running with its server-side `OPENAI_API_KEY`. It requests MP3 audio, validates the response, and plays only audio actually returned by the service. Missing configuration, network errors, HTTP errors, invalid audio, or text longer than the service's 4096-character limit are shown explicitly. For web, configure the Python service's CORS allowlist for the app origin. Do not put an OpenAI key in Flutter or pass it as a `dart-define`.

The `StoryRepository` interface and `DemoStoryRepository` keep UI data access replaceable. When endpoint documentation becomes available, add a typed network implementation and tests against that contract rather than guessing routes.

## Preview features

- First launch has three steps: a product introduction, a scrollable privacy policy that must be accepted, and a mock sign-up/log-in page. The full policy remains available from Settings.
- Onboarding completion and the accepted policy version are saved locally so the welcome flow does not repeat on every launch.
- Discover/search by genre, featured and recommended stories, reading progress previews. Liked genres are ranked first with a simple, explainable local preference rule; this is not trained ML.
- Reader with adjustable type size, line spacing, night/paper/sepia palettes, and a per-story HTTPS background image with contrast overlay and reset. The image URL is stored locally; failed image loads fall back to the reader palette.
- Like stories, leave a 1–5 personal rating, and add, edit, or delete local comments capped at 300 whitespace-separated words per comment.
- Generate and play real narration via the Python TTS API when configured and reachable. Story-attached audio URLs and mock attachments remain metadata only; they are not uploaded or played.
- Create stories with a selectable title style, synopsis, category, text/audio/hybrid format, story content, and mock or HTTPS media references. Drafts and published-preview stories restore from local device preferences; cover image URLs and title styles are shown on cards and reader surfaces. These stories and image URLs remain local preview data and are not uploaded or public to other users.
- Story cards and interaction panels use restrained `flutter_animate` transitions alongside Flutter's built-in focus, hover, and page animations.
- Profile/history/creator dashboard previews and settings for light/dark mode, narration, creator notifications, and offline preferences.
- Sign-up/log-in surfaces are mock-only and do not authenticate. Password input is obscured, cleared after submission, never sent, and never stored.

Theme and reader typography preferences are held in memory only. Saved stories, likes, ratings, comments, and reader background image URLs are kept in device preferences. Sample profile statistics and story progress are illustrative, not account data. Local interactions are not synced with other users or devices.

## Security boundaries

Passkeys authenticate a user; they do **not** prevent SQL injection. SQL injection prevention is a server-side responsibility: use parameterized queries or safe ORM bindings and enforce authorization on every protected operation. The client does not collect passwords or passkeys, and it must never ship database/service-role secrets.

The Python TTS service requires `OPENAI_API_KEY` on its server. No Supabase key is needed for these local/demo features. If a future client-side Supabase integration is added, only the public anon/publishable key may be supplied using compile-time values such as `--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`, with strict Row Level Security policies. Never put a Supabase service-role key in the app; privileged database access belongs on a trusted server.

Account creation, passkey enrollment, purchases/payments, server-side story publishing, cross-device social data, and offline sync are not connected.

## Checks

```sh
dart format lib test
flutter analyze
flutter test
flutter build web
```
