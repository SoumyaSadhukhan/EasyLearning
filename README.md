<div align="center">

<img src="assets/images/logo.png" width="130" alt="Easy Learning Mascot" />

# Easy Learning

**An offline-first, child-friendly Flutter application teaching English verb tenses across 2,000 curated verbs — designed for young learners (ages 6–7).**

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Offline First](https://img.shields.io/badge/Storage-100%25%20Offline%20JSON-2EC4B6)](#-local-json-persistence)
[![Tests](https://img.shields.io/badge/Tests-55%20Passing-brightgreen)](#-testing--quality)
[![Flutter CI](https://github.com/SoumyaSadhukhan/EasyLearning/actions/workflows/flutter_ci.yml/badge.svg)](https://github.com/SoumyaSadhukhan/EasyLearning/actions/workflows/flutter_ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-pink.svg)](LICENSE)

</div>

---

## Overview

**Easy Learning** removes login gates, ads, and cluttered menus so a 6–7 year old child can open the app and start exploring how English verbs change across tenses right away.

Starting from a single inviting **Tense** card on the home screen, learners step one by one through **2,000 kid-friendly action words** (or type any sentence of their own), watch only the **verb configuration** transform across all 12 English tenses inside highlighted pastel pills, compare against the previous sentence above, and listen to both lines read aloud in an **Indian English (`en-IN`) female voice**.

---

## Key Features

- **Distraction-Free Child UI (`HomeScreen` & `TenseScreen`)**
  - Launches straight into a soft blush-pink and lavender interface with zero login walls or distracting clutter.
  - One primary **Tense** card opens the interactive practice screen with progress tracking (`1 / 2000`).

- **2,000 Kid-Safe Curated Verbs (`assets/data/verbs.json`)**
  - Prioritizes familiar Grade 1–2 everyday words first (`play`, `eat`, `read`, `draw`, `sing`, `dance`, `jump`, `swim`, `paint`, `bake`, ...), continuing sequentially up to **2,000** regular and irregular English verbs.
  - Every entry stores all 5 conjugations (`v1`, `v2`, `v3`, `v_ing`, `v_s`) paired with child-friendly subjects and Simple Present sentences.

- **Two-Step 12-Tense Matrix & Last History Comparison**
  - Starts each verb in **Simple Present**.
  - Choose from two kid-friendly dropdowns:
    - **When?**: `Present` · `Past` · `Future`
    - **How?**: `Simple` · `Continuous` · `Perfect` · `Perfect Continuous`
  - Tapping **Change** shifts the source sentence **up** into a `Last • [Tense]` history box, transforms **only the verb configuration** into the new tense below, and keeps the verb highlighted inside a glowing pastel pill in **both** sentences.

- **Direct Custom Sentence Typing + Morphological Fallback**
  - Learners or parents can directly type any custom sentence (e.g., *"Maya doodles a unicorn."*).
  - Backed by `SentenceParser` + `SentenceTransformationEngine` registered with all 2,000 dictionary verbs plus regular `-s`/`-ed`/`-ing` morphological inference for out-of-vocabulary regular verbs.

- **Offline Indian English (`en-IN`) Lady Voice Pronunciation (`PronunciationService`)**
  - Powered by `flutter_tts` using the device's on-device speech engine (Android TTS / Windows WinRT/SAPI).
  - Independent speaker buttons on **both** the upper **Last** sentence and the active **Current** sentence.
  - Automatically prefers `en-IN` female voices (such as `Microsoft Heera` on Windows and `en-in-x-enc` / `en-in-x-ahp` offline female voices on Android).

- **Offline JSON Persistence & Smart Resume (`tense_progress.json`)**
  - Atomic `.tmp` $\rightarrow$ rename writes with automatic `.bak` backup recovery via `JsonStorageService`.
  - Automatically saves progress when a learner tries a verb — practicing verb `40 / 2000` and reopening the app resumes directly from **`41 / 2000`**.

---

## Architecture

```mermaid
flowchart LR
    UI["HomeScreen & TenseScreen"] --> Provider["TenseLearningProvider"]
    UI --> TTS["PronunciationService (flutter_tts en-IN)"]
    Provider --> Engine["SentenceParser & TransformationEngine"]
    Provider --> Repo["VerbRepository"]
    Engine --> Helper["VerbHelper (2,000 Verbs + Regular Fallback)"]
    Repo --> Storage["JsonStorageService & StorageManager"]
    Storage --> Assets["assets/data/verbs.json & Local Device JSON"]
```

### Project Structure

```text
EasyLearning/
├── assets/
│   ├── data/
│   │   └── verbs.json                     # 2,000 curated verbs & base sentences
│   └── images/
│       └── logo.png                       # Owl mascot & app launcher artwork
├── lib/
│   ├── core/
│   │   ├── config/app_config.dart         # Schema versioning & offline file registry
│   │   ├── constants/app_constants.dart   # Child-friendly pastel palette & gradients
│   │   └── theme/app_theme.dart           # Material 3 theme configuration
│   ├── data/
│   │   ├── models/verb_model.dart         # 5-form VerbModel + sentence template fields
│   │   ├── repositories/verb_repository.dart
│   │   └── storage/
│   │       ├── json_storage_service.dart  # Atomic JSON persistence & .bak recovery
│   │       └── storage_manager.dart       # Asset bootstrapping & schema migration
│   ├── logic/
│   │   ├── engine/
│   │   │   ├── sentence_parser.dart
│   │   │   ├── sentence_transformation_engine.dart
│   │   │   └── verb_helper.dart
│   │   ├── providers/
│   │   │   └── tense_learning_provider.dart
│   │   └── services/
│   │       └── pronunciation_service.dart # Indian English female TTS controller
│   ├── ui/screens/
│   │   ├── home_screen.dart               # Clean Home screen with "Tense" card
│   │   └── tense_screen.dart              # Interactive tense learning & audio UI
│   └── main.dart                          # Offline app entry point
└── test/
    ├── unit/                              # Storage, parser, verb, and provider tests
    └── widget/                            # HomeScreen & TenseScreen UI flow tests
```

---

## Getting Started

### Prerequisites

- **Flutter SDK** (`stable` channel, Dart 3+)
- For **Android**: Android SDK (API 35+ configured) & physical device with USB debugging or emulator
- For **Windows Desktop**: Visual Studio 2022 (`Desktop development with C++`) & `nuget.exe` on `PATH` (used by `flutter_tts`)

### Installation & Run

```bash
# 1. Clone the repository
git clone https://github.com/SoumyaSadhukhan/EasyLearning.git
cd EasyLearning

# 2. Install Flutter packages
flutter pub get

# 3. Verify static analysis and tests
flutter analyze
flutter test

# 4. Run on Windows Desktop or connected Android device
flutter run -d windows
# or build an Android debug APK:
flutter build apk --debug
```

---

## Testing & Quality

Run the automated test suite anytime:

```bash
flutter analyze
flutter test
```

Latest verified checks:
- **Static Analysis:** `flutter analyze` $\rightarrow$ `No issues found`
- **Unit & Widget Tests:** `flutter test` $\rightarrow$ `55 / 55` tests passed (`tense_learning_test.dart`, `home_and_tense_screen_test.dart`, `sentence_transformation_test.dart`, `storage_test.dart`, `verb_helper_test.dart`, and supporting repository/widget tests)

---

## Tech Stack

| Layer | Technology |
| :--- | :--- |
| **Framework** | Flutter & Dart (Material 3) |
| **State Management** | `provider` (`ChangeNotifier`) |
| **Offline Storage** | `path_provider` + custom atomic `JsonStorageService` |
| **Pronunciation (TTS)** | `flutter_tts` (`en-IN` female voice selection) |

---

## License

This project is licensed under the **MIT License** — see the [LICENSE](LICENSE) file for details.
