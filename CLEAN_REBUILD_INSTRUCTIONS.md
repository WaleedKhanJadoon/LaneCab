# Clean Rebuild & Install Instructions

## Problem Diagnosed

Your device is showing the **OLD** earnings screen with:

- Dollar signs ($) instead of country-based currency
- Corrupted emoji symbols (ðŸ'°, ðŸ"…)

The code IS correct in the project, but the old APK is cached on your device.

## Solution: Complete Clean Rebuild

### Step 1: Clean Flutter Cache

```bash
flutter clean
rm -rf build/
rm -rf .dart_tool/
```

### Step 2: Reinstall Dependencies

```bash
flutter pub get
```

### Step 3: Uninstall Old App from Device

**Via ADB:**

```bash
adb uninstall com.lanecab.driver
```

**Or manually on device:**

- Go to Settings → Apps → LaneCab Driver → Uninstall
- Confirm complete removal
- Clear cache if prompted

### Step 4: Rebuild APK

```bash
flutter build apk --split-per-abi --no-fast-start
```

Or for testing:

```bash
flutter run --no-fast-start
```

### Step 5: Install Clean APK

```bash
adb install build/app/outputs/flutter-apk/app-release.apk
```

(Or drag-and-drop the APK file to your device)

### Step 6: Test the Fix

1. Open the app fresh
2. Select **United Kingdom** during login
3. Go to the **Earnings** tab
4. Verify you see:
   - ✅ £ symbol (not $)
   - ✅ Clean text (no corrupted symbols)
   - ✅ Correct currency formatting

## What's Fixed in the Code

✅ **Dashboard** - Shows correct currency with online/offline toggle button fixed  
✅ **Earnings Screen** - Now uses dynamic country-based currency (£, $, SAR, PKR, etc)  
✅ **Expenses Screen** - Currency-aware formatting  
✅ **Bookings Screen** - Fare display in correct currency  
✅ **Map Screen** - Booking fare in correct currency

## Multi-Country Support

Once clean install works, test other countries:

- **UK (GB):** Shows £ (pounds)
- **USA (US):** Shows $ (dollars)
- **Saudi Arabia (SA):** Shows ﷼ (Saudi Riyal)
- **Pakistan (PK):** Shows ₨ (Pakistani Rupee)

The app will automatically select the currency based on the country you choose during login.

---

**If it still doesn't work after clean rebuild:**

- Check that you're on the latest APK build
- Verify device is using the correct app version
- Check device logs: `adb logcat | grep -i earning` to debug
