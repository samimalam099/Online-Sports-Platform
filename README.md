# PlayXera — Online Sports Platform

PlayXera is a full-stack Flutter and NestJS sports ecosystem across India. The application enables users to discover sports, search across all entities, book academies, reserve grounds/courts, hire certified coaches, track local matches & tournaments, purchase gear via a sports marketplace, and manage wallets, bookings, and player profiles.

---

## Technology Stack

- **Frontend**: Flutter / Dart with Material 3 Design (`flutter_riverpod`, `go_router`, `dio`)
- **Backend**: NestJS & TypeScript with Prisma ORM and MySQL
- **Payments**: PlayXera Wallet & Razorpay
- **Notifications & Auth**: Firebase Cloud Messaging, JWT + Refresh Token Rotation, Google Sign-In

---

## Architecture

The project follows a **Feature-First Clean Architecture**:

```
lib/
├── app/                        # Application level setup, router, theme, config
│   ├── app.dart                # MaterialApp.router configuration
│   ├── config/                 # Environment & build configurations
│   ├── router/                 # GoRouter & route paths definition
│   └── theme/                  # Centralized design tokens & Material 3 ThemeData
│
├── core/                       # Shared infrastructure & core building blocks
│   ├── constants/              # Global constants
│   ├── errors/                 # AppException hierarchy & Failure handling
│   ├── extensions/             # BuildContext extensions
│   ├── network/                # ApiClient, DioClient, Interceptors, Endpoints
│   ├── providers/              # Riverpod core dependency providers
│   ├── storage/                # StorageService & SecureStorageService
│   ├── utils/                  # AppLogger, Result<T> functional handler
│   └── widgets/                # Generic reusable UI components (AppButton, AppTextField, etc.)
│
├── features/                   # Feature-first modules
│   ├── auth/
│   ├── splash/
│   ├── onboarding/
│   ├── home/
│   ├── sports/
│   ├── academies/
│   ├── academy_booking/
│   ├── grounds/
│   ├── ground_booking/
│   ├── coaches/
│   ├── matches/
│   ├── tournaments/
│   ├── player_profile/
│   ├── ai_assistant/
│   ├── video_analysis/
│   ├── marketplace/
│   ├── notifications/
│   └── settings/
│
└── main.dart                   # Application entry point
```

Each feature adheres strictly to Clean Architecture separation:
- `data/`: Data sources, API models, and repository implementations.
- `domain/`: Business domain entities, repository interfaces, and use cases.
- `presentation/`: Riverpod providers, pages/screens, and feature widgets.

---

## Setup & Running Instructions

### Prerequisites
- Flutter SDK (3.22.0 or higher)
- Dart SDK (3.4.0 or higher)
- Android Studio / Xcode for emulators and physical devices

### Steps
1. **Clone the repository**:
   ```bash
   git clone https://github.com/your-org/online_sports_platform.git
   cd online_sports_platform
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Run Code Generation (if using Freezed/JSON Models)**:
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

4. **Run the Application**:
   - **Development Mode** (default):
     ```bash
     flutter run
     ```
   - **Production APK / AAB**:
     ```bash
     flutter build apk --release
     flutter build appbundle --release
     ```

---

## Environment Setup & Configuration

`flutter run` uses the local backend (`http://localhost:3000/api/v1`; Android
emulator: `http://10.0.2.2:3000/api/v1`). Release APK and AAB builds use
`https://api.playxera.in/api/v1`, regardless of `API_BASE_URL` in `.env`.

For a physical Android device on the same Wi-Fi, pass the development machine's
LAN address explicitly:

```bash
flutter run --dart-define=API_BASE_URL=http://<LAN-IP>:3000/api/v1
```

Use `--dart-define=API_BASE_URL=...` to override the API URL in a non-release
build; release builds always use the production API.

> **Note on Secrets**: API keys (Google Maps, Firebase) are loaded dynamically or passed via environment variables during CI/CD build pipelines. Secrets must never be hardcoded into source control.

---

## Navigation & App Routes

Navigation is driven by GoRouter with 21 core route endpoints and persistent bottom shell navigation:

- `/splash` - Splash Screen
- `/onboarding` - User Onboarding
- `/login` - Authentication
- `/home` - Home Dashboard (Shell Branch 0)
- `/sports` - Discover Sports (Shell Branch 1)
- `/grounds` - Grounds Directory (Shell Branch 2)
- `/matches` - Local Matches (Shell Branch 3)
- `/player` - Player Sports Profile (Shell Branch 4)
- `/academies` & `/academy/:id` & `/academy/:id/join` - Academies & Session Bookings
- `/ground/:id` & `/ground/:id/book` - Ground Slot Bookings
- `/coaches` & `/coach/:id` - Coach Profiles & Hire
- `/tournaments` - Tournaments
- `/ai` - AI Voice/Text Sports Assistant
- `/video-analysis` - AI Video Performance Analysis
- `/marketplace` - Sports Equipment Store
- `/notifications` - Notifications Center
- `/settings` - App Settings

---

## Design Tokens & Design System

Centralized design system located in `lib/app/theme/`:
- **Colors** (`app_colors.dart`): Electric Emerald (`#00E676`), Cyber Cyan (`#06B6D4`), Midnight Obsidian (`#0F172A`).
- **Typography** (`app_typography.dart`): Material 3 compliant font scales.
- **Spacing** (`app_spacing.dart`): Centralized spacing insets & gap tokens (`xs`, `sm`, `md`, `lg`, `xl`).
- **Border Radius** (`app_radius.dart`): Radius tokens (`sm: 8`, `md: 12`, `lg: 16`, `xl: 24`, `pill: 999`).
- **Reusable UI Components**: `AppButton`, `AppTextField`, `AppCard`, `AppLoading`, `AppErrorView`, `AppEmptyView`, `AppScaffold`, `AppShell`.

---

## Development & Code Quality Conventions

1. **Formatting**: Always format code prior to committing:
   ```bash
   dart format .
   ```
2. **Linting**: Maintain zero warnings/errors in static analysis:
   ```bash
   flutter analyze
   ```
3. **Automated Testing**:
   ```bash
   flutter test
   ```
4. **State Management**: Use Riverpod providers (`ref.watch`, `ref.read`) for dependency injection and state observation. Never use global mutable variables.

---

## Core Modules

- **Authentication & RBAC**: Role-based access across Player, Captain, Coach, Academy Owner, Ground Owner, Organizer, Seller, and Admin.
- **Universal Search**: Debounced, categorized backend search across sports, grounds, academies, coaches, matches, tournaments, and marketplace products.
- **Bookings & Tournaments**: Ground slot reservations, academy memberships, coach sessions, live scoring, and tournament management.
- **Wallet & Marketplace**: Server-authoritative wallet ledger, PIN security, Razorpay top-ups, seller fulfillment, and policy-based cancellations.
