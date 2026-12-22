<div align="center">

<img src="assets/images/logo_mark.png" alt="Secondary Sales" width="120" />

# Secondary Sales

**Take secondary orders for outlets — products, packs, trade offers and stock in one flow, online or off.**

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.8+-0175C2?logo=dart&logoColor=white)
![State](https://img.shields.io/badge/state-flutter__bloc-8A2BE2)
![Architecture](https://img.shields.io/badge/architecture-clean-2EA44F)
![Languages](https://img.shields.io/badge/l10n-English%20%7C%20বাংলা-F59E0B)
![Version](https://img.shields.io/badge/version-1.0.0-0057B8)

</div>

---

## ✨ What's inside

| | |
|---|---|
| 🛒 **Secondary order** | Outlet → products → review → confirmed, the same flow as the field app, on the common widgets |
| 📦 **Catalogue** | Products / Selected tabs, search with the common filter sheet (stock, trade offer, MSL), categories that open to their products, − qty + stepper, pack (Pcs / Box / Ctn) |
| 🎁 **Trade offers** | Free goods ("Buy 12 get 1") and % discounts per product, invoice offers on the whole order, "add ৳1,200 more for 3% off"; a tap on the gift opens the offer's details |
| 🧾 **Review & confirm** | Gradient header with the net payable, lines with their offers, Cash / Credit, delivery date, payment summary, note, outlet & team; a confirmed page with the order number |
| 📋 **My orders** | Search, status and date-range filter (common `ListFilterSheet`), grouped order cards, order details with a timeline and cancel |
| 🏠 **Dashboard** | This month's sales against last, orders · outlets · awaiting, "Needs your attention", the last six months as bars |
| 📴 **Offline-first** | An order taken without internet is saved on the phone and goes out by itself when back online |
| 🔐 **Auth** | Splash → sign-in → dashboard, token refresh, offline sign-in, secure token storage |
| 🎨 **Common widgets** | One UI kit for every screen — `smart.dart`: detail hero, line tiles, summary cards, search, filter sheet, buttons, text styles |
| 🗣️ **Localization** | English and Bangla, switchable at runtime |

> **Sample data:** the secondary order screens run on `SecondaryOrderRepositoryMock` (8 outlets, 14
> products, 22 orders) until the API is ready — see [Connecting the API](#-connecting-the-api).

---

## 🚀 Getting started

**Requirements:** Flutter 3.x with Dart **3.8+**, Android Studio or VS Code.

```bash
git clone https://github.com/mithundev153/Secondary-Order-Sales-.git
cd Secondary-Order-Sales-

flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter gen-l10n
dart run flutter_native_splash:create
dart run flutter_launcher_icons

flutter run --dart-define=ENV=development
```

### Environments

The server is picked at build time with `--dart-define=ENV=<name>`:

| `ENV` | Use |
|---|---|
| `production` | Live server |
| `developmentProd` | Development server on the production database |
| `uat` | User acceptance testing |
| `qa` | QA testing |
| `development` | Day-to-day development *(default)* |
| `local` | A server on your own machine |

```bash
flutter build apk --release --dart-define=ENV=production
```

---

## 🛒 The order flow

```
Dashboard / Orders tab
   └─ "Secondary order"
        1. Pick outlet          search by name, code, owner or market; due shown
        2. Products             Products | Selected · search + filter · categories → rows
                                stepper · pack · offer 🎁 · over-stock warning
        3. Review order         net payable · items & offers · Cash / Credit · delivery date
                                payment summary · note · outlet & team · Submit
        4. Order confirmed      number · status · value · dates · Another order
```

**Statuses:** `Saved on phone` (offline) → `Placed` → `Confirmed` → `Delivered`, or `Cancelled`.
A placed (or saved) order can be cancelled from its details page.

**Pricing** lives in one pure class, `SoPricingCalculator` (`domain/pricing/so_pricing.dart`), used by
the cart, the review page and the repository, so the numbers never drift apart:

- free goods: `floor(pieces ÷ buy) × free`
- % discount: once the line reaches its minimum pieces
- invoice offer: the best one reached on (gross − line discounts); the next one is shown as a hint
- net payable rounded to the taka

```bash
flutter test test/features/secondary_order/so_pricing_test.dart
```

---

## 🗂️ Project structure

```
lib/
├── main.dart                 Hive, DI and device info init → runApp
├── app.dart                  Providers, MaterialApp, theme, routes, locale
├── env.dart                  API URL per environment
├── l10n/                     app_en.arb · app_bn.arb
├── core/
│   ├── di/                   service_locator.dart — every registration lives here
│   ├── network/              ApiClient, interceptors, endpoints, environment
│   ├── offline/              Drift database, outbox, sync engine, OfflineFirst, Sync page
│   ├── routes/               AppRoutes (names) · AppPages (pages)
│   ├── theme/                Colors, typography, app theme
│   └── presentation/smart/   The common widgets — one import: smart.dart
└── features/
    ├── auth/                 Splash, sign-in, session
    ├── dashboard/            Main screen: Dashboard · Orders · Profile tabs, drawer
    └── secondary_order/
        ├── data/             SecondaryOrderRepositoryMock (sample data)
        ├── domain/           entities · pricing (SoPricingCalculator) · repository (abstract)
        └── presentation/
            ├── cubit/        OutletsCubit · SoCartCubit · SecondaryOrdersCubit · SecondaryOrderDetailCubit
            ├── pages/        outlet picker · products · review · confirmed · orders · details
            └── widgets/      catalogue rows, stepper, pack, offer sheet, helpers
```

**Data flow:** `Page → Cubit → Repository → DataSource → API`, and back as `Either<Failure, T>` —
`Left` is an error, `Right` is the data.

📖 The full rules are in **[ARCHITECTURE.md](ARCHITECTURE.md)** · offline in **[OFFLINE.md](OFFLINE.md)**.

---

## 🔌 Connecting the API

The pages only know the abstract `SecondaryOrderRepository`. To go live:

1. Write `SecondaryOrderRepositoryImpl` (remote data source + `OfflineFirst` for reads and the outbox for submit).
2. Swap it in `lib/core/di/service_locator.dart`, at the `TODO(api)`:

```dart
sl.registerLazySingleton<SecondaryOrderRepository>(
  () => SecondaryOrderRepositoryImpl(remoteDataSource: sl(), offline: sl()),
);
```

Nothing in the screens changes. The filter keys (`status`, `from_date`, `to_date`) already match what
the API's `allowed_filters` will send.

---

## 🎨 Common widgets

```dart
import 'package:gbserp/core/presentation/smart/smart.dart';
```

| Used for | Widgets |
|---|---|
| App bar, buttons | `PrimaryAppBarWidget` · `PrimaryButtonWidget` · `SecondaryButtonWidget` · `GhostButtonWidget` · `DangerButtonWidget` |
| Search & filter | `SearchFieldWidget` · `SearchFilterButton` · `ListFilterSheet` · `AppFilterChip(Bar)` · `SearchListColumn` |
| Lists | `OrderListCardWidget` · `DashboardSectionCard` · `DashboardSegmentedControl` · `SkeletonList` |
| Detail / review pages | `DetailHeroScaffold` · `DetailHero` · `DetailLineTile` · `DetailPriceStrip` · `DetailPaymentSummaryCard` · `DetailInfoCard` · `DetailContactsCard` · `DetailSubmitFooter` |
| Dialogs | `QtyInputDialog` · `ConfirmActionDialog` · `AppErrorDialog` · `AppSnackBar` |
| Text | `TitleLarge` · `HeadlineMedium` · `LabelBold` · `BodySmall` · `Caption` · `Eyebrow` … |

---

## 🌐 Localization

Strings live in `lib/l10n/app_en.arb` and `lib/l10n/app_bn.arb` (secondary order keys start with `so`).
After adding a key to both:

```bash
flutter gen-l10n
```

Then use it as `AppLocalizations.of(context)!.yourKey`.

---

## 🛠️ Useful commands

| Task | Command |
|---|---|
| Run (development) | `flutter run --dart-define=ENV=development` |
| Release APK | `flutter build apk --release --dart-define=ENV=production` |
| App bundle (Play Store) | `flutter build appbundle --release --dart-define=ENV=production` |
| Regenerate database code | `dart run build_runner build --delete-conflicting-outputs` |
| Regenerate strings | `flutter gen-l10n` |
| Regenerate splash | `dart run flutter_native_splash:create` |
| Regenerate app icon | `dart run flutter_launcher_icons` |
| Analyze | `flutter analyze` |
| Test | `flutter test` |

---

## 🧰 Tech stack

`flutter_bloc` · `get_it` · `dartz` · `equatable` · `dio` · `connectivity_plus` · `drift` · `hive` ·
`flutter_secure_storage` · `shared_preferences` · `intl` · `flutter_svg` · `cached_network_image` ·
`flutter_native_splash` · `flutter_launcher_icons` · `bloc_test` · `mocktail`

Fonts: **Plus Jakarta Sans** (English) and **Noto Sans Bengali** (Bangla), both under the SIL Open Font License.

---

<div align="center">

**Secondary Sales · v1.0.0** — made with 💙 by **Mithun**

</div>
