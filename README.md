<h1 align="center">AidWise</h1>

<h3 align="center">First-aid guidance for students of the City College of Tagaytay (CCT).</h3>

<h4 align="center">AidWise is a mobile application for learning basic first aid, finding guidance for common injuries, and accessing campus medical assistance. Built with Flutter, it provides offline first-aid guides and a conversational assistant.</h4>
<p align="center">
  <a href="https://shiruuukawa.github.io/AidWise-WEB-/">Official Website</a> •
   <a href="https://github.com/Shiruuukawa/AidWise/releases">Download AidWise</a>
</p>

## Preview

<p align="center">
  <img src="docs/screenshots/home.jpg" width="23%" alt="Home">
  <img src="docs/screenshots/chatbot.jpg" width="23%" alt="Mr. P. Wise">
  <img src="docs/screenshots/first-aid-steps.jpg" width="23%" alt="First-aid guide">
  <img src="docs/screenshots/emergency.jpg" width="23%" alt="Emergency">
</p>

## Features

- Offline first-aid guides for common injuries
- Mr. P. Wise, an NLP-based conversational assistant
- English, Filipino and Taglish chat input
- Campus clinic information, emergency contacts and campus map
- Saved guides, first-aid kit checklist and appearance settings

## Mr. P. Wise

Mr. P. Wise uses rule-based natural language processing (NLP) to understand questions and follow-up messages. Its medical responses are restricted to AidWise's local first-aid knowledge base. The assistant is not a general-purpose generative AI and does not provide medical diagnoses.

Typed conversations work offline without external AI services. Voice input depends on device support. Filipino guide translations are still in progress.

## Device requirements

| Specification | Requirement |
| :--- | :--- |
| Device | Android smartphone or tablet |
| Operating system | Android 7.0 or newer |
| RAM | 3 GB recommended |
| Available storage | 200 MB recommended |
| Microphone | Optional, for voice input |

First-aid guides and typed conversations are available offline.

RAM and storage recommendations are estimates and are subject to device testing.

## App updates

AidWise includes a built-in update checker.

1. Open AidWise.
2. Navigate to Settings > Development.
3. Tap **Check for updates**.
4. If a new version is available, tap **View releases**.
5. Download and install the latest APK.

An internet connection is required to check for updates.

## Getting started

Download the Android APK from [Releases](https://github.com/Shiruuukawa/AidWise/releases).


### Google Play Protect
<p align="center">
  <img src="https://raw.githubusercontent.com/Shiruuukawa/AidWise/main/docs/screenshots/playprotect.jpg" width="280" alt="Google Play Protect prompt">
</p>

If Google Play Protect displays an "App scan recommended"
prompt, select **Scan app** before proceeding.
If you have verified the APK and trust the official
download source, you may select **Install without scanning**
to continue the installation.

To run from source, install Flutter and the Android SDK, then run:

```bash
git clone https://github.com/Shiruuukawa/AidWise.git
cd AidWise/aidwise
flutter pub get
flutter run --profile
```

To build a release APK:

```bash
flutter build apk --release
```

## About

Developed as a student project at the City College of Tagaytay, School of Computer Studies.

AidWise is for first-aid education and is not a substitute for professional medical care. Seek immediate medical assistance in an emergency. Medical content requires professional review before formal campus deployment.

<hr>

<p align="center">
  © 2026 AidWise. All rights reserved.
</p>
