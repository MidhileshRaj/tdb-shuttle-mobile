# TDB Shuttle — pilgrim shuttle-bus seat booking

Flutter app for booking seats on festival shuttle buses between the base camps
and the temple. Each trip has a departure time and a fixed number of seats;
the same seats are also sold at bus-stand counters, so the app treats the
backend as the single source of truth and the network as unreliable.

There is no real backend: a typed in-memory mock API (`lib/api/`) simulates
latency and failures.

## Run

Requirements: Flutter 3.35+ (stable channel), Dart 3.9+, an Android emulator
or device (iOS simulator also works).

```bash
flutter pub get
flutter run
```

## Test and analyse

```bash
flutter analyze      # must report no issues
flutter test         # unit, widget and architecture tests
```

## Using the app

1. **Find a shuttle**: pick a route and one of the next 7 days. The day's
   departures show their time (IST) and seats left; departed and full buses
   are labelled and can't be opened.
2. **Book**: tap a bus, enter name, mobile number and seats (the stepper
   stops at the seats remaining, max 10), then **Book**. The list shows the
   new seat count immediately.

The mock network fails about 1 call in 5 on purpose: use **Try again** or
pull to refresh. On every route and day, the third-from-last bus has exactly
10 seats left and the second-from-last is full.

## Deep links

The app opens links such as `tdbshuttle://trips?route=NLK-PMB&date=2026-12-27`
on the chosen route and date. `route` is a route code (`NLK-PMB`, `PMB-NLK`,
`ERM-PMB`, `CGN-PMB`); `date` is `yyyy-MM-dd` within the next 7 days. A past
or too-distant date opens today, an unknown route keeps the current one, and
the app says why. The share icon in the app bar copies the link for the
current selection.

Use a date within the next 7 days in the commands below.

**Android** (emulator or device, app installed; works whether the app is
closed or running):

```bash
adb shell am start -W -a android.intent.action.VIEW \
  -d "tdbshuttle://trips?route=NLK-PMB\&date=2026-12-27" com.example.tbd_shuttle_mobile
```

The `\&` stops the device shell from treating `&` as "run in background". In
Windows PowerShell, use `-d 'tdbshuttle://trips?route=NLK-PMB\&date=2026-12-27'`.

**iOS simulator:**

```bash
xcrun simctl openurl booted "tdbshuttle://trips?route=NLK-PMB&date=2026-12-27"
```

The selected route and date are saved on the device, so they come back after
the app is closed or killed. System back steps through earlier selections
before leaving the app.

## Pull requests

| Problem | Branch | PR |
| --- | --- | --- |
| P1 — Trip list and booking form | `feature/p1-trip-list` | _link added on merge_ |
| P2 — Deep links and state restoration | `feature/p2-deep-links` | _link added on merge_ |
| P3 — Safe submit | `feature/p3-safe-submit` | _link added on merge_ |
| P4 — My bookings and cancellation | `feature/p4-my-bookings` | _link added on merge_ |
| P5 — Accessibility and Malayalam | `feature/p5-a11y-malayalam` | _link added on merge_ |

## Architecture

Feature-first folders, with Domain-Driven Design layers inside each feature.

```
lib/
├── main.dart                 # BlocObserver + app
├── app/                      # Composition root (AppDependencies), MaterialApp, go_router
├── api/                      # Simulated backend (wire DTOs, MockShuttleApi, seed)
├── core/
│   ├── domain/               # Shared kernel: ids, ServiceDate, IST, Failure, Clock
│   ├── data/                 # guardApiCall: ApiException -> domain Failure
│   └── presentation/         # theme, LoadState, BlocObserver, state views, failure messages
└── features/
    ├── trips/                # Routes & trips catalogue
    │   ├── domain/           # entities, repository port, use cases
    │   ├── data/             # DTO mappers, repository implementation
    │   ├── presentation/     # providers, screens, widgets
    │   └── trips_dependencies.dart   # binds data impl -> domain port
    └── booking/              # Booking, cancellation
        ├── domain/           # value objects (name, phone, seats), entities, use cases
        ├── data/
        ├── presentation/
        └── booking_dependencies.dart # BookingModule
```

Dependency rules (enforced by `test/architecture_test.dart`):

| Layer | May depend on |
| --- | --- |
| `domain` | `dart:*`, `core/domain`, its own feature's domain. No Flutter, no packages. |
| `data` | domain, `api/`. Never presentation or Flutter UI. |
| `presentation` | domain, `<feature>_dependencies.dart`, Flutter, Bloc. Never `data/` or `api/`. |
| `api` | `dart:*` and itself only: it stands in for a remote server. |

Why: business rules (seat limits, cancellability, IST service days, input
validation) live in pure Dart and are unit-tested without Flutter. Replacing
the mock with a real HTTP client means passing a different `ShuttleApi` to
`AppDependencies` (and adapting the data layer); domain and UI are untouched.

### Key choices

| Concern | Choice | Why |
| --- | --- | --- |
| State | Bloc (`flutter_bloc`) | Every flow is driven by sealed events and immutable states (`RoutesBloc`, `TripSearchBloc`, `TripsBloc`, `BookingSubmitBloc`), easy to trace and test with `bloc_test`. `bloc_concurrency` transformers make concurrency explicit: `restartable()` cancels a superseded load. |
| DI | Constructor injection + `RepositoryProvider` | `AppDependencies` builds the graph once; feature modules expose use cases; tests pass a different `ShuttleApi`. |
| Navigation | go_router | Declarative, URL-based: deep links (P2) map directly to routes. |
| Errors | Sealed `Failure` hierarchy | Data layer converts every backend/transport error; UI switches exhaustively. |
| Time | Fixed UTC+05:30 (`Ist`) | India has no DST, so a constant offset is exact without a tz database. |
| Dates | `ServiceDate` value object | A trip's "date" is its IST calendar day, independent of device time zone. |
| Time source | Injected `Clock` | Rules like "departed" are deterministic in tests. |

## Mock API

`MockShuttleApi` (`lib/api/mock_shuttle_api.dart`) implements `ShuttleApi`:

| Function | Purpose |
| --- | --- |
| `getRoutes()` | List routes |
| `getTrips(routeId, date)` | Trips on a route for an IST date, sorted by departure |
| `createBooking(request)` | Book seats (name, phone, seats); decrements remaining seats |
| `getBookings(phone)` | A pilgrim's bookings |
| `cancelBooking(bookingId)` | Cancel and release seats; returns the updated booking |

Behaviour:

- Every call returns a `Future` after a random 200–1500 ms delay.
- Calls fail with `ApiException(network)` at a configurable `failureRate`
  (default 20%). The failure is decided before the request is applied, so a
  failed call never changed server state.
- Server-side validation mirrors the domain: Indian mobile numbers, 1–10
  seats per booking, no booking/cancelling departed trips, no overbooking.
- `MockShuttleApi.reliable()` (zero latency, zero failures) is used in tests
  that are not about unreliability.

Seed data (`lib/api/mock_seed.dart`, deterministic):

- Routes: `NLK-PMB` Nilakkal → Pamba, `PMB-NLK` Pamba → Nilakkal,
  `ERM-PMB` Erumely → Pamba, `CGN-PMB` Chengannur → Pamba.
- Trips from yesterday to 6 days ahead (IST). Today's earlier trips and all of
  yesterday's have departed.
- On every route and day, the 3rd-from-last trip has exactly 10 seats left
  and the 2nd-from-last is full; others are random.
- Demo pilgrim phone `98765 43210` has one past, one upcoming and one
  cancelled booking.

## Assumptions (base setup)

- "Next 7 days" means today plus the following 6 days, in IST. Yesterday is
  also seeded so departed bookings always exist.
- A trip counts as departed from its scheduled departure time onwards.
- One booking may hold at most 10 seats (business cap) and never more than
  the seats remaining.
- Phone numbers are Indian mobiles (10 digits starting 6–9); `+91`, `0`,
  spaces and dashes are accepted and normalised.
- Names allow letters in any script (including Malayalam), spaces and `.'-`.
