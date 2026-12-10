# 🚀 OrbiTask — Enterprise Workspace, Task Management & Real-Time Collaboration App

<p align="center">
  <img src="assets/logo.png" alt="OrbiTask Logo" width="120" />
</p>

<p align="center">
  <strong>A cross-platform Flutter workspace application featuring Agile Project Management, Kanban Task Boards, Real-Time Team Chat & Direct Messaging via Pusher Channels, Media & Voice Messaging, Issue Tracking, Project Wiki, Interactive Calendar, and Enterprise Role-Based Access Control (RBAC).</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-v3.19+-02569B?logo=flutter" alt="Flutter Version" />
  <img src="https://img.shields.io/badge/Dart-v3.0+-0175C2?logo=dart" alt="Dart Version" />
  <img src="https://img.shields.io/badge/Backend%20API-REST%20v1-green" alt="REST API" />
  <img src="https://img.shields.io/badge/Realtime-Pusher%20Channels-purple?logo=pusher" alt="Pusher" />
  <img src="https://img.shields.io/badge/Storage-GetStorage-orange" alt="Storage" />
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Web%20%7C%20Desktop-blue" alt="Platforms" />
  <img src="https://img.shields.io/badge/License-MIT-green" alt="License" />
</p>

---

## 📖 Table of Contents

- [Overview](#-overview)
- [Application Flow & Navigation](#-application-flow--navigation)
  - [Startup & Auth Flow](#startup--auth-flow)
  - [Role-Based Navigation Shell](#role-based-navigation-shell)
  - [Feature Flows](#feature-flows)
- [Key Features & Modules](#-key-features--modules)
- [Architecture & Tech Stack](#-architecture--tech-stack)
- [Project Directory Structure](#-project-directory-structure)
- [Environment Configuration & API Setup](#-environment-configuration--api-setup)
- [Getting Started](#-getting-started)
- [Security & Network Configuration](#-security--network-configuration)
- [License](#-license)

---

## 🌟 Overview

**OrbiTask** (package `projectchat`, v1.0.0) is an enterprise-grade, cross-platform mobile and desktop collaboration application built with **Flutter**. It integrates team communication, agile project workflows, bug tracking, document management, wiki documentation, calendar scheduling, and administrative governance into a single interface.

The application communicates with a REST API (`https://orbitask.abraca-dabra.com/api/v1`) and connects to **Pusher Channels** WebSockets for real-time events (presence tracking, typing indicators, message reactions, live chat updates, and notifications).

---

## 🔄 Application Flow & Navigation

### Startup & Auth Flow

```
main()
 ├── SystemChrome.setEnabledSystemUIMode(edgeToEdge)
 ├── GetStorage.init()
 ├── ConnectivityService.instance.initialize()
 ├── SessionManager.instance.initialize()
 └── SessionManager.onUnauthorized -> AppToast + pushAndRemoveUntil(LoginScreen)
      │
      ▼
ProjectChatApp (MaterialApp + AppStateScope + Light/Dark Theme)
      │
      ▼
ConnectivityGate (Listens to network state; shows NoInternetScreen if offline)
      │
      ▼
AuthGate
 ├── onboarding_complete == false ──► OnboardingScreen
 ├── !SessionManager.isLoggedIn   ──► LoginScreen (Sign In / Sign Up / Forgot Password)
 └── Logged In                    ──► RootShell (+ background GET /auth/me role sync)
```

1. **Initialization (`lib/main.dart`)**: Initializes `GetStorage`, `ConnectivityService`, and `SessionManager`, and registers the global `onUnauthorized` (HTTP `401`) handler that clears the session and redirects to `LoginScreen`.
2. **Connectivity Guard (`ConnectivityGate`)**: Wraps the root route so any loss of internet connectivity automatically presents `NoInternetScreen` and restores the active flow once reconnected.
3. **Auth Gate (`AuthGate`)**: Routes immediately without an intermediate splash delay based on `onboarding_complete` and `SessionManager.instance.isLoggedIn`, while validating the token and syncing the user's role via `GET /auth/me` in the background.

### Role-Based Navigation Shell

Inside `RootShell` (`lib/app/root_shell.dart`), bottom navigation tabs adapt to the active user's role (`AppState.activeRole`):

| Role | Bottom Navigation Tabs |
| :--- | :--- |
| **Admin / Manager** | `Home` (`DashboardScreen`) · `Projects` (`GroupsScreen`) · `Tasks` (`TasksScreen`) · `Files` (`FilesScreen`) · `Issues` (`IssuesScreen`) |
| **Employee** | `Projects` (`GroupsScreen`) · `Tasks` (`TasksScreen`) · `Files` (`FilesScreen`) · `Issues` (`IssuesScreen`) |

The persistent top app bar provides quick access to:
- **Global Search** (`GlobalSearchDelegate`) across projects, tasks, and workspace items
- **Notifications** (`NotificationsScreen`) with a live unread badge counter
- **Profile & Workspace Menu** (`ProfileScreen`), which connects to Settings, Wiki Hub, Direct Messages, Team Directory, and (for Admins) the Admin Console

### Feature Flows

- **Projects → Details → Chat / Wiki / Members**:
  `GroupsScreen` → `ProjectDetailsScreen` (tabs for Overview, Tasks, Files, Team Chat, Project Wiki, Members) → `ChatScreen` (real-time Pusher channel, voice notes, media, polls, `@mentions`, convert message to task) or `ProjectWikiScreen`.
- **Tasks & Calendar**:
  `TasksScreen` (List view / Kanban board + filter sheet) → `TaskDetailScreen` (subtasks, comments, assignees, activity) / `CalendarScreen` (monthly grid + task deadline projection + custom events).
- **Wiki & Knowledge Base**:
  `WikiHubScreen` (global hub) or `ProjectWikiTab` → `ProjectWikiScreen` (nested page tree) → `WikiPageDetailScreen` (Markdown reader + `WikiRevisionsSheet`) → `WikiPageEditScreen` (Markdown editor + icon & cover color pickers).
- **Direct Messaging (DM)**:
  `DmConversationsScreen` → `DmChatScreen` (1-on-1 real-time messaging with attachments, voice notes, polls, and reactions).
- **Issues & Files**:
  `IssuesScreen` → `IssueDetailScreen` / Report Bug modal; `FilesScreen` → category tabs, grid/list toggle, upload dialog, and preview/download sheet.
- **Admin Governance**:
  `ProfileScreen` → `AdminConsoleScreen` (user management, RBAC role & permission matrix, audit logs) and `UserDetailsScreen`.

---

## 🎯 Key Features & Modules

| Module | Capabilities |
| :--- | :--- |
| **Authentication (`auth`)** | Onboarding walkthrough, login/register, forgot/reset password, `AuthGate`, `GetStorage` persistence, global `401` session interceptor |
| **Dashboard (`personalization`)** | Live KPI metric cards, task status donut chart, upcoming deadlines, recent activity feed, global search |
| **Projects (`project`)** | Grid/list project catalog, priority & progress tracking, project creation, multi-tab `ProjectDetailsScreen`, member management |
| **Team Chat & DM (`project`)** | Pusher `presence-project.{id}` real-time events, typing indicators, online presence, `@mentions`, voice notes (`record` + `just_audio`), image/video/file attachments, in-chat polls, emoji reactions, pin/edit/delete, message-to-task conversion |
| **Tasks & Calendar (`task`)** | List & Kanban board views, multi-criteria filtering, subtasks, comments, interactive monthly calendar with task projection & event creation |
| **Issues (`issues`)** | Bug lifecycle (*Open*, *In Progress*, *Resolved*, *Closed*), severity badges (*Critical*, *High*, *Medium*, *Low*), issue detail view & reporting |
| **Files (`files`)** | Category tabs (*All*, *Documents*, *Images*, *Media*, *Code*, *Archives*), grid/list switcher, `file_picker` uploads, local downloads & `open_filex` |
| **Wiki (`wiki`)** | Global `WikiHubScreen`, project `ProjectWikiScreen` tree, `flutter_markdown` reader, revision history sheet, Markdown editor with icon & color pickers |
| **Admin & Personalization (`personalization`)** | Team directory, user profiles, notification center, appearance/password settings, RBAC permission matrix, audit logs |
| **Connectivity (`core` / `data`)** | `connectivity_plus` live listener, `ConnectivityGate` offline screen, `AppToast` global banner alerts |

---

## 🏗️ Architecture & Tech Stack

The project follows a **Feature-First Architecture** with `ChangeNotifier` / `ValueNotifier` controllers, dedicated REST/WebSocket service layers, and typed models:

```
┌────────────────────────────────────────────────────────┐
│                   Presentation Layer                   │
│   (Screens, Widgets, Shimmers, Dialogs, BottomSheets)  │
└───────────────────────────▲────────────────────────────┘
                            │ listens to / triggers
┌───────────────────────────┴────────────────────────────┐
│                    Controller Layer                    │
│     (ChangeNotifiers, ValueNotifiers, Optimistic UI)   │
└───────────────────────────▲────────────────────────────┘
                            │ invokes
┌───────────────────────────┴────────────────────────────┐
│                     Service Layer                      │
│    (ApiClient, RealtimeChatService, SessionManager)    │
└───────────────────────────▲────────────────────────────┘
                            │ reads / writes
┌───────────────────────────┴────────────────────────────┐
│                  Data & Network Layer                  │
│  (REST API v1, Pusher Channels WebSocket, GetStorage)  │
└────────────────────────────────────────────────────────┘
```

### Core Libraries & Dependencies

| Dependency | Purpose |
| :--- | :--- |
| **`flutter`** | Cross-platform UI toolkit |
| **`http`** | REST API networking with timeouts and bearer token interceptors |
| **`pusher_channels_flutter`** | Real-time WebSocket connection, presence channels & client events |
| **`get_storage`** | Fast, synchronous local key-value storage |
| **`connectivity_plus`** | Live network state monitoring (Wi-Fi, Cellular, Offline) |
| **`record`** | Audio recording for voice messages |
| **`just_audio`** | Audio playback with seeking and duration control |
| **`video_player`** | In-app video playback |
| **`file_picker`** | Native file and document picker |
| **`open_filex`** | Opens downloaded documents in external native apps |
| **`gal`** | Saves images and videos directly to the device gallery |
| **`flutter_markdown`** | Markdown parser and renderer for the project wiki |
| **`path_provider`** | Access to app cache and external document directories |
| **`permission_handler`** | Runtime permission requests (Microphone, Storage, Camera) |
| **`device_info_plus`** | Device identification for telemetry and session headers |

---

## 📁 Project Directory Structure

```
OrbiTask with Calls/
├── android/                                    # Android native config (network_security_config.xml)
├── ios/                                        # iOS native configuration
├── assets/                                     # Static assets (logo.png) & fonts (Outfit / Sora)
├── lib/
│   ├── main.dart                               # App bootstrap, storage, connectivity & 401 handler
│   │
│   ├── app/                                    # Application Shell & Global State
│   │   ├── app.dart                            # ProjectChatApp (MaterialApp, themes, ConnectivityGate)
│   │   ├── app_state.dart                      # AppState & AppStateScope (theme mode, role, user)
│   │   └── root_shell.dart                     # Role-based bottom navigation & top app bar
│   │
│   ├── core/                                   # Core Infrastructure & Utilities
│   │   ├── config/api_endpoints.dart           # ApiConfig & REST endpoint definitions
│   │   ├── constants/app_constants.dart        # App names, storage keys, statuses & priorities
│   │   ├── error/                              # ApiErrorHandler, AppException, ErrorMessages
│   │   ├── network/                            # ApiClient & NoInternetScreen
│   │   ├── storage/                            # AuthStorage, SecureStorage, SessionManager
│   │   ├── theme/                              # AppTheme & AppColors (light/dark tokens)
│   │   └── utils/                              # AppToast & DeviceUtility
│   │
│   ├── data/                                   # Shared Data, Services & Reusable UI
│   │   ├── models/                             # User & MentionUser models
│   │   ├── services/                           # Connectivity, DeviceInfo, Mention, Permission, RealtimeChat
│   │   └── widgets/                            # AppBarActions, Avatar, ConnectivityGate, GlobalSearchDelegate, Shimmer, etc.
│   │
│   └── features/                               # Feature-First Modules
│       ├── auth/                               # AuthGate, LoginScreen, ForgotPassword, OnboardingScreen
│       ├── files/                              # FilesScreen, upload & preview widgets
│       ├── issues/                             # IssuesScreen, IssueDetailScreen, bug reporting
│       ├── personalization/                    # Dashboard, Profile, Settings, Notifications, AdminConsole, UserDetails
│       ├── project/                            # Projects (GroupsScreen), ProjectDetails, Chat, DM, Team
│       ├── task/                               # TasksScreen (List/Kanban), TaskDetail, CalendarScreen
│       └── wiki/                               # Knowledge Base & Markdown Documentation
│           ├── controllers/
│           ├── models/
│           ├── services/
│           └── screens/
│               ├── wiki_hub/                   # WikiHubScreen + widgets/
│               ├── project_wiki/               # ProjectWikiScreen + widgets/
│               ├── wiki_page_detail/           # WikiPageDetailScreen + widgets/
│               └── wiki_page_edit/             # WikiPageEditScreen + widgets/
│
├── pubspec.yaml                                # Dependencies, assets & font declarations
└── README.md                                   # Project documentation
```

---

## ⚙️ Environment Configuration & API Setup

Runtime defaults are defined in `lib/core/config/api_endpoints.dart` (`ApiConfig`) and can be overridden at build/run time using `--dart-define`:

| Environment Variable | Default Production Value | Description |
| :--- | :--- | :--- |
| `DOMAIN` | `https://YOUR_DOMAIN.com` | Base domain (`baseUrl` automatically resolves to `$DOMAIN/api/v1`) |
| `PUSHER_KEY` | `YOUR_KEY_USE` | Pusher Channels Application Key |
| `PUSHER_CLUSTER` | `ap2` | Pusher Channels Cluster Region |

### Overriding at Runtime / Build Time

```bash
flutter run \
  --dart-define=DOMAIN=https://orbitask.abraca-dabra.com \
  --dart-define=PUSHER_KEY=your_key \
  --dart-define=PUSHER_CLUSTER=ap2
```

---

## 🚀 Getting Started

### Prerequisites
- **Flutter SDK:** `3.19.0` or higher ([Install Flutter](https://docs.flutter.dev/get-started/install))
- **Dart SDK:** `3.0.0` or higher (`>=3.0.0 <4.0.0`)
- **Android Studio** or **VS Code** with Flutter & Dart extensions
- For iOS builds: **macOS** with **Xcode 15+** and **CocoaPods**

### Installation

```bash
flutter pub get
flutter doctor
```

### Running the App

```bash
# Run on default connected device
flutter run

# Run on a specific device
flutter devices
flutter run -d <device-id>
```

### Building for Production

```bash
flutter build apk --release        # Android APK
flutter build appbundle --release  # Android App Bundle (Play Store)
flutter build ipa --release        # iOS IPA
flutter build web --release        # Web
```

---

## 🔒 Security & Network Configuration

- **Bearer Token Authorization:** Authenticated API requests automatically attach `Authorization: Bearer <token>`.
- **Global Session Guard:** `401 Unauthorized` responses trigger `SessionManager.instance.onUnauthorized`, clearing cached session data and redirecting to `LoginScreen`.
- **Android Network Security:** SSL and cleartext policies are configured in `android/app/src/main/res/xml/network_security_config.xml`.
- **Runtime Permissions:** Microphone, Storage, and Camera permissions are requested on demand when recording voice notes or picking/saving media.

---

## 📄 License

This project is licensed under the **BSquare Softwares License**.
