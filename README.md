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

The bottom bar has three tabs; each keeps its place when you switch, and
system back on another tab returns to **Find a bus**.

1. **Find a bus**: pick a route and one of the next 7 days. The day's
   departures show their time (IST) and seats left; departed and full buses
   are labelled and can't be opened.
2. **Book**: tap a bus, enter name, mobile number and seats (the stepper
   stops at the seats remaining, max 10), then **Book**. The list shows the
   new seat count immediately. The form opens full screen, above the bar.
3. **My bookings**: enter the mobile number you booked with (no account) to
   see your bookings, upcoming and past, and cancel the ones that haven't
   left (see [My bookings and cancellation](#my-bookings-and-cancellation)).
   Try the demo number `98765 43210`.
4. **Settings**: theme (System, Light or Dark), the mobile number kept on
   this phone, the permissions the app uses (none), a shortcut to the
   phone's settings for the app, and the version and open-source licences.

The mock network is unreliable on purpose: about 1 request in 5 is lost on
the way to the server, and 1 response in 10 is lost on the way back after
the server already acted. Use **Try again** or pull to refresh. A booking
that fails can always be retried: it is never booked twice (see
[Safe booking](#safe-booking)). On every route and day, the third-from-last
bus has exactly 10 seats left and the second-from-last is full.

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
    ├── booking/              # Booking, my bookings, cancellation, saved number
    │   ├── domain/           # value objects (name, phone, seats), entities, use cases
    │   ├── data/
    │   ├── presentation/
    │   └── booking_dependencies.dart # BookingModule
    └── settings/             # Theme, app info, phone settings shortcut
        ├── domain/           # ThemePreference, AppInfo, ports, use cases
        ├── data/             # shared_preferences store, package_info source
        ├── presentation/
        └── settings_dependencies.dart # SettingsModule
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
| State | Bloc (`flutter_bloc`) | Every flow is driven by sealed events and immutable states (`RoutesBloc`, `TripSearchBloc`, `TripsBloc`, `BookingSubmitBloc`, `MyBookingsBloc`, `SavedPhoneBloc`, `SettingsBloc`), easy to trace and test with `bloc_test`. `bloc_concurrency` transformers make concurrency explicit: `restartable()` cancels a superseded load, `droppable()` ignores a second booking submit while one is in flight. |
| DI | Constructor injection + `RepositoryProvider` | `AppDependencies` builds the graph once; feature modules expose use cases; tests pass a different `ShuttleApi`. |
| Navigation | go_router, `StatefulShellRoute` | Declarative, URL-based: deep links (P2) map directly to routes. One navigator per tab keeps each tab's state; the booking form sits above the shell. |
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
| `createBooking(request)` | Book seats (idempotency key, name, phone, seats); decrements remaining seats |
| `getBookings(phone)` | A pilgrim's bookings |
| `cancelBooking(bookingId)` | Cancel and release seats; returns the updated booking. A second cancel answers `alreadyCancelled` and changes nothing |

Behaviour:

- Every call returns a `Future` after a random 200–1500 ms delay, half on
  the way to the server and half on the way back.
- Two kinds of network failure, both reported as `ApiException(network)`:
  - `failureRate` (default 20%): the request is lost before the server sees
    it, so nothing changed;
  - `responseLossRate` (default 10%): the server applied the request, but
    the response is lost. The client can't tell this apart from the first
    kind, which is why bookings carry an idempotency key.
- `createBooking` is idempotent (see [Safe booking](#safe-booking)).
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

## Safe booking

A booking is never made twice, whether by a double tap, a slow request, or a
retry after the response was lost.

**The mock API change.** `BookingRequestDto` has a required
`idempotencyKey` (the `Idempotency-Key` header of a real HTTP API):

| Request | Server answer |
| --- | --- |
| New key | Books normally, and stores the key with the booking in the same atomic step |
| Same key, same details | Returns the booking made the first time; takes no more seats |
| Same key, different details | `idempotencyConflict`, with the existing booking's id and seats |
| Rejected request (seats gone, bus left, invalid) | Stores nothing, so the key can still be used |

**The app.**

1. `BookingSubmitBloc` uses `droppable()`: while one booking is in flight,
   further submits are dropped, and the button shows a spinner.
2. Back waits until the booking is answered, so the pilgrim always sees the
   outcome.
3. `CreateBooking` generates a random UUID key per booking attempt and keeps
   it until the outcome is known:
   - booked, or rejected by the server: the key is dropped;
   - no answer (network error, 15 s timeout, unreadable response): the key
     is kept, and the next attempt for that bus re-sends it. If the first
     attempt reached the server, the retry returns that booking. If the
     pilgrim changed the details meanwhile, the app shows the booking already
     made instead of booking again.
4. The form keeps its values after any failure.

The key lives for the app session. An attempt that was never answered before
the app was killed is not remembered: persisting pending keys would cover
that, and is left out of scope.

## My bookings and cancellation

There is no login, so bookings are found by the mobile number they were made
with, as at a counter. All dates and times are shown in IST, whatever the
phone's time zone.

- Each booking shows its route, date, departure time (IST), seats,
  passenger, booking ID and status: **Confirmed**, **Cancelling**,
  **Cancelled** or **Departed**. Upcoming bookings come first; past ones
  follow, most recent first.
- **Cancel** asks for confirmation, then shows the booking as cancelled at
  once (optimistic), before the server answers:
  - confirmed by the server: it stays cancelled, and the released seats
    show on the bus list;
  - refused or unreachable: it goes back to **Confirmed**, and a message
    says why, with **Retry** when trying again can help.
- Cancelling is safe to retry: if a cancel reached the server but its
  answer was lost, the retry gets "already cancelled", which the app treats
  as success rather than an error.
- A departed booking has no cancel button and says why: "Can't be
  cancelled: this bus left at 8:00 AM IST." The app checks this itself, and
  the server checks it again.
- A booking made in the app appears in the list without a reload; pull down
  to refresh.

The mobile number is remembered on this phone (with a switch in Settings to
turn that off, which forgets it), so the booking form and My bookings start
with it.

## Settings and privacy

- **Language**: Phone's language, English or മലയാളം, remembered on the
  phone (see below).
- **Theme**: System, Light or Dark, remembered on the phone.
- **Permissions**: none. The release build declares no Android permissions
  (the debug build has `INTERNET` for Flutter tooling only), so Settings
  lists location, camera, contacts and notifications as not used, with a
  shortcut to the phone's settings for the app (a small platform channel on
  Android and iOS).
- **Data on the phone**: the last route and date, the language, the theme
  and, if allowed, the mobile number. Nothing else is stored, and there is no account.

## Malayalam and English

All text is translated with Flutter localisation (`flutter_localizations`
and `gen-l10n`). The English strings are the template.

- Strings live in `lib/core/presentation/l10n/app_en.arb` and `app_ml.arb`.
  The generated `AppLocalizations` is committed under `l10n/generated/`.
  After editing an ARB file, run `flutter gen-l10n` (or `flutter pub get`).
  Widgets read strings with `context.l10n` and format dates, times and seat
  counts with `context.format`.
- The language follows the phone (Malayalam phones get Malayalam; anything
  else gets English) unless the translate button in the top bar (or
  Settings > Language) picks one. The choice is
  stored with `shared_preferences` and applied from the first frame.
- Dates use the chosen language ("വ്യാഴാഴ്ച, 24 ഡിസംബർ"); times stay in
  IST in both languages.
- Route and stop names come from the server and are shown as sent.
- The Malayalam text was written for this assessment and should be reviewed
  by a native speaker before release.

## Look and colours

The app uses Devaswom maroon with temple gold. Every colour is defined in
`lib/core/presentation/theme/app_palette.dart`; the theme
(`app_theme.dart`), light and dark modes and the seat/booking status
colours (`StatusColors`) are built from it. To re-brand, change the palette
and run `flutter test`: the contrast check fails if text becomes hard to
read.

## Accessibility

- **Labels and targets**: every control has a label and a target of at
  least 48 dp. A test checks Flutter's tap-target, label and contrast
  guidelines on every screen in both languages
  (`test/app/accessibility_test.dart`).
- **Screen readers**: each bus is one control, read as its time and seats
  ("8:00 PM bus, 10 seats left"); a full or departed bus says it can't be
  booked. Buttons say what they act on ("Cancel booking TDB-100002"). The
  seat count and the number of bookings found are read out as they change.
- **Booking results** appear in live regions (SnackBars and the form's
  error box), which TalkBack and VoiceOver read out. After a booking,
  focus goes back to the bus that was booked, and only then does the result
  appear, so the focus change doesn't cut it off. A form sent with mistakes
  moves focus to the first field to fix.
- **Large text**: every screen works at the largest font size (200%) on a
  small phone. Rows that put two things side by side put them one above the
  other when the text no longer fits (`fitsSideBySide`), and helper and
  error texts wrap. `test/app/large_text_test.dart` scrolls every screen at
  that size in both languages.

To try it on Android: Settings > Accessibility > TalkBack, and Display size
and text > Font size at the largest setting (or
`adb shell settings put system font_scale 2.0`).

## Assumptions (base setup)

- "Next 7 days" means today plus the following 6 days, in IST. Yesterday is
  also seeded so departed bookings always exist.
- A trip counts as departed from its scheduled departure time onwards.
- One booking may hold at most 10 seats (business cap) and never more than
  the seats remaining.
- Phone numbers are Indian mobiles (10 digits starting 6–9); `+91`, `0`,
  spaces and dashes are accepted and normalised.
- Names allow letters in any script (including Malayalam), spaces and `.'-`.
