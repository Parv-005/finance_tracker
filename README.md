# Finance Tracker

A personal finance management app built with Flutter. Track your income and expenses, set monthly budgets per category, visualize your spending trends, and get notified when you're nearing a budget limit — all stored locally on your device.

---

## What It Does

Finance Tracker helps you stay on top of your money without any account sign-up or cloud sync. Everything is saved locally using `shared_preferences`.

- **Log transactions** — Record income or expenses with a description, amount, category, and date.
- **Dashboard** — See your current balance, total income, total expenses, average spending, and top spending category at a glance.
- **Filter by time** — Quickly switch between All, Today, This Week, and This Month views.
- **Visualize spending** — An expense breakdown pie chart and a monthly income vs. expense trend bar chart help you spot patterns.
- **Budget management** — Set a monthly spending limit per category. The app warns you (via notification) when you cross the threshold.
- **Custom categories** — Add, edit, or delete your own spending categories.
- **Transaction history** — Browse and manage all past transactions.
- **PDF export** — Export your transaction history as a PDF report.
- **Light / Dark / System theme** — Switch themes anytime from the app bar.
- **Daily reminders** — Optional daily notification to remind you to log your expenses (configurable time).
- **Budget warnings** — Push notification when spending in a category nears its monthly limit.
- **Login screen** — Simple username-based local login to personalize the experience.

---

## Screens

| Screen | Description |
|---|---|
| **Login** | Enter a username to get started (stored locally, no password) |
| **Dashboard** | Balance card, analytics summary, charts, and recent transactions |
| **History** | Full scrollable list of all transactions |
| **Categories** | Manage your custom expense/income categories |
| **Budget** | Set and monitor monthly limits per category |
| **Settings** | Toggle daily reminders, set reminder time, toggle budget warnings |

---

## Architecture

```
lib/
├── main.dart                  # App entry, notification init, routing
├── models/
│   ├── transaction.dart       # TransactionModel (id, description, amount, category, isIncome, date)
│   └── budget.dart            # Budget model (id, category, monthlyLimit)
├── core/
│   ├── providers/             # Riverpod providers (auth, theme)
│   ├── repositories/          # Data access layer (transactions, budgets, categories)
│   ├── services/
│   │   ├── notification_service.dart   # Local notifications (daily reminder + budget warnings)
│   │   └── storage_service.dart        # SharedPreferences wrapper
│   ├── theme/                 # Light and dark AppTheme definitions
│   ├── utils/                 # Currency formatter, date utils, analytics calculator
│   └── constants/             # App-wide constants
├── features/
│   ├── auth/                  # Login screen
│   ├── dashboard/             # Main dashboard screen + widgets (balance card, etc.)
│   ├── transactions/          # Transaction form, history screen, providers
│   ├── categories/            # Categories screen + provider
│   └── budget/                # Budget screen, form, provider
└── shared/
    └── widgets/               # Reusable widgets (PieChartWidget, MonthlyTrendChart)
```

**State management:** [Riverpod](https://riverpod.dev/) (`flutter_riverpod`)  
**Persistence:** `shared_preferences` (all data stored on-device, no backend)  
**Charts:** `fl_chart`  
**PDF export:** `pdf` + `path_provider` + `share_plus`  
**Notifications:** `flutter_local_notifications`

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart SDK `^3.9.0`)
- Android, iOS, Linux, macOS, Windows, or Web target

### Run the app

```bash
# Install dependencies
flutter pub get

# Run in debug mode (connect a device or start an emulator first)
flutter run

# Build a release APK
flutter build apk --release
```

---

## Key Dependencies

| Package | Purpose |
|---|---|
| `flutter_riverpod` | State management |
| `shared_preferences` | Local on-device storage |
| `fl_chart` | Pie chart and bar chart visualizations |
| `intl` | Date and number formatting |
| `pdf` | PDF report generation |
| `path_provider` | File system access for PDF export |
| `share_plus` | Native share sheet for sharing PDFs |
| `flutter_local_notifications` | Daily reminders and budget warning push notifications |

---

## Notes

- All data is stored **locally on the device** — no internet connection or account is required.
- Currency is displayed in **Indian Rupees (₹)**.
- The login is username-only and is meant for personalization, not security.
