# gbs_starter — kivabe project ta cholbe

Boro project e shobai jeno ek niyome code likhe, tai ekhane niyom gula.

## 1. Layer (protita feature e eki)

```
lib/features/<feature>/
├── data/
│   ├── datasources/   API call — BaseRemoteDataSource extend kore (get/post/put/patch/delete/getPaged)
│   ├── models/        JSON → Dart (fromJson), entity extend kore
│   └── repositories/  domain repository er impl — protita method guard(() => ...) diye
├── domain/
│   ├── entities/      shuddho Dart class (Equatable), Flutter/Dio import nai
│   ├── repositories/  abstract — ki ki kora jay
│   └── usecases/      ekta kaj = ekta usecase (call() method)
└── presentation/
    ├── bloc/ ba cubit/  state management (list hole PagedCubit<T>)
    ├── pages/           full screen
    └── widgets/         page er tukra
```

Data er path: **Page → Bloc/Cubit → UseCase → Repository → DataSource → API**.
Ulta dike ashe `Either<Failure, T>`: `Left` = error, `Right` = data.

## 2. Notun feature: generator diye

```bash
dart run tool/new_feature.dart order
dart run tool/new_feature.dart category --plural categories --path /api/v1/product-categories
```

Ekbar e 8 ta file banay (entity → page porjonto), ar nijei add kore:
`ApiEndpoints` e endpoint, `AppRoutes` + `AppPages` e route, `service_locator.dart` e DI.
Tarpor shudhu entity/model e API er field gula boshao ar tile ta sajao.

Generator `// @generator:` comment gula khuje oikhane line boshay — oi comment gula muchbe na.

## 3. Base class (core/base)

| Class | Kaj |
|---|---|
| `BaseRemoteDataSource` | Request pathay, `{success, data, error, meta}` khule typed data dey, error hole thik exception throw kore (Network / Server / DeviceOtp) |
| `guard(() => ...)` | Repository te try/catch er bodole — exception ke `Failure` banay |
| `Paged<T>` | Ek page er item + aro page ache kina |
| `PagedCubit<T>` | List er first load, refresh, infinite scroll, error — feature e shudhu `fetch(page)` likhte hoy |

## 4. UI (core/presentation/smart)

`import 'package:gbs_starter/core/presentation/smart/smart.dart';`

- Button: `SmartButton.primary/secondary/outline/ghost/danger` (async onPressed = auto spinner)
- Field: `SmartTextField` (Form validator, password eye, clear, error shake)
- Card/list: `SmartCard`, `SmartListTile`, `SmartStatusChip`, `SmartIconBadge`
- Page: `SmartAppBar`, `SmartPagedListView`, `SmartEmptyState`, `SmartErrorState`, `SmartSkeletonList`
- Feedback: `SmartDialog.confirm/alert/loading`, `SmartToast.success/error/warning/info`

Drawer → Developer → **Smart UI kit** e shob live dekha jay.

Niyom:
- Rong `AppColors` theke, space `UISpace`, radius `UIRadius` — hardcode `Color(0xFF...)` ba `16.0` na.
- Lekha `Theme.of(context).textTheme` theke; font theme thik kore (Plus Jakarta Sans / Noto Sans Bengali).
- User dekhbe emon shob lekha `lib/l10n/app_en.arb` + `app_bn.arb` e, tarpor `flutter gen-l10n`.
- Error dekhate `ErrorText.ofFailure(l, failure)` — network token gula manush er bhashay hoy.

## 5. Session

- Token secure storage e, user Hive e. `RequestInterceptor` token expire er age nijei refresh kore.
- Server session bondho korle `SessionExpiryHandler` sign-in e niye jay ar `AuthBloc` e
  `AuthSessionExpired` jay — login page e "session shesh" toast ashe.
- Logout: `context.read<AuthBloc>().add(const LogoutRequested())`.

## 6. Environment

`flutter run --dart-define=ENV=development` (production, uat, qa, development, local).
URL `lib/env.dart` e, ba `--dart-define=API_URL_DEV=http://...` diye override.

## 7. Test

```bash
flutter test
```
`test/core` (guard, PagedCubit), `test/features/auth` (AuthBloc — bloc_test + mocktail, model).
Notun bloc/cubit likhle tar test o likho.
