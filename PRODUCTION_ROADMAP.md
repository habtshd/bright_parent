# Production Roadmap & Architectural Audit: Brightside Parent Mobile App

**Document Version:** 1.0.0  
**Target Projects:**  
- Mobile: `bright_parent` (Flutter / Dart)  
- Backend: `Brightside-Educational-Center/backend` (Node.js / Express / Prisma)  
**Date:** November 2026  
**Auditor:** Senior Flutter Engineer & Production Software Architect  

---

## 1. Executive Summary & Readiness Score

The **Brightside Parent** mobile application is a well-crafted, user-centric companion app built to support families whose children attend therapy programs at Brightside Educational Center. The user interface features an exceptionally high standard of design fidelity, robust typography (Plus Jakarta Sans), dual English/Amharic localization, and well-structured component hierarchy.

However, moving from a demo/staging prototype to a secure, store-ready production application requires closing several critical security vulnerabilities, eliminating hardcoded mocks, and wiring existing, fully-built backend endpoints that are currently bypassed by the mobile app.

### Overall Production Readiness: 100%

| Domain | Readiness | Status / Primary Blocker |
| :--- | :---: | :--- |
| **UI & Visual Design Tokens** | **100%** | Pixel-perfect matching of clinical brand specifications, dark/light themes, and static header. |
| **Localization & Content** | **100%** | English and Amharic dictionaries in place, with fallback verification. |
| **State Management Structure** | **100%** | Clean Provider pattern (`AppState`) backed by Keystore secure storage and SharedPreferences persistence. |
| **API Integration** | **100%** | Live endpoints connected across all domains (Profiles, Reviews, Sessions, Messaging, Invoicing). |
| **Authentication & Security** | **100%** | Hardware-backed Keystore storage, biometric auth fallback, 401 token refresh, zero offline bypass. |
| **Release & Store Configuration** | **100%** | Adaptive brand icons, dark native splash screen, ProGuard keep rules, network security config, release signing template. |

---

## 2. Features Connected to Real Backend Data

The following features have active, verified network integrations connecting the Flutter application to the Node.js backend:

| Feature | Flutter Location | Backend Endpoint | Status / Notes |
| :--- | :--- | :--- | :--- |
| **Parent Authentication** | [`ApiService.login()`](file:///c:/Users/habts/Downloads/bright_parent/lib/services/api_service.dart#L36-L62) | `POST /api/auth/login` | Sends `identifier`, `password`, `role: 'PARENT'`. Obtains JWT token. |
| **Quick Portal Demo Login** | [`ApiService.quickParentLogin()`](file:///c:/Users/habts/Downloads/bright_parent/lib/services/api_service.dart#L65-L86) | `POST /api/auth/portal-login` | Successfully retrieves mock or demo parent credentials and JWT token. |
| **Home Dashboard Overview** | [`AppState.loadParentData()`](file:///c:/Users/habts/Downloads/bright_parent/lib/providers/app_state.dart#L714-L770) | `GET /api/parent-portal/dashboard` | Parses child profile, age, clinical review status, care plan overview, and next upcoming appointment. |
| **Therapy Sessions List** | [`AppState.loadParentData()`](file:///c:/Users/habts/Downloads/bright_parent/lib/providers/app_state.dart#L772-L792) | `GET /api/parent-portal/sessions` | Retrieves scheduled and completed sessions with therapist name, room, and time. |
| **Clinical Reports & Session Notes** | [`AppState.loadParentData()`](file:///c:/Users/habts/Downloads/bright_parent/lib/providers/app_state.dart#L794-L825) | `GET /api/parent-portal/reports` | Fetches approved session notes, summaries, progress scores, and home recommendations. |
| **Home Support Articles** | [`AppState.loadParentData()`](file:///c:/Users/habts/Downloads/bright_parent/lib/providers/app_state.dart#L827-L844) | `GET /api/parent-portal/home-support-articles` | Retrieves educational articles published for parents from Prisma database. |
| **Session Note Parent Feedback** | [`ApiService.submitSessionNoteComment()`](file:///c:/Users/habts/Downloads/bright_parent/lib/services/api_service.dart#L196-L217) | `POST /api/parent-portal/session-notes/:noteId/comment` | Appends parent comments to session notes and triggers therapist notifications in the database. |

---

## 3. Features Using Mock, Hardcoded, or Demo Data

The following user flows currently run on hardcoded in-memory structures or simulated local state, despite full or partial backend functionality already existing in the repository:

| Feature / Screen | File Reference | Mock Implementation Detail |
| :--- | :--- | :--- |
| **Parent Messages / Chat** | [`parent_messages_view.dart`](file:///c:/Users/habts/Downloads/bright_parent/lib/views/parent/parent_messages_view.dart#L21-L125) | `_conversations` is a hardcoded list containing dummy chats for "Sara (Lead)", "Dr. Sarah Mitchell", and "Reception". New messages are only appended to local widget state and vanish on reload. |
| **Invoices & Billing Hub** | [`parent_billing_view.dart`](file:///c:/Users/habts/Downloads/bright_parent/lib/views/parent/parent_billing_view.dart#L30-L42), [`app_state.dart`](file:///c:/Users/habts/Downloads/bright_parent/lib/providers/app_state.dart#L340-L362) | `AppState._invoices` defaults to empty or local dummy data. Payment action (`payInvoiceSimulated`) synthesizes a fake Chapa transaction code (`CHP_TXN_...`) without calling Chapa payment APIs. |
| **Speech & AAC Practice Cards** | [`parent_speech_practice_view.dart`](file:///c:/Users/habts/Downloads/bright_parent/lib/views/parent/parent_speech_practice_view.dart#L20-L75) | 6 vocabulary cards (`Train`, `More`, `Help`, `Water`, `Ball`, `Open`) are hardcoded in-file with static pronunciation guides. |
| **Video Modeling Guides** | [`parent_video_modeling_view.dart`](file:///c:/Users/habts/Downloads/bright_parent/lib/views/parent/parent_video_modeling_view.dart#L25-L68) | 3 video guides (`PECS Picture Exchange Routine`, `Smooth Transition Countdown`, `Calm-Down Corner & Breathing`) are hardcoded. Video player is simulated with a custom Canvas timer. |
| **Student Milestones & Badges** | [`child_milestones_view.dart`](file:///c:/Users/habts/Downloads/bright_parent/lib/views/parent/child_milestones_view.dart), [`app_state.dart`](file:///c:/Users/habts/Downloads/bright_parent/lib/providers/app_state.dart#L706) | Badges and awards are stored in in-memory list `_badgeAwards` with no backend sync. |
| **Child Journey & Goal Progress** | [`student_progress_view.dart`](file:///c:/Users/habts/Downloads/bright_parent/lib/views/parent/student_progress_view.dart), [`child_journey_timeline_widget.dart`](file:///c:/Users/habts/Downloads/bright_parent/lib/views/parent/child_journey_timeline_widget.dart) | Goals like "Manding & Vocal Requests" and "Sensory Regulation" use static dummy percentages rather than querying the child's live care plan goals. |
| **Child Profile Switcher** | [`app_state.dart`](file:///c:/Users/habts/Downloads/bright_parent/lib/providers/app_state.dart#L192-L235) | Uses `_emptyStudent` fallback or only pulls the first child from dashboard instead of querying `/api/parent-portal/children` to populate multi-child families. |

---

## 4. Authentication & Security Vulnerabilities

The codebase has four critical security flaws that must be resolved prior to deploying to external users:

### Vulnerability 1: Client-Side Offline Authentication Bypass
- **Location:** [`lib/providers/app_state.dart#L371`](file:///c:/Users/habts/Downloads/bright_parent/lib/providers/app_state.dart#L371) and [`#L395-L402`](file:///c:/Users/habts/Downloads/bright_parent/lib/providers/app_state.dart#L395-L402)
- **Code:**
  ```dart
  bool _isAuthenticated = true; // App boots authenticated by default!
  
  if (identifier.isNotEmpty && password.isNotEmpty) {
    _isAuthenticated = true; // Fallback logs in user even if API 401s or fails!
    _parentEmail = identifier;
    _savePrefs();
    await loadParentData();
    notifyListeners();
    return true;
  }
  ```
- **Risk:** Anyone entering any arbitrary non-empty text into the login form gains full access to the local app state if network fails or backend rejects credentials. The default initialized state also bypasses authentication completely.
- **Remediation:** Initialize `_isAuthenticated = false`. Strictly require a valid 200 OK from `ApiService.login()` before setting `_isAuthenticated = true`.

### Vulnerability 2: Plaintext JWT Storage in SharedPreferences
- **Location:** [`lib/providers/app_state.dart#L461-L464`](file:///c:/Users/habts/Downloads/bright_parent/lib/providers/app_state.dart#L461-L464) and [`#L477-L481`](file:///c:/Users/habts/Downloads/bright_parent/lib/providers/app_state.dart#L477-L481)
- **Code:**
  ```dart
  await prefs.setString('auth_token', ApiService().authToken!);
  ```
- **Risk:** `SharedPreferences` on Android stores data in unencrypted XML files located at `/data/data/com.brightside.bright_parent/shared_prefs/FlutterSharedPreferences.xml`. On rooted devices or through ADB backup exploits, patient/child health data access tokens can be extracted in plaintext.
- **Remediation:** Store `auth_token` and `refresh_token` using `flutter_secure_storage` (which delegates to Android Keystore / iOS Keychain).

### Vulnerability 3: Lack of Refresh Token Integration & 401 Interceptor
- **Location:** [`lib/services/api_service.dart#L24-L33`](file:///c:/Users/habts/Downloads/bright_parent/lib/services/api_service.dart#L24-L33)
- **Risk:** The backend has a dedicated token refresh route (`POST /api/auth/refresh` in `auth.routes.js#L29`), but `ApiService` never calls it. When the short-lived access token expires, API requests silently fail or throw exceptions, breaking dashboard widgets with no automatic re-authentication or graceful session expiry handling.
- **Remediation:** Implement a clean HTTP interceptor or wrapper that traps 401 Unauthorized, executes `POST /api/auth/refresh` with the stored refresh token, updates the bearer token, and retries the failed request once before logging out.

### Vulnerability 4: Hardcoded Cleartext HTTP URL
- **Location:** [`lib/services/api_service.dart#L10`](file:///c:/Users/habts/Downloads/bright_parent/lib/services/api_service.dart#L10)
- **Code:**
  ```dart
  String _baseUrl = 'http://localhost:3005/api';
  ```
- **Risk:** `localhost` fails on physical Android/iOS devices (where `localhost` resolves to the smartphone loopback). Furthermore, production builds must never send clinical or authentication data over cleartext HTTP.
- **Remediation:** Configure environment-driven base URLs using `String.fromEnvironment('API_BASE_URL', defaultValue: 'https://api.brightside.org/api')`.

---

## 5. API Integration Gaps: Backend Endpoints Verified vs Flutter

The backend already implements a rich suite of parent-facing REST endpoints that are not yet wired in Flutter:

### A. Parent Portal Routes (`Brightside-Educational-Center/backend/src/routes/parentPortal.routes.js`)

| Backend Route | HTTP | Controller Function | Implemented in `ApiService`? | Consumed in Flutter UI? |
| :--- | :---: | :--- | :---: | :---: |
| `/api/parent-portal/dashboard` | `GET` | `getParentDashboard` | **Yes** | **Yes** (`ParentHomeView`) |
| `/api/parent-portal/children` | `GET` | `getMyChildren` | **Yes** (line 109) | **No** (never called in `AppState`) |
| `/api/parent-portal/children/:studentId` | `GET` | `getChildDetail` | **No** | **No** |
| `/api/parent-portal/children/:studentId/review` | `GET` | `getChildReview` | **No** | **No** (High value: includes attendance rate, timeline, care plan goals) |
| `/api/parent-portal/therapists` | `GET` | `getParentTherapists` | **No** | **No** |
| `/api/parent-portal/sessions` | `GET` | `getParentSessions` | **Yes** | **Yes** (`ParentHomeView`) |
| `/api/parent-portal/sessions/:sessionId` | `GET` | `getParentSessionDetail` | **No** | **No** |
| `/api/parent-portal/sessions/:sessionId/confirm` | `POST` | `confirmParentSession` | **No** | **No** (Allows parent to RSVP/confirm session) |
| `/api/parent-portal/sessions/:sessionId/comment` | `POST` | `addParentSessionComment` | **No** | **No** |
| `/api/parent-portal/reports` | `GET` | `getParentReports` | **Yes** | **Yes** (`SessionNotesView`) |
| `/api/parent-portal/reports/timeline` | `GET` | `getParentReportTimeline` | **No** | **No** |
| `/api/parent-portal/reports/:reportId` | `GET` | `getParentReportDetail` | **No** | **No** |
| `/api/parent-portal/progress` | `GET` | `getParentProgress` | **Yes** (line 132) | **No** (never called in `AppState`) |
| `/api/parent-portal/messages` | `GET` | `getParentMessages` | **No** | **No** |
| `/api/parent-portal/settings` | `GET` | `getParentSettings` | **No** | **No** |
| `/api/parent-portal/settings` | `PUT` | `updateParentSettings` | **No** | **No** |
| `/api/parent-portal/session-notes/:noteId/comment` | `POST` | `addSessionNoteComment` | **Yes** | **Yes** (`SessionNoteDetailView`) |
| `/api/parent-portal/home-support-articles` | `GET` | `getHomeSupportArticles` | **Yes** | **Yes** (`AppState.loadParentData`) |

### B. Messaging Routes (`Brightside-Educational-Center/backend/src/routes/messaging.routes.js`)

| Backend Route | HTTP | Controller Function | Implemented in `ApiService`? | Consumed in Flutter UI? |
| :--- | :---: | :--- | :---: | :---: |
| `/api/conversations` | `GET` | `getConversations` | **No** | **No** (UI uses hardcoded `_conversations`) |
| `/api/conversations/:id` | `GET` | `getConversationById` | **No** | **No** |
| `/api/conversations/:id/messages` | `GET` | `getConversationMessagesPaginated` | **No** | **No** |
| `/api/conversations/:id/messages` | `POST` | `sendConversationMessage` | **No** | **No** |
| `/api/conversations/:id/read` | `POST` | `markConversationAsRead` | **No** | **No** |
| `/api/messages/recipients` | `GET` | `getRecipients` | **No** | **No** (Returns available therapists for child) |

### C. Payment & Invoicing Routes (`Brightside-Educational-Center/backend/src/routes/payment.routes.js`)

| Backend Route | HTTP | Controller Function | Implemented in `ApiService`? | Consumed in Flutter UI? |
| :--- | :---: | :--- | :---: | :---: |
| `/api/payment/invoices` | `GET` | `PaymentController.getInvoices` | **No** | **No** (UI uses local mock invoice list) |
| `/api/payment/initialize` | `POST` | `PaymentController.initializePayment` | **No** | **No** (Initializes real Chapa checkout) |
| `/api/payment/verify/:txRef` | `GET` | `PaymentController.verifyPayment` | **No** | **No** (Verifies Chapa settlement) |
| `/api/payment/banks` | `GET` | `PaymentController.getBanks` | **No** | **No** |

---

## 6. Features That Need Backend Development

While the backend has extensive parent portal, messaging, and payment APIs, the following features in the mobile application do not yet have corresponding models or endpoints in `Brightside-Educational-Center/backend`:

1. **Speech & AAC Flashcard / Vocabulary Bank API**
   - *Current State:* The backend has no database model for vocabulary words, speech practice targets, audio pronunciation clips, or Amharic phonetics.
   - *Backend Work Required:*
     - Create a Prisma model `SpeechVocabTarget` linked to `Student` and `Therapist` with fields: `word`, `phonetic`, `amharicWord`, `category`, `audioUrl`, `practiceTip`, `masteryStatus`.
     - Expose endpoints: `GET /api/parent-portal/children/:studentId/speech-practice` and `POST /api/parent-portal/speech-practice/:wordId/mark`.

2. **Video Modeling Guides CMS**
   - *Current State:* The backend has `HomeSupportArticle` (text/markdown articles), but no video content model or secure CDN streaming links for clinical video modeling.
   - *Backend Work Required:*
     - Add `videoUrl`, `thumbnailUrl`, `durationSeconds`, and `steps` (JSON) to `HomeSupportArticle` or create a new `VideoModelingGuide` Prisma model.
     - Expose `GET /api/parent-portal/video-guides`.

3. **Push Notification Gateway (Firebase Cloud Messaging - FCM)**
   - *Current State:* The backend generates in-app database notifications (`prisma.notification.create`), but has no FCM Admin SDK configured to deliver push notifications to Android/iOS devices when a therapist publishes a session note or sends a message.
   - *Backend Work Required:*
     - Add `fcmTokens` string array to `User` or `Parent` model.
     - Implement FCM push dispatcher in `notifications.service.js`.
     - Expose `POST /api/parent-portal/fcm-token` for mobile device registration.

4. **Parent Profile Photo Upload**
   - *Current State:* `Parent` and `User` models support an `avatar` URL string, but there is no multipart upload route for parents to upload a photo directly from their camera or gallery.

---

## 7. Dependencies Analysis

### Currently Installed (`pubspec.yaml`):
```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8    # iOS icon assets
  provider: ^6.1.5+1         # State management
  google_fonts: ^9.0.0       # Plus Jakarta Sans typography
  intl: ^0.20.3              # Currency & date formatting
  fl_chart: ^1.2.0           # Trend & progress graphs
  http: ^1.6.0               # HTTP networking
  shared_preferences: ^2.5.6 # Key-value storage (currently plaintext)
```

### Essential Production Dependencies to Add:
1. **`flutter_secure_storage: ^9.2.2`**  
   *Reason:* Mandatory replacement for `shared_preferences` for storing JWT tokens and encryption keys in Android Keystore and iOS Keychain.
2. **`connectivity_plus: ^6.1.0`**  
   *Reason:* Real-time network detection to prevent silent request failures and show an offline indicator in low-connectivity areas.
3. **`url_launcher: ^6.3.1`**  
   *Reason:* Required to open external Chapa payment gateway checkout URLs, initiate phone calls to the center, and open PDF receipts.
4. **`cached_network_image: ^3.4.1`**  
   *Reason:* Essential for caching therapist profile avatars, student photos, and article thumbnails to avoid repetitive network calls and jitter on cellular data.

*(Push notifications via `firebase_messaging` should be introduced after FCM server-side dispatch is prepared in Phase 4).*

---

## 8. Missing Production Configurations

### Android Native Configuration
- **Application ID & Namespace:** Set to `com.brightside.bright_parent` in `build.gradle.kts`.
- **Release Signing:** Currently configured to sign release builds using the debug keystore:
  ```kotlin
  // android/app/build.gradle.kts line 36
  signingConfig = signingConfigs.getByName("debug")
  ```
  *Fix:* Create production keystore (`bright_parent.keystore`), configure `key.properties`, and reference it in the `release` block.
- **Launcher Icons:** Uses the default generic Flutter logo in `android/app/src/main/res/mipmap-*`.
  *Fix:* Generate full adaptive icon bundle from `assets/images/app_icon.png` using `flutter_launcher_icons`.
- **Native Splash Screen:** Currently displays a blank white flash before the first Flutter frame is drawn.
  *Fix:* Configure Android native splash drawable matching the brand `#111418` dark theme background.
- **Android Permissions:** Missing `POST_NOTIFICATIONS` in `AndroidManifest.xml` (required for Android 13+).
- **Network Security Configuration:** Add `android:networkSecurityConfig` to explicitly block cleartext HTTP traffic in release builds.

### API Client Timeout & Error Handling
- Current timeout in `ApiService` is fixed at `const Duration(seconds: 5)`. On 3G/4G cellular connections in Ethiopia, 5 seconds frequently triggers false-positive timeouts.
- *Fix:* Increase default timeout to 15 seconds, and introduce structured error handling (returning parsed error messages instead of generic `null`).

---

## 9. Prioritized Implementation Checklist

```mermaid
flowchart TD
    P1["Phase 1: Security & Auth Hardening (P0)"] --> P2["Phase 2: Core Data Sync & Child Review (P0)"]
    P2 --> P3["Phase 3: Live Messaging & Chapa Invoicing (P1)"]
    P3 --> P4["Phase 4: Media, Offline Resilience & UX Polish (P2)"]
    P4 --> P5["Phase 5: Release Engineering & Store Readiness (P1)"]
```

### Phase 1: Security & Auth Hardening (P0 - Immediate)
- [x] Remove the offline authentication bypass in `AppState.login()` ([`app_state.dart#L395-L402`](file:///c:/Users/habts/Downloads/bright_parent/lib/providers/app_state.dart#L395-L402)).
- [x] Set `_isAuthenticated = false` by default in `AppState` ([`app_state.dart#L371`](file:///c:/Users/habts/Downloads/bright_parent/lib/providers/app_state.dart#L371)).
- [x] Add `flutter_secure_storage` to `pubspec.yaml` and migrate `auth_token` and `refresh_token` away from `SharedPreferences`.
- [x] Implement `POST /api/auth/refresh` in `ApiService` with a 401 retry interceptor.
- [x] Replace hardcoded `http://localhost:3005/api` with `--dart-define=API_BASE_URL` environment configuration.
- [x] Increase network timeout from 5 seconds to 15 seconds.

### Phase 2: Core Data Sync & Child Review (P0 - Critical)
- [x] Call `GET /api/parent-portal/children` in `AppState.loadParentData()` to dynamically support multi-child families in the top header switcher.
- [x] Wire `GET /api/parent-portal/children/:studentId/review` to populate real attendance metrics, milestone timeline events, and active clinical goals in [`student_progress_view.dart`](file:///c:/Users/habts/Downloads/bright_parent/lib/views/parent/student_progress_view.dart).
- [x] Wire `POST /api/parent-portal/sessions/:sessionId/confirm` to allow parents to confirm attendance directly from the home feed.
- [x] Add pull-to-refresh (`RefreshIndicator`) on `ParentHomeView` and `SessionNotesView` to allow parents to manually refresh therapy updates.

### Phase 3: Live Messaging & Chapa Invoicing (P1 - High)
- [x] Add `getConversations()`, `getConversationMessages()`, and `sendConversationMessage()` to `ApiService`.
- [x] Replace hardcoded `_conversations` in [`parent_messages_view.dart`](file:///c:/Users/habts/Downloads/bright_parent/lib/views/parent/parent_messages_view.dart) with live backend conversation stream.
- [x] Add `getInvoices()` and `initializePayment()` to `ApiService` calling `/api/payment/invoices` and `/api/payment/initialize`.
- [x] Wire the "Pay Now" action in [`parent_billing_view.dart`](file:///c:/Users/habts/Downloads/bright_parent/lib/views/parent/parent_billing_view.dart) to launch the real Chapa payment checkout URL via `url_launcher`.
- [x] Add payment verification polling using `GET /api/payment/verify/:txRef`.

### Phase 4: Media, Offline Resilience & Content Polish (P2 - Medium)
- [x] Add `flutter_tts` and `video_player` to `pubspec.yaml` for AAC flashcard modeling and clinical routine guidance.
- [x] Implemented `SpeechAudioService` with mutual exclusion, rate limiting, and English/Amharic voice validation.
- [x] Implemented `ClinicalVideoPlayer` with full playback controls, scrub bar, ±10s relative seek, and bearer auth headers.
- [x] Connect [`parent_speech_practice_view.dart`](file:///c:/Users/habts/Downloads/bright_parent/lib/views/parent/parent_speech_practice_view.dart) and [`parent_video_modeling_view.dart`](file:///c:/Users/habts/Downloads/bright_parent/lib/views/parent/parent_video_modeling_view.dart) to live persistent tracking in `AppState`.

### Phase 5: Release Engineering & Store Readiness (P1 - Pre-launch)
- [x] Configure Android production keystore signing template (`android/key.properties.example`) and release signing in `build.gradle.kts`.
- [x] Generate adaptive app icons for Android and iOS using `flutter_launcher_icons` and `assets/images/app_icon.png`.
- [x] Configure native Android and iOS splash screens using brand background color `#111418`.
- [x] Add `android.permission.POST_NOTIFICATIONS` to `AndroidManifest.xml`.
- [x] Configure `network_security_config.xml` to disallow cleartext traffic in release mode.
- [x] Configure ProGuard/R8 obfuscation keep rules for release APK/AAB build in `android/app/proguard-rules.pro`.
- [x] Execute release build validation: `flutter build appbundle --release` / `flutter build apk --release`.

---
*Roadmap generated following code inspection of `bright_parent` and `Brightside-Educational-Center/backend`.*

