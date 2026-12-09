# AidWise

**Know what to do. Be ready to help.**

AidWise is a campus-focused first-aid mobile application developed for students of the City College of Tagaytay (CCT). It provides accessible first-aid learning materials, practical guidance for common injuries, and quick access to campus medical assistance.

The application brings together an organized first-aid reference library and Mr. P. Wise, an offline, NLP-based conversational assistant. Its goal is to help students find relevant information, understand basic first-aid procedures, and recognize when professional medical assistance is necessary.

**Version:** 1.1.5 · **Platform:** Android · **Framework:** Flutter

[Download APK / Releases](https://github.com/Shiruuukawa/AidWise-First-Aid-Guide-Mobile-Application-/releases) · [Project Website](https://shiruuukawa.github.io/AidWise-WEB-/)

## Features

- **First-aid guides:** Browse common injuries by body part, review symptoms, follow step-by-step instructions, and identify warning signs.
- **Mr. P. Wise:** Ask first-aid questions in English, Filipino, or Taglish and receive responses based on the local AidWise knowledge base.
- **Campus medical assistance:** Access school clinic details, emergency contacts, nearby medical facilities, and an interactive CCT campus map.
- **Search and common injuries:** Find relevant guides using injury names or symptoms.
- **Saved guides and first-aid kit:** Save useful guides and manage a personal first-aid kit checklist.
- **Personalization:** Choose language and appearance preferences, manage chat history, and check for new releases.

## Mr. P. Wise

Mr. P. Wise is an offline conversational assistant built using rule-based natural language processing (NLP). Unlike a general-purpose generative AI chatbot, it is designed to operate within the scope of AidWise's curated first-aid information and application-related knowledge.

The assistant uses text normalization, intent recognition, keyword and entity matching, conversation context, and template-based responses to interpret questions. It retrieves relevant instructions from local JSON data and supports common spelling variations, informal expressions, and follow-up questions within the active conversation.

Its medical responses are restricted by design to the available AidWise knowledge base. Unrecognized or unrelated questions receive a clarification or a limited-scope response rather than an invented medical answer. The assistant does not diagnose conditions, prescribe medication, or replace a healthcare professional. Its understanding is limited by its recognition rules and stored information.

Typed conversations and bundled first-aid guides work offline without a cloud AI service or API key. Voice input depends on the device's speech recognition support. External links and update checks require internet access.

## Application screenshots

| Home | Mr. P. Wise | Body parts | Injury selection |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/home.jpg" width="180" alt="AidWise home screen"> | <img src="docs/screenshots/chatbot.jpg" width="180" alt="Mr. P. Wise chatbot"> | <img src="docs/screenshots/body-parts.jpg" width="180" alt="Body part selection"> | <img src="docs/screenshots/injury-selection.jpg" width="180" alt="Injury selection"> |

| First-aid steps | Emergency | Campus map | Settings |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/first-aid-steps.jpg" width="180" alt="First-aid steps and warnings"> | <img src="docs/screenshots/emergency.jpg" width="180" alt="Campus medical assistance"> | <img src="docs/screenshots/campus-map.jpg" width="180" alt="CCT campus map"> | <img src="docs/screenshots/settings.jpg" width="180" alt="AidWise settings"> |

## Technology

| Technology | Purpose |
| --- | --- |
| Flutter | Mobile application development and interface |
| Dart | Application logic and NLP processing |
| JSON | Local first-aid information and conversational data |
| Local storage | Preferences, saved guides, and chat history |
| GitHub Releases | Application distribution and update checking |

## Installation

1. Visit the [GitHub Releases page](https://github.com/Shiruuukawa/AidWise-First-Aid-Guide-Mobile-Application-/releases).
2. Select an available release and download its Android APK.
3. Open the APK on your Android device and follow the installation prompts.

Only install APK files obtained from the official project repository. Review the release notes for changes and known limitations.

## Build from source

Requirements: Flutter SDK, Dart (included with Flutter), Android SDK, and Git. Use a Flutter version compatible with the project's `pubspec.yaml`.

```bash
git clone https://github.com/Shiruuukawa/AidWise-First-Aid-Guide-Mobile-Application-.git
cd AidWise-First-Aid-Guide-Mobile-Application-
flutter pub get
flutter analyze
flutter test
flutter run
```

To generate a release APK:

```bash
flutter build apk --release
```

APK output: `build/app/outputs/flutter-apk/app-release.apk`

## Scope and safety

AidWise is intended for first-aid education and basic campus injury guidance. It is not a medical diagnostic tool or a substitute for professional care. For serious injuries, worsening symptoms, or medical emergencies, seek immediate professional assistance.

The current release is focused on the City College of Tagaytay campus. Clinic details and local medical information should be confirmed with campus personnel. Filipino medical guide translations are still being completed, so some guide content remains in English.

## Acknowledgments

Developed as a student project for the City College of Tagaytay, School of Computer Studies.

First-aid information is drawn from the references documented in the application. Medical content and translations should be reviewed by qualified healthcare professionals before formal campus deployment.

---

AidWise · First aid for students.
