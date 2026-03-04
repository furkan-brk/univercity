# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**UniApp** is a university-focused social media platform. It consists of:
- **Frontend**: Flutter mobile app (located in `frontend/`)
- **Backend**: Go microservices architecture (located in `backend/`)
- **Infrastructure**: Docker Compose setup with PostgreSQL, MongoDB, Redis, and MinIO

The app enables users from different universities to connect, share posts, participate in events, and join clubs via email-verified university accounts.

## Architecture

### Frontend (Flutter/Dart)
**Location**: `frontend/lib/`

**Structure** (feature-first):
- `main.dart` - App entry point with GetX setup and routing
- `nav.dart` - Navigation and bottom tab bar setup
- `routes/` - Route definitions
  - `app_routes.dart` - Route name constants
  - `app_pages.dart` - GetX page/route definitions
- `core/` - Core utilities and infrastructure
  - `api/` - HTTP client and API layer (uses Dio)
  - `auth/` - Token management and auth utilities (`auth_manager.dart`)
  - `cache/` - Local caching with Hive (key-value storage)
  - `di/` - Dependency injection (`initial_binding.dart`)
- `features/` - Feature modules, each containing screens/controllers/services/models/widgets
  - `auth/` - Authentication (OTP, university linking)
    - `bindings/auth_binding.dart`
    - `controllers/auth_controller.dart`
    - `screens/` - welcome, email_auth, otp, university_link screens
    - `services/auth_service.dart`
  - `feed/` - Home feed (posts, stories)
  - `explore/` - Explore/search
  - `create/` - Content creation
  - `profile/` - User profiles
  - `chat/` - Messaging (Sprint 4)
  - `blog/` - Blog posts
  - `story/` - Stories
  - `activity/` - Notifications
  - `comments/` - Post comments
  - `settings/` - App settings
- `shared/` - Cross-feature shared code
  - `models/user_model.dart` - AppUser and University models
  - `widgets/hamburger_menu.dart` - Side drawer widget

**Key Libraries**:
- **get** - State management and routing using GetX pattern
- **hive** - Local persistent storage (secure token storage)
- **dio** - HTTP networking
- **flutter_secure_storage** - Secure credential storage

### Backend (Go)
**Location**: `backend/`

**Microservices**:
1. **Auth Service** (`services/auth/`)
   - Handles OTP generation and verification
   - Manages university email linking
   - Token generation
   - Endpoint: `:8001`
   - Uses PostgreSQL, Redis

2. **User Service** (`services/user/`)
   - User profile management
   - Endpoint: `:8002`
   - Uses PostgreSQL

3. **Gateway** (`gateway/`)
   - API Gateway/Router
   - Routes requests to appropriate microservices
   - Endpoint: `:8000`

**Architecture Pattern**: Microservices with clean layering
- `cmd/main.go` - Service entry point
- `internal/`
  - `domain/` - Business logic and entities
  - `handler/` - HTTP request handlers
  - `repository/` - Data access layer

**Framework**: Fiber (Go web framework) with middleware for CORS and logging

**Shared Packages** (`backend/pkg/`):
- `db/` - Database utilities
- `jwt/` - JWT token handling
- `middleware/` - Shared middleware

### Infrastructure
**Database**:
- **PostgreSQL** (port 5432) - Primary relational database
  - Credentials: `univercity:univercity`
  - Database: `univercity`
- **MongoDB** (port 27017) - Document storage for flexible schemas
- **Redis** (port 6379) - Caching and session management
  - Password: `univercity`
- **MinIO** (ports 9000/9001) - S3-compatible file storage

**Orchestration**: Docker Compose (`docker-compose.yml` in root directory)

## API Layer

**Base URL**: `http://10.0.2.2:8000/api/v1` (Android emulator) or `http://localhost:8000/api/v1` (iOS simulator)

**Authentication**: Bearer token in Authorization header, automatically injected via Dio interceptor

**Key Endpoints** (via Gateway):
- `/auth/send-otp` - POST - Request OTP
- `/auth/verify-otp` - POST - Verify OTP code
- `/auth/link-university` - POST - Link university email
- `/auth/refresh` - POST - Refresh access token

**Token Management**:
- Access token stored in secure storage under key `access_token`
- Refresh token stored under key `refresh_token`
- Auto-refresh on 401 response via Dio interceptor
- Tokens managed by `AuthManager` in `lib/core/auth/`

## Key Development Commands

### Frontend (Flutter)

```bash
cd frontend

# Get dependencies
flutter pub get

# Run lint analysis
flutter analyze

# Run the app on connected device/emulator
flutter run

# Run tests
flutter test

# Build APK (Android)
flutter build apk

# Build IPA (iOS)
flutter build ios

# Generate code from Hive models (after modifying models)
flutter pub run build_runner build
```

### Backend (Go)

```bash
cd backend

# Build all services
go build -o auth ./services/auth/cmd/main.go
go build -o user ./services/user/cmd/main.go
go build -o gateway ./gateway/cmd/main.go

# Run tests
go test ./...

# Run a specific service
go run ./services/auth/cmd/main.go

# Download dependencies
go mod download
go mod tidy
```

### Infrastructure

```bash
# From root directory

# Start all services (databases + microservices)
docker-compose up -d

# Stop all services
docker-compose down

# View logs
docker-compose logs -f [service-name]

# Access services:
# - PostgreSQL: localhost:5432
# - MongoDB: localhost:27017
# - Redis: localhost:6379
# - MinIO UI: localhost:9001 (credentials: univercity/univercity123)
# - Auth Service: localhost:8001
# - User Service: localhost:8002
# - Gateway: localhost:8000
```

## Dependency Injection & Service Setup

**InitialBinding** (`core/di/initial_binding.dart`):
- `ApiClient` - HTTP client with Dio + interceptors
- `AuthManager` - Token/session management
- `AuthService` - Authentication business logic
- `AuthController` - Auth state management

**AuthBinding** (`features/auth/bindings/auth_binding.dart`):
- Additional auth-specific dependencies for auth screens

To add a new service:
1. Create service class in `lib/features/{feature}/services/`
2. Create corresponding GetX controller in `lib/features/{feature}/controllers/`
3. Register in appropriate binding: `Get.lazyPut<MyService>(() => MyService(Get.find<Dependency>()), fenix: true)`
4. Access via: `Get.find<MyService>()`

## Code Style & Conventions

### Flutter/Dart
- **Linting**: Enforced via `analysis_options.yaml` with focus on critical issues
- **Naming**: camelCase for variables/methods, PascalCase for classes and enums
- **State Management**: Follow the GetX pattern with Controllers
  - Create GetX Controllers for each feature in `lib/app/controllers/`
  - Use `.obs` reactive variables for observable state
  - Use `Rxn<T>` for nullable observable types
  - Use `Obx(() => ...)` in widgets to react to observable changes
  - Use `ever()` to listen to observable changes across app lifecycle
- **Routing**: Use GetX navigation with `Get.toNamed()`, `Get.offAllNamed()`, `Get.back()`
- **Async**: Always await futures, avoid `unawaited_futures`
- **API Calls**: Use `ApiClient` via `Get.find<ApiClient>()`, handle responses in services/controllers
- **Storage**: Use Hive for local data (initialized in main.dart), `FlutterSecureStorage` for tokens

### Go
- **Naming**: camelCase for functions/variables, PascalCase for types/interfaces
- **Error Handling**: Check errors explicitly, don't suppress them
- **Package Structure**: Follow standard Go project layout (cmd/, internal/, pkg/)
- **Middleware**: Register middleware before routes to ensure proper execution order

## Authentication Flow

1. **User enters email** → Sends to auth service via `AuthController.sendOtp()`
2. **OTP generation** → Sent to email (simulated/real depending on config)
3. **OTP verification** → User enters OTP code, verified via `AuthController.verifyOtp()`
4. **University linking** → User verifies university email domain via `AuthController.linkUniversityEmail()`
5. **Token generation** → JWT token returned and stored locally by `AuthManager`
6. **Session persistence** → Token cached in Hive for app restarts, checked on app start via `AuthController.checkSession()`

See `frontend/lib/app/controllers/auth/` for GetX controller state management and `backend/services/auth/` for backend implementation.

## Testing

- **Flutter**: Place tests in `test/` directory, run with `flutter test`
- **Go**: Place tests alongside implementation with `_test.go` suffix, run with `go test ./...`

## Important Notes

### EmulatorSpecific URLs
- **Android Emulator**: Use `10.0.2.2` (host machine gateway), not `localhost`
- **iOS Simulator**: Can use `localhost`
- **Physical Device**: Must use machine's actual IP on network
- Change in `lib/core/api/api_client.dart` _baseUrl constant

### Port Mappings Summary
| Service | Port | Purpose |
|---------|------|---------|
| PostgreSQL | 5432 | Main relational DB |
| MongoDB | 27017 | Document storage |
| Redis | 6379 | Cache/sessions |
| MinIO | 9000/9001 | File storage & UI |
| Auth Service | 8001 | OTP, token generation |
| User Service | 8002 | User profiles |
| Gateway | 8000 | API aggregation |

## Common Issues & Solutions

### Flutter Build Errors
- Clean build: `flutter clean && flutter pub get`
- Dependency conflicts: Run `flutter pub upgrade` or check `pubspec.lock`
- Build runner issues: `flutter pub run build_runner build --delete-conflicting-outputs`

### API Connection Issues
- Verify backend is running: `docker-compose ps` or `docker-compose logs`
- Check if using correct base URL for device/emulator (Android vs iOS)
- Ensure token is being stored/retrieved from secure storage
- Check Firebase/Auth service logs: `docker-compose logs auth-service`

### Backend Service Connection
- Ensure Docker services are healthy: `docker-compose ps`
- Check environment variables in `docker-compose.yml`
- Verify JWT_SECRET is set (defaults to insecure value in dev)
- Test connectivity: `curl http://localhost:8000/health` or `curl http://localhost:8001/health`

### Hive Generation Issues
- Run: `flutter pub run build_runner build --delete-conflicting-outputs`
- Make sure models extend `HiveObject` and have `@HiveType()` annotation
- Delete `.dart_tool/` and try again if persistent

### Token & Auth Issues
- 401 errors usually mean token expired → check refresh token logic
- Clear secure storage if stuck: Reinstall app or use Flutter DevTools storage panel
- JWT_SECRET mismatch between services causes verification failures

## Recent Features
- Authentication with email verification
- University email linking
- User profile management
- Post creation and feed display
- Comments and interactions

## Project Structure Notes
- **Root Directory**: Contains `docker-compose.yml`, `CLAUDE.md`, `settings.json`, `README.md`
- **Frontend Config**: `frontend/pubspec.yaml` specifies all Flutter dependencies
- **Backend Config**:
  - `backend/go.work` manages Go module dependencies
  - `backend/migrations/` contains database migrations (loaded into PostgreSQL on startup)
- **Project Structure**:
  - `frontend/` - Flutter mobile app with GetX architecture
  - `backend/` - Go microservices (auth, user, gateway)
  - Root-level `docker-compose.yml` - Infrastructure orchestration
- **GetX Architecture** (Frontend, feature-first):
  - `frontend/lib/core/di/initial_binding.dart` - Dependency injection
  - `frontend/lib/features/{feature}/controllers/` - State management per feature
  - `frontend/lib/routes/` - Route definitions
  - `frontend/lib/features/{feature}/` - Feature-scoped screens/services/models/widgets
  - `frontend/lib/shared/` - Cross-feature models and widgets
- **Authentication**: Email OTP flow with optional university email verification
- **Firestore rules**: `firestore.rules` (for optional Firebase integration)
