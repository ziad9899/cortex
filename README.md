# ذهن · Cortex

A calm second-brain. Local-first. No login. Yours alone.

## Idea

Anything you write or say, the app understands, classifies, and connects to
other thoughts — without ever leaving the device. There is no chat UI, no API
call, no model in the cloud. The "AI feeling" comes from quiet local
heuristics: token-based classification, TF-IDF cosine similarity for linking,
and frequency-based keyword extraction.

## Stack

- **Flutter 3.32** · stable channel, Material 3 dark theme
- **Hive** (`hive`, `hive_flutter`) — notes box, manual `TypeAdapter`
- **SharedPreferences** — language, font, name, onboarding flag
- **Provider** — `NotesProvider`, `SettingsProvider`
- **speech_to_text** — Arabic + English locale resolution, mock fallback
- **google_fonts** — IBM Plex Sans Arabic / IBM Plex Sans / IBM Plex Mono
- **intl** — RTL date / time formatting

## Architecture

```
lib/
├── main.dart                # entry: init Hive, intl, providers, runApp
├── app.dart                 # MaterialApp + onboarding gate
├── core/
│   ├── theme.dart           # AppColors, AppFonts, ThemeData
│   ├── date_format.dart     # AR/EN time + day-bucket helpers
│   ├── nlp/
│   │   ├── tokenizer.dart   # arabic-normalised tokens, stopword filtered
│   │   ├── stopwords.dart   # AR + EN
│   │   ├── classifier.dart  # rule-based note kind
│   │   ├── similarity.dart  # TF-IDF cosine, top-N related
│   │   └── keywords.dart    # frequency-based, recurring tokens
│   └── speech/
│       └── speech_service.dart  # speech_to_text wrapper, locale picker
├── data/
│   ├── models/note.dart     # Note + NoteAdapter (typeId: 1)
│   ├── notes_repository.dart    # CRUD + auto-link on insert + scrub on delete
│   ├── settings_repository.dart # prefs adapter
│   └── seed.dart            # first-run demo notes
├── providers/
│   ├── notes_provider.dart
│   └── settings_provider.dart
└── ui/
    ├── tags.dart            # NoteKind → metadata (glyph + label)
    ├── widgets/             # IdeaCard, TagPill, TagGlyph, TabBar, TopBar,
    │                        # Constellation, BreathingDot, RippleField,
    │                        # SectionHeader, SuggestionRow, Hair
    └── screens/
        ├── shell.dart       # bottom-tab shell + overlay manager
        ├── onboarding_screen.dart
        ├── home_screen.dart
        ├── input_screen.dart
        ├── voice_screen.dart
        ├── detail_screen.dart
        ├── summary_screen.dart
        ├── search_screen.dart
        └── profile_screen.dart
```

## The "AI" (no AI)

| Behaviour | How it works |
| --- | --- |
| Classify new note as work / idea / goal / reflect / task | Multilingual cue-word match in `classifier.dart` |
| Show 2 related notes as you type | TF-IDF cosine over normalised AR + EN tokens |
| Auto-link a new note bidirectionally | Same similarity, threshold 0.18, cap 3 |
| Top recurring words in Summary | Frequency over tokenised pool (min count 2, min length 4) |
| Voice → text | Platform STT (`speech_to_text`), locale resolved to ar-\* or en-\* |
| Mock transcript when STT unavailable | Typing-style animation falls back so the screen still works |

Everything runs on a single isolate. The Arabic normaliser collapses
alif/hamza variants, tatweel, ta-marbuta, and yaa-alif-maqsura so common
forms match the same token.

## Privacy

- Notes live in a local Hive box at the OS-allocated app-documents path.
- Settings live in SharedPreferences.
- The mic permission is requested only when the Voice screen opens.
- There is no network call, no analytics, no account.

## Running

```sh
flutter pub get
flutter run                  # any connected device or emulator
flutter test                 # NLP unit tests
flutter analyze              # zero issues
```

Tested platforms: Android (debug + release), iOS (after `pod install`).

## Tests

`test/widget_test.dart` covers the heuristics:

- classifier task / work / idea pathways
- similarity ranking
- recurring-keyword extraction

## Design source

Original prototype designed in HTML/CSS/JS at `claude.ai/design` — the
chat-driven mockup is preserved at `../design-extract/` for reference.
This Flutter implementation mirrors those screens 1:1 in native widgets.
