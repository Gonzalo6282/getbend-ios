# GetBend (iOS)

Stretching app: Flexibility Stretching: GetBend on the App Store
(com.getbend.stretch, App Store ID 6741329567). Slice of Life Ltd.

## Open the project

The Xcode project is generated from `project.yml`. In Terminal, in this folder:

```sh
./generate.sh              # after every pull, or when files are added
open InYoga.xcodeproj
```

No Homebrew needed: the first run downloads XcodeGen into `.tools/` (checked
against its SHA-256). Close Xcode before running it, or Xcode reloads the project.

Xcode downloads the Swift packages (SliceLibrary, RevenueCat, Firebase, Lottie) the first time.

## Run on your iPhone

1. Plug in the iPhone (or pick it over Wi-Fi), and select it at the top of Xcode.
2. Signing: target InYoga › Signing & Capabilities › Team: Slice of Life Ltd (RWU3CTWA22).
3. Press Run (⌘R).

## Test purchases (StoreKit file)

Running from Xcode uses **GetBend.storekit**: Monthly $9.99, Annual $39.99 with a
3-day free trial. Nothing is charged and nothing reaches App Store Connect or RevenueCat.

- Xcode › Debug › StoreKit › Manage Transactions: see, refund or delete test purchases
  (delete them to become a free user again).
- Editor › (with GetBend.storekit open): change prices, speed up renewals, make purchases fail.

To test the real sandbox through RevenueCat instead: Product › Scheme › Edit Scheme › Run ›
Options › StoreKit Configuration: None, and untick the `-storekitTesting` argument.

## Test notifications

Debug builds (run from Xcode) have **Settings › Notifications (debug)**:

- **Send test notification**: a local notification after 5 seconds. Go to the Home Screen
  to see it as a banner. Works without Firebase or the APNs key.
- **Copy Firebase token**: then Firebase › Messaging › New campaign › Notifications ›
  Send test message, paste the token. Needs a real iPhone and the APNs key uploaded
  in Firebase › Project settings › Cloud Messaging.

TestFlight and App Store builds don't have this section.

## What's in the project

- **InYoga**: the iPhone and iPad app. On iPad it turns any way round; screens made for the
  iPhone open as centered cards (`Supporting Files/iPadLayout.swift`), the workout video is full screen.
- **GetBendWidgets**: the Lock Screen / Dynamic Island timer during a workout (Live Activity),
  with Pause/Resume and Stop. Tap the countdown in the app to pause too.
- **GetBendWatch**: the Apple Watch app. Swipe through the exercises, start/pause the timer.
  It works without the iPhone nearby; finished sessions go to the iPhone's Progress tab
  when they next connect. To run it: pick the GetBendWatch scheme and your Watch in Xcode.
- **Shared**: code used by more than one of them (sessions, the Live Activity).
- **Progress tab**: every session (iPhone, Watch, and 1.0's Records history, imported once)
  is in the session log (`Services/ProgressStore.swift`).

## Content

- Workouts: `https://vpn.getbend.co.uk/yoga.json` on the server (no app update needed).
- Stretches (Home's top row): `InYoga/Menu Controller/Model/Collection.swift`, videos in
  `Offline Exercises`, images in Assets › Menu Images › Stretch Images.

## Tests

GitHub builds and tests every push on iOS 17 and iOS 26 simulators (`.github/workflows/ci.yml`).
Locally: Product › Test (⌘U).
