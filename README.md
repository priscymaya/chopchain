# ChopChain 🌾

ChopChain is a secure, local-first agribusiness supply-chain logistics and B2B procurement settlement ledger application. Built with Flutter, it enables seamless coordination between agricultural suppliers, local vendor chop bars, and logistics drivers, backed by a robust SQLite (Drift) database for localized bookkeeping and Momo transactions.

---

## 🏗️ Architecture & Project Structure

The project adheres to Clean Architecture principles, separating features, state management, and core services into logical folders for maximum scalability and maintainability:

```text
lib/
├── core/
│   ├── services/
│   │   └── storage_service.dart      # Local SQLite database (Drift schema & tables)
│   ├── theme/
│   │   ├── app_theme.dart            # Premium light & dark theme custom definitions
│   │   └── theme_cubit.dart          # Cubit controlling dynamic theme modes
│   └── widgets/
│       └── app_header.dart           # Unified AppHeader widget (consistent typography)
│
└── features/
    ├── auth/
    │   ├── presentation/
    │   │   ├── controller/           # AuthBloc & session events
    │   │   └── screens/
    │   │       ├── splash_screen.dart
    │   │       ├── onboarding_slides_screen.dart
    │   │       └── onboarding_screen.dart  # Form validations & login/register toggling
    │
    ├── home/
    │   └── presentation/
    │       └── screens/
    │           ├── chopchain_home_screen.dart   # Main Hub tab controller & Settings Hub
    │           ├── chopbar_marketplace_screen.dart # Vendor Mode catalog & checkout
    │           ├── supplier_stock_screen.dart    # Supplier stock batch inventory controls
    │           └── driver_terminal_screen.dart   # Driver runs dispatcher terminal
    │
    └── dashboard/
        └── presentation/
            └── screens/
                ├── deliveries_screen.dart     # Tabbed delivery logs (Pending, Ongoing, Completed)
                └── financial_ledger_screen.dart   # MTN MoMo bookkeeping summary ledger
```

---

## 🎨 Design System & Theming

ChopChain features a dynamic, state-of-the-art visual style optimized for mobile ecosystems:

* **Locked Authentication Branding**: The Splash screen, Onboarding Slides, and Welcome/Registration views are locked to static, high-contrast Light Mode colors (`#1A365D` navy, `#F8FAFC` background) to preserve initial brand aesthetics.
* **Premium Dark Theme**: Once authenticated, the workspace screens dynamically adjust to deep slate dark mode (`#0F172A` background, `#1E293B` surfaces, `#334155` border lines, and `#60A5FA` high-contrast secondary blue).
* **Unified Headers**: The shared `AppHeader` widget standardizes title sizes (`fontSize: 20`, bold, `letterSpacing: -0.5`) across all primary hubs.
* **Momo Wallet Card**: A theme-adaptive summary container matching the settings profile card:
  * **Dark Mode**: Sleek dark slate-grey gradient.
  * **Light Mode**: Vibrant navy-to-blue gradient.
  * Enclosed in the branded yellow MoMo Pay outline (`#FFFFCC00`).

---

## ⚙️ Core Technical Features

1. **Persistent Onboarding**: The intro sequence runs once per device install, saving onboarding completion states to the local database to skip slides on subsequent runs.
2. **Local Session escrows**: Supports multi-profile registrations. A secure active session key is saved to `AppSettings` to auto-restore active accounts upon launch.
3. **Momo Bookkeeping Ledger**: Auto-compiles verified financial receipts based on completed runs (revenue for suppliers, payouts for drivers, and expenses for chop bar vendors).

---

## 🛠️ Getting Started

### Prerequisites

* Flutter SDK (`>= 3.0.0`)
* Dart SDK

### Installation & Run

1. Clone the project repository and open it in your workspace directory.
2. Retrieve the required package dependencies:
   ```bash
   flutter pub get
   ```
3. Run the generator to compile generated Drift local database parts:
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```
4. Build and run the project locally on your emulator or connected test device:
   ```bash
   flutter run
   ```

### Running Widget & Unit Tests

To verify that the widget layouts, authentication Blocs, and database operations execute successfully, run:
```bash
flutter test
```
