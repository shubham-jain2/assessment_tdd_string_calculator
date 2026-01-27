# Flutter Boilerplate - Coding Challenge

A production-ready Flutter boilerplate with clean architecture, ready for rapid Android app development.

## Project Structure

```
lib/
├── core/                           # Core utilities and configurations
│   ├── constants/
│   │   ├── api_constants.dart      # API base URL and endpoints
│   │   └── app_constants.dart      # App-wide constants
│   ├── errors/
│   │   ├── exceptions.dart         # Custom exceptions (Server, Cache, Network)
│   │   └── failures.dart           # Failure classes for error handling
│   ├── router/
│   │   └── app_router.dart         # Navigation and routing
│   ├── theme/
│   │   └── app_theme.dart          # App theme, colors, and styling
│   └── utils/
│       └── result.dart             # Result type (Success/Error) for operations
│
├── data/                           # Data layer
│   ├── datasources/
│   │   ├── local/
│   │   │   └── database_helper.dart    # SQLite database operations
│   │   └── remote/
│   │       └── api_client.dart         # HTTP client for API calls
│   ├── models/
│   │   ├── item_model.dart         # Generic item model
│   │   └── user_model.dart         # User model with nested objects
│   └── repositories/
│       └── item_repository.dart    # Repository combining local & remote
│
├── di/                             # Dependency Injection
│   └── injection_container.dart    # GetIt service locator setup
│
├── presentation/                   # UI layer
│   ├── blocs/
│   │   ├── items/
│   │   │   ├── items_bloc.dart     # List BLoC
│   │   │   ├── items_event.dart    # Events
│   │   │   └── items_state.dart    # States
│   │   └── item_detail/
│   │       ├── item_detail_bloc.dart
│   │       ├── item_detail_event.dart
│   │       └── item_detail_state.dart
│   ├── screens/
│   │   ├── items_screen.dart       # List screen with search
│   │   └── item_detail_screen.dart # Detail screen
│   └── widgets/
│       ├── error_widget.dart       # Error & empty state widgets
│       ├── item_card.dart          # Item card component
│       ├── loading_widget.dart     # Loading indicators
│       └── search_bar_widget.dart  # Search bar component
│
└── main.dart                       # App entry point

test/
├── core/utils/
│   └── result_test.dart            # Result type tests
├── data/
│   ├── models/
│   │   └── item_model_test.dart    # Model tests
│   └── repositories/
│       └── item_repository_test.dart   # Repository tests
└── presentation/blocs/
    ├── items_bloc_test.dart        # Items BLoC tests
    └── item_detail_bloc_test.dart  # Detail BLoC tests
```

## Key Features

| Feature | Implementation | Location |
|---------|---------------|----------|
| **API Client** | Generic HTTP client with GET/POST/PUT/DELETE | `lib/data/datasources/remote/api_client.dart` |
| **Local Database** | SQLite with CRUD operations | `lib/data/datasources/local/database_helper.dart` |
| **State Management** | BLoC pattern | `lib/presentation/blocs/` |
| **Dependency Injection** | GetIt service locator | `lib/di/injection_container.dart` |
| **Navigation** | Named routes | `lib/core/router/app_router.dart` |
| **Error Handling** | Result type (Success/Error) | `lib/core/utils/result.dart` |
| **Theme** | Material 3 with custom colors | `lib/core/theme/app_theme.dart` |
| **Unit Tests** | 60+ tests with mocktail | `test/` |

## Dependencies

```yaml
# State Management
flutter_bloc: ^8.1.6
equatable: ^2.0.5

# Dependency Injection
get_it: ^8.0.2

# Network
http: ^1.2.2

# Local Database
sqflite: ^2.3.3+1

# Testing
bloc_test: ^9.1.7
mocktail: ^1.0.4
```

## Quick Start

```bash
# Install dependencies
flutter pub get

# Run tests
flutter test

# Run app
flutter run

# Build APK
flutter build apk
```

## During the Challenge

### 1. Update API Configuration
Edit `lib/core/constants/api_constants.dart`:
```dart
static const String baseUrl = 'https://your-api-url.com';
static const String yourEndpoint = '/endpoint';
```

### 2. Create New Models
Copy and modify `lib/data/models/item_model.dart`:
```dart
factory YourModel.fromJson(Map<String, dynamic> json) {
  return YourModel(
    id: json['id'],
    // map your fields
  );
}
```

### 3. Add Database Tables
Edit `lib/data/datasources/local/database_helper.dart` in `_onCreate`:
```dart
await db.execute('''
  CREATE TABLE your_table (
    id INTEGER PRIMARY KEY,
    // your columns
  )
''');
```

### 4. Create New Screens
Add to `lib/presentation/screens/` and register in `lib/core/router/app_router.dart`

### 5. Add New BLoC
Copy the pattern from `lib/presentation/blocs/items/`

## Architecture Overview

```
┌─────────────────────────────────────────────────────────┐
│                    Presentation                          │
│  ┌─────────┐  ┌─────────┐  ┌─────────────────────────┐  │
│  │ Screens │──│  BLoCs  │──│        Widgets          │  │
│  └─────────┘  └────┬────┘  └─────────────────────────┘  │
└────────────────────┼────────────────────────────────────┘
                     │
┌────────────────────┼────────────────────────────────────┐
│                    │       Data Layer                    │
│  ┌─────────────────┴───────────────────┐                │
│  │            Repositories              │                │
│  └───────────┬─────────────┬───────────┘                │
│              │             │                             │
│  ┌───────────┴───┐  ┌──────┴──────┐                     │
│  │   API Client  │  │  Database   │                     │
│  │   (Remote)    │  │   (Local)   │                     │
│  └───────────────┘  └─────────────┘                     │
└─────────────────────────────────────────────────────────┘
```

## Test Coverage

- **Models**: JSON parsing, database mapping, equality
- **Repositories**: API calls, database operations, error handling
- **BLoCs**: State transitions, event handling, filtering

Run tests: `flutter test`

---