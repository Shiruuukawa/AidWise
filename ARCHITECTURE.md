# Architecture

AidWise is a Flutter Android application with an offline-first, rule-based conversational assistant. This document describes the inspected v1.1.5 BuildFix source.

## Project structure

The Flutter project lives inside `aidwise/` in the GitHub repository.

```text
aidwise/
├── android/          Android configuration and resources
├── assets/
│   ├── data/         First-aid guides, translations and NLP data
│   ├── icons/        Interface icons
│   ├── images/       Application images and campus map
│   └── sounds/       Application audio
├── lib/
│   ├── core/         Shared theme, widgets and interface utilities
│   ├── data/         Models, repositories, state and services
│   ├── screens/      Application screens and navigation
│   ├── widgets/      Additional reusable widgets
│   └── main.dart     Application entry point
├── test/             Automated tests
├── pubspec.yaml      Dependencies, version and asset configuration
└── pubspec.lock      Resolved dependencies
```

## Main components

| Component | Responsibility |
| --- | --- |
| `GuideRepository` | Loads bundled guides and translations, searches injury data and resolves guide IDs. |
| `LocalAssistant` | Interprets messages, handles context and safety rules, and returns guide-based or template responses. |
| `AssistantLanguage` | Loads language rules, normalizes input, recognizes intents and selects response variants. |
| `ChatStore` | Stores conversation threads, messages, timestamps and reply context locally. |
| `AppState` | Maintains language, theme, onboarding, saved guides and kit selections. |
| `UpdateService` | Fetches the latest stable GitHub release and compares numeric version components. |

## NLP algorithm

Mr. P. Wise uses custom rule-based intent recognition and pattern matching, not a trained large language model.

```text
User message + conversation context
               |
         Text normalization
               |
       Safety and intent rules
               |
   Injury / body-part identification
               |
    Local guide lookup or template
               |
      Response + optional guide link
```

The intent matcher uses weighted phrase matches. Exact matches score `1000 + phrase length`, cleaned exact matches `900 + length`, selected boundary matches `500 + length`, and selected contained phrases `300 + length`. The highest eligible score wins.

For certain short conversational inputs, a limited fuzzy fallback accepts a unique matching intent when one sufficiently long word differs by one insertion, deletion, substitution or adjacent transposition. This is a custom one-edit heuristic, not a full Levenshtein or Damerau-Levenshtein distance implementation.

Medical handling also uses explicit rules, aliases, body-part and injury matching, previous messages and quoted replies. Emergency rules and clarification paths reduce unsafe substitutions. These mechanisms do not guarantee accurate interpretation.

The diagram is a simplified view; the actual implementation includes multiple rule branches and fallbacks.

## Data

- `assets/data/guides.json`: 84 English guide entries, with descriptions, steps, warning signs and sources.
- `guides_fil.json` and `guide_titles_fil.json`: Filipino content and titles; untranslated entries fall back to English.
- `assets/data/nlp/english/` and `filipino/`: conversational intents and response templates.
- `assets/data/nlp/shared/`: common aliases, vocabulary, medical terms, emergency patterns, context rules and guide index.

The core application reads bundled JSON and uses SharedPreferences for local user data. No cloud database or external AI inference service is required for typed chat.

## Network boundary

The update checker makes a request to the GitHub Releases API. External links and optional device speech recognition operate outside the core offline NLP pipeline. See [PRIVACY.md](PRIVACY.md) for the data handling policy.
