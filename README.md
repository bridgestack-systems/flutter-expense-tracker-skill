# Expense Tracker

A production-ready Flutter expense tracker app with analytics, local SQLite persistence, and Material Design 3.

## Features

- **Add / Edit / Delete** expenses with amount, category, date, and description
- **6 Categories**: Food, Transportation, Shopping, Entertainment, Bills, Other — each with a unique icon and color
- **Pie chart** (fl_chart) showing spending breakdown per category with touch interaction
- **Monthly overview** with navigation arrows to browse previous months
- **Monthly history bar chart** showing the last 6 months of spending
- **Swipe-to-delete** with confirmation dialog on the home list
- **SQLite persistence** via sqflite — data survives app restarts
- **Provider state management** — reactive UI with zero boilerplate
- **Material Design 3** with dynamic color, light and dark themes
- **Form validation** on all inputs

## Screenshot Description

```
┌─────────────────────────────┐
│  ← March 2024 →             │  ← gradient header
│     Total Spent             │
│      $1,248.50              │
├─────────────────────────────┤
│ 8 expenses    Swipe to del  │
│ ┌─────────────────────────┐ │
│ │ 🍕 Dinner out   $45.00  │ │  ← ExpenseCard
│ │  Food · Mar 14          │ │
│ └─────────────────────────┘ │
│  ...                        │
│ ┌─────────────────────────┐ │
│ │ + Add Expense           │ │  ← FAB
│ └─────────────────────────┘ │
├──────────┬──────────────────┤
│  Home    │  Analytics       │  ← Bottom NavigationBar
└──────────┴──────────────────┘

Analytics tab:
┌─────────────────────────────┐
│   Spending by Category      │
│    [Interactive Pie Chart]  │
│                             │
│  Food ████████  $540  43%   │
│  Bills ████     $280  22%   │
│  ...                        │
│                             │
│   Monthly History           │
│  Jan ████████  $980         │
│  Feb ██████    $740         │
│  Mar ████████  $1248        │
└─────────────────────────────┘
```

## Setup

### Prerequisites

- Flutter SDK ≥ 3.0 ([install guide](https://docs.flutter.dev/get-started/install))
- Dart SDK ≥ 3.0 (bundled with Flutter)

### Quick Start

```bash
# 1. Create a new Flutter project
flutter create expense_tracker
cd expense_tracker

# 2. Replace lib/ with this project's lib/ directory
# (copy all files from lib/ into the new project's lib/)

# 3. Replace pubspec.yaml with this project's pubspec.yaml

# 4. Get dependencies
flutter pub get

# 5. Run the app
flutter run
```

### Dependencies

| Package | Version | Purpose |
|---------|---------|---------|
| `provider` | ^6.1.2 | State management |
| `sqflite` | ^2.3.3+1 | SQLite local database |
| `path` | ^1.9.0 | File path utilities for DB |
| `fl_chart` | ^0.69.0 | Pie chart & bar chart |
| `intl` | ^0.19.0 | Date formatting |

## Architecture

```
lib/
├── main.dart                    # App entry, theme, bottom nav shell
├── models/
│   └── expense.dart             # Expense data class + ExpenseCategory enum
├── providers/
│   └── expense_provider.dart    # ChangeNotifier: all business logic
├── database/
│   └── database_helper.dart     # Singleton SQLite helper (CRUD)
├── screens/
│   ├── home_screen.dart         # Monthly list with SliverAppBar
│   ├── add_expense_screen.dart  # Add/edit form wrapper
│   └── analytics_screen.dart   # Pie chart + category breakdown
└── widgets/
    ├── expense_card.dart        # Dismissible swipe-to-delete card
    ├── category_pie_chart.dart  # fl_chart PieChart with legend
    └── expense_form.dart        # Validated form: amount/category/date/desc
```

## Testing

```bash
# Run unit tests (no device required)
flutter test

# Run all tests with coverage
flutter test --coverage
```

### Test Coverage

- `Expense.toMap` / `fromMap` roundtrip
- `Expense.copyWith` field overrides
- `ExpenseCategoryExtension.fromString` with unknown value
- All categories have non-empty labels, icons, and colors
- `ExpenseProvider` initial state assertions

## Building for Production

```bash
# Android APK
flutter build apk --release

# iOS (requires macOS + Xcode)
flutter build ios --release

# Web
flutter build web --release
```

## Platform Notes

- **Android**: SQLite is supported natively via `sqflite`
- **iOS**: Same — `sqflite` uses the native SQLite bundled with iOS
- **Web**: `sqflite` does not support Web. For web, replace `DatabaseHelper` with `shared_preferences` or IndexedDB via `idb_shim`
- **Desktop** (Windows/macOS/Linux): Use `sqflite_common_ffi` instead of `sqflite`

## License

MIT
