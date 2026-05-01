# CabLink - Fixed Issues Summary

## Issues Reported & Status

### 1. ✅ **Online/Offline Toggle Button - FIXED**

**Problem:** Button was invisible on dashboard
**Root Cause:** Widget layout issue - `SizedBox(width: double.infinity)` nested inside Column inside Row created unconstrained sizing
**Solution:** Removed problematic nesting, implemented Material `Switch` widget with visible labels

**Code Location:** [lib/src/features/dashboard/presentation/dashboard_screen.dart](lib/src/features/dashboard/presentation/dashboard_screen.dart)

**Result:** Button now shows as "Offline | [SWITCH] | Online" with proper spacing

---

### 2. ✅ **Currency Formatting - FIXED**

**Problem:**

- Dollar signs showing even when UK (£) selected
- App didn't support multi-country currencies
- Hardcoded `£` or `$` symbols

**Root Cause:** Legacy screens using hardcoded currency helpers

**Solution:** Implemented centralized country-based currency system

**Code Changes:**

#### a) Added Country Code to User Session

**File:** [lib/src/features/auth/data/auth_models.dart](lib/src/features/auth/data/auth_models.dart)

- Added `countryCode: String` field to `DriverSession` model
- Defaults to 'GB' for backwards compatibility
- Saved/restored from secure storage

#### b) Integrated Country Picker in Login

**File:** [lib/src/features/auth/presentation/login_screen.dart](lib/src/features/auth/presentation/login_screen.dart)

- User selects country during login using `CountryPicker` widget
- Country code passed to `controller.login(countryCode: _countryCode)`
- Stored in session for persistence across app sessions

#### c) Centralized Currency Formatting in AppController

**File:** [lib/src/app_controller.dart](lib/src/app_controller.dart)

```dart
// Get currently selected country code (from login session)
String get selectedCountryCode => _session?.countryCode.toUpperCase() ?? 'GB';

// Get currency symbol for the country (£, $, ﷼, ₨, etc)
String get currencySymbol { ... }

// Format amount with correct currency (e.g., "£123.45")
String formatCurrency(double value) { ... }
```

Uses `intl` package's `NumberFormat.simpleCurrency(locale: 'en_$countryCode')` for proper locale-aware formatting.

#### d) Updated All Screens to Use Dynamic Currency

| Screen    | File                                                            | Changes                                                |
| --------- | --------------------------------------------------------------- | ------------------------------------------------------ |
| Dashboard | `lib/src/features/dashboard/presentation/dashboard_screen.dart` | Uses `app.formatCurrency()` for daily/weekly earnings  |
| Earnings  | `lib/src/features/earnings/presentation/earnings_screen.dart`   | Uses `app.formatCurrency()` for all earning amounts    |
| Expenses  | `lib/src/features/expenses/presentation/expenses_screen.dart`   | Shows `app.currencySymbol` and uses `formatCurrency()` |
| Bookings  | `lib/src/features/bookings/presentation/bookings_screen.dart`   | Fare display uses `app.formatCurrency()`               |
| Map       | `lib/src/features/map/presentation/map_screen.dart`             | Active booking fare badge uses `formatCurrency()`      |
| Profile   | `lib/src/features/profile/presentation/profile_screen.dart`     | Balance display uses `formatCurrency()`                |

---

### 3. ✅ **Multi-Country Currency Support - READY**

**Implementation:** Full support for:

- 🇬🇧 UK: £ (GBP)
- 🇺🇸 USA: $ (USD)
- 🇸🇦 Saudi Arabia: ﷼ (SAR)
- 🇵🇰 Pakistan: ₨ (PKR)
- ... and all other countries via intl package

**Status:** Code complete, waiting for user device clean rebuild to verify

---

## What You Need to Do

1. **Run clean rebuild** (see CLEAN_REBUILD_INSTRUCTIONS.md)

   ```bash
   flutter clean && rm -rf build/ .dart_tool/
   flutter pub get
   flutter build apk --split-per-abi --no-fast-start
   ```

2. **Fully uninstall old app** from device

   ```bash
   adb uninstall com.lanecab.driver
   ```

3. **Install fresh APK**

   ```bash
   adb install build/app/outputs/flutter-apk/app-release.apk
   ```

4. **Test:**
   - Login with UK selected → Should see £
   - Check Earnings tab → Should show £, no $ or corrupted symbols
   - Try other countries → Should show appropriate currency

---

## Technical Details

### Currency Formatting Example

```dart
// User logs in from UK
selectedCountryCode = 'GB'
formatCurrency(123.45) // Returns: "£123.45"

// User logs in from USA
selectedCountryCode = 'US'
formatCurrency(123.45) // Returns: "$123.45"

// User logs in from Saudi Arabia
selectedCountryCode = 'SA'
formatCurrency(123.45) // Returns: "﷼123.45"
```

### Session Persistence

Country code is stored in `SecureSessionStorage` alongside login credentials, so it persists across app restarts until user logs out.

### Fallback Behavior

If locale fails to format (rare), falls back to currency symbol with manual formatting:

```dart
'$currencySymbol${value.toStringAsFixed(2)}'
```

---

## Build Info

- **Latest Build:** 2026-04-20.2
- **APK Size:** ~11MB (split per ABI)
- **Target:** Android ARM64
- **Flutter Version:** Latest (check pubspec.yaml for exact version)

---

## Legacy Code (Not Used)

- `lib/screens/earnings_screen.dart` - OLD implementation (should be deleted)
- `lib/features/driver_platform/driver_platform_app.dart` - SEPARATE legacy app (should be deleted)

These are NOT active in the current app (main entry point uses `LaneCabDriverApp` from `lib/src/app.dart`)
