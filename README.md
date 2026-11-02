# Brightside Parent Companion App

A dedicated Flutter companion application for parents to monitor their child's therapy progress, review clinical session notes, track developmental milestones, and coordinate care schedules with therapists.

Part of the **Brightside** therapy management ecosystem, designed with a warm amber palette (`#F59E0B`), accessible typography (Plus Jakarta Sans), and intuitive parent-centric navigation.

---

## 🌟 Key Features

- **Warm Onboarding Slideshow**: Welcoming introduction detailing how the platform supports child development and family collaboration.
- **Parent Portal Dashboard**: Comprehensive daily view of child therapy breakdown, recent activities, and quick actions.
- **Session Notes & Reports**: Access detailed clinical documentation from licensed therapists, including session goals, progress scores, and at-home exercise recommendations.
- **Direct Therapist Communication**: Interactive "Ask Question" modal allowing parents to submit inquiries and receive feedback on their child's therapy.
- **Milestones & Progress Analytics**: Visual progress charts powered by `fl_chart` tracking speech, occupational, behavioral, and physical therapy milestones over time.
- **Child Profile & Privacy Avatar**: Manage child details, medical & therapy profiles, and customize privacy avatar settings.
- **Schedule Management**: Keep track of upcoming therapy appointments, session durations, and therapists.
- **Bilingual & Adaptive Design**: Full support for English and Amharic with seamless Light and Dark mode switching.

---

## 🏗️ Architecture & Tech Stack

- **Framework**: [Flutter](https://flutter.dev/) (SDK ^3.13.4 / 3.47+)
- **Language**: [Dart](https://dart.dev/)
- **State Management**: [`provider`](https://pub.dev/packages/provider)
- **Design & Typography**: [`google_fonts`](https://pub.dev/packages/google_fonts) (Plus Jakarta Sans)
- **Data Visualization**: [`fl_chart`](https://pub.dev/packages/fl_chart)
- **Supported Platforms**: Android, iOS, Web, Windows, macOS, Linux

---

## 📁 Project Structure

```
bright_parent/
├── android/               # Android native configuration & Gradle scripts
├── ios/                   # iOS native configuration & Runner workspace
├── web/                   # Web application entry & manifests
├── windows/               # Windows desktop runner & CMake files
├── macos/                 # macOS desktop runner
├── linux/                 # Linux desktop runner
├── lib/
│   ├── main.dart          # Application entry point
│   ├── core/
│   │   └── theme/         # AppTheme, AppColors (Amber 60-30-10 palette)
│   ├── models/            # Data models (Student, SessionNote, Milestone, etc.)
│   ├── providers/         # AppState ChangeNotifier (state, theme, language)
│   ├── views/
│   │   ├── main_shell.dart          # Bottom navigation shell
│   │   ├── avatar_picker_dialog.dart # Avatar customizer dialog
│   │   ├── welcome/                 # Onboarding slideshow
│   │   ├── parent/                  # Parent dashboard, notes, profile, milestones
│   │   ├── schedule/                # Therapy appointments calendar
│   │   └── settings/                # Preferences, theme, language
│   └── widgets/           # Reusable UI widgets & components
├── test/
│   └── widget_test.dart   # Automated smoke and navigation tests
└── pubspec.yaml           # Project dependencies and metadata
```

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (version 3.13.4 or newer)
- Dart SDK
- Android Studio / Xcode / VS Code with Flutter extension

### Installation & Run

1. Clone the repository:
   ```bash
   git clone https://github.com/habtshd/bright_parent.git
   cd bright_parent
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Run the application:
   ```bash
   flutter run
   ```

4. Run tests:
   ```bash
   flutter test
   ```
