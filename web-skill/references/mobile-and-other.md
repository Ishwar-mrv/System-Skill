# Mobile, desktop, scripts, other

- **Flutter**: setState/state-management rebuilds, async gaps with BuildContext, null safety, `flutter clean` + `pub get` for odd build errors.
- **React Native**: Metro cache (`--reset-cache`), native module linking, platform-specific files, permissions.
- **Android (Kotlin/Java)**: lifecycle, permissions in manifest + runtime, main-thread blocking, Gradle sync/version conflicts.
- **iOS (Swift)**: optionals, main-thread UI updates, signing/provisioning, Info.plist permissions.
- **Desktop (Electron/Tauri/.NET)**: IPC boundaries, packaging paths, auto-update safety.
- **Scripts/automation (bash, Python, PowerShell)**: quote variables, handle missing files, idempotent runs, dry-run flag before destructive steps.
- **Data/ML notebooks**: set seeds, check shapes/dtypes, avoid leakage, keep raw data untouched.
- **Excel/Sheets/VBA/Tally exports**: never overwrite the source file, work on a copy.
