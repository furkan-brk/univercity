# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**UniApp** is a university-focused social media platform. It consists of:
- **Frontend**: Flutter mobile app (located in `UniApp/`)
- **Backend**: Go microservices architecture (located in `UniApp/backend/`)
- **Infrastructure**: Docker Compose setup with PostgreSQL, MongoDB, Redis, and MinIO

The app enables users from different universities to connect, share posts, participate in events, and join clubs via email-verified university accounts.

## Architecture

### Frontend (Flutter/Dart)
**Location**: `UniApp/lib/`

**Structure**:
- `main.dart` - App entry point with BLoC setup and routing
- `core/` - Core utilities and infrastructure
  - `di/` - Dependency injection (service locator setup)
  - `api/` - HTTP client and API layer (uses Dio)
  - `auth/` - Token management and auth utilities
  - `cache/` - Local caching with Hive (key-value storage)
- `cubits/` - BLoC state management (auth, feed, profile)
- `models/` - Data models and entities
- `screens/` - UI screens organized by feature (Authenticate, blog, Chat, Clubs, Events, Comments, Create, etc.)
- `widgets/` - Reusable UI components
- `nav.dart` - Navigation and bottom tab bar setup

**Key Libraries**:
- **flutter_bloc** - State management using Cubit pattern
- **hive** - Local persistent storage (secure token storage)
- **dio** - HTTP networking
- **flutter_secure_storage** - Secure credential storage
- **get_it** - Service locator for dependency injection

### Backend (Go)
**Location**: `UniApp/backend/`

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

**Orchestration**: Docker Compose (`docker-compose.yml`)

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
cd UniApp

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
cd UniApp/backend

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
cd UniApp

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

**Location**: `lib/core/di/service_locator.dart`

Configured with GetIt service locator. Services registered as singletons:
- `ApiClient` - HTTP client with Dio + interceptors
- `AuthManager` - Token/session management
- `AuthService` - Authentication business logic

To add a new service:
1. Create service class in `lib/services/`
2. Register in `setupServiceLocator()`: `sl.registerLazySingleton<MyService>(() => MyService(sl<Dependency>()))`
3. Access via: `sl<MyService>()`

## Code Style & Conventions

### Flutter/Dart
- **Linting**: Enforced via `analysis_options.yaml` with focus on critical issues
- **Naming**: camelCase for variables/methods, PascalCase for classes and enums
- **Structure**: Follow the BLoC pattern for state management
  - Create Cubit classes for each feature's state
  - Use Equatable for state comparison
  - Always emit new state objects rather than modifying existing ones
- **Async**: Always await futures, avoid `unawaited_futures`
- **API Calls**: Use `ApiClient` from service locator, handle responses in services/cubits
- **Storage**: Use Hive for local data (initialized in main.dart), `FlutterSecureStorage` for tokens

### Go
- **Naming**: camelCase for functions/variables, PascalCase for types/interfaces
- **Error Handling**: Check errors explicitly, don't suppress them
- **Package Structure**: Follow standard Go project layout (cmd/, internal/, pkg/)
- **Middleware**: Register middleware before routes to ensure proper execution order

## Authentication Flow

1. **User enters email** → Sends to auth service
2. **OTP generation** → Sent to email (simulated/real depending on config)
3. **OTP verification** → User enters OTP code
4. **University linking** → User verifies university email domain
5. **Token generation** → JWT token returned and stored locally
6. **Session persistence** → Token cached in Hive for app restarts

See `lib/cubits/auth/` for Cubit state management and `UniApp/backend/services/auth/` for backend implementation.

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
- Configuration: `settings.json` in root (experimental agent configuration)
- Flutter config: `pubspec.yaml` specifies all dependencies
- Go workspace: `backend/go.work` manages Go module dependencies
- Database migrations: `backend/migrations/` (loaded into PostgreSQL on startup)
- Firestore rules: `firestore.rules` (for optional Firebase integration)
