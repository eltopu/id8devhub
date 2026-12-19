# Field Visits

A small offline-first Flutter app for logging shop visits.

## Run

1. Install Flutter and have an emulator/simulator or device available.
2. From this directory run:

   ```sh
   flutter pub get
   flutter run
   ```

3. Run the focused sync tests:

   ```sh
   flutter test
   ```

## Behavior

Visits are stored on the device with `shared_preferences`, so they remain after an app restart. The app automatically attempts to sync unsynced visits on launch and after saving a visit. The sync action and pull-to-refresh retry pending visits. The endpoint is a local stub that intentionally fails once, demonstrating bounded retry behavior.
Unsynced visits are counted and shown as pending on today's screen.

The sync tests cover transient retry, retry exhaustion, persistence across store instances, and logging/persisting from the app.

## What I'd do next

I would replace the local stub with the real backend and device/network lifecycle handling, including server acknowledgements and conflict-safe identifiers.

One thing I'd change: use a database with explicit migrations instead of shared preferences when the record count or sync requirements grow.
