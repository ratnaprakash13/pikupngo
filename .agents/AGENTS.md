# Antigravity Workspace Rules - PickUP Mobile Application

This file serves as a persistent memory and guidelines doc for Antigravity coding agents working on the PickUP Flutter app.

---

## 1. Project Context & Workspace References
* **Mobile Project Path**: `c:\RatnaPrakash-Applications\RQ APPS\PickUP-FlutterApp`
* **Web Reference Path (Angular)**: `C:\RatnaPrakash-Applications\RQ APPS\PickupWebAppAngular\pickup-web`

---

## 2. Completed Features & Implementation Details

### A. Predefined Item Types & Sizes (All Household Categories)
* **Predefined Options**: Found inside the category options helper `_getTypeOptions()` in [new_shipment_screen.dart](file:///c:/RatnaPrakash-Applications/RQ%20APPS/PickUP-FlutterApp/lib/screens/new_shipment_screen.dart).
* **Dropdown Selection**: Swapped out the old item type text field for a `DropdownButtonFormField`. If the user selects "Other", a custom `TextFormField` is displayed.
* **Standard Size Cards**: Integrated standard sizing presets using a generic `_sizeOptionsMap` for all household items (Beds, Sofas, Tables, Chairs, Refrigerators, Washers, TVs, Lawn Mowers, Grills, Bicycles, Treadmills, Clocks, Pianos, and Pool Tables). Tapping a card programmatically updates the map values of the item (L x W x H and weight).
* **Rebuild Key Pattern (CRITICAL)**: 
  * TextFormField inputs in Flutter do not dynamically reflect programmatically changed `initialValue` updates when `setState()` is called if the widget remains identical in the tree.
  * To solve this, each size and weight field uses a custom key containing a rebuild counter: `key: ValueKey('field_name_${i}_${_rebuildCounters[i]}')`.
  * Tapping a size card increments the counter `_rebuildCounters[i]`, forcing the inputs to redraw with the new programmatically populated dimensions without losing focus during manual typing.

### B. Unified Date Range Picker
* Tapping either "From Date" or "To Date" in [new_shipment_screen.dart](file:///c:/RatnaPrakash-Applications/RQ%20APPS/PickUP-FlutterApp/lib/screens/new_shipment_screen.dart) calls the unified helper `_selectDateRange(context)`.
* This triggers `showDateRangePicker(...)` which displays a double calendar overlay on a single screen to select start and end dates together.

### C. Address Autocomplete Validation Delay (CRITICAL)
* The text input fields for pickup and delivery addresses use standard Google Places autocomplete.
* To clear the "Please enter address" validation error immediately upon tapping a suggestion, we defer the validation call inside `onSelected` to the next event loop tick:
  ```dart
  Future.delayed(Duration.zero, () {
    _formKey.currentState?.validate();
  });
  ```
  This ensures the FormField's internal value updates with the selected description *before* the validator runs, preventing the field from validating as empty.
* The address fields have `autovalidateMode: AutovalidateMode.onUserInteraction` to immediately validate manual typing.

### D. Shipment Details Screen (`/shipment-detail`)
* Registered as `/shipment-detail` in [main.dart](file:///c:/RatnaPrakash-Applications/RQ%20APPS/PickUP-FlutterApp/lib/main.dart) pointing to [shipment_detail_screen.dart](file:///c:/RatnaPrakash-Applications/RQ%20APPS/PickUP-FlutterApp/lib/screens/shipment_detail_screen.dart).
* **Navigation arguments**: Expects a Map with the structure `{'shipment': Map<String, dynamic>, 'role': String}`.
* **Interactive elements**: Displays a visual horizontal stepper tracker, accepted cost quote breakdowns (with carrier fee and cargo protection plan), route distance/dates, item measurements table, and interactive driver bid listings (for accept, reject, or counter-offer actions).

### E. Custom Brand Launcher Icon
* Generated high-resolution master 512x512 app icon (`assets/images/app_icon.png`) centered from `assets/images/logo.png`.
* Built adaptive mipmap icon densities for Android:
  * `android/app/src/main/res/mipmap-mdpi/ic_launcher.png` (48x48)
  * `android/app/src/main/res/mipmap-hdpi/ic_launcher.png` (72x72)
  * `android/app/src/main/res/mipmap-xhdpi/ic_launcher.png` (96x96)
  * `android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png` (144x144)
  * `android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png` (192x192)
  * Web icons: `web/favicon.png`, `web/icons/Icon-192.png`, `web/icons/Icon-512.png`.
* App label updated to `Pikup N Go` in `android/app/src/main/AndroidManifest.xml`.

### F. S3 APK Deployment Portal
* **Automated Deployer Script**: [s3_apk_deployer.py](file:///c:/RatnaPrakash-Applications/RQ%20APPS/PickUP-FlutterApp/s3_apk_deployer.py).
* **AWS S3 Bucket**: `ratnaandroidapk` (profile `PrakashServerlessApi`).
* **S3 Folder**: `pickupngo/`.
* **Public Download Portal**: `https://ratnaandroidapk.s3.amazonaws.com/pickupngo/index.html`.
* **Direct APK Download**: `https://ratnaandroidapk.s3.amazonaws.com/pickupngo/PikupNGo_v1.0.apk`.
* Generates a single-page portal matching the `everyoneokay` delivery structure with direct download buttons, build notes, and scan-to-install QR codes.

### G. Dedicated Driver Profile & Verification Portal (`/driver-profile`, `/become-a-driver`)
* Registered as `/driver-profile` and `/become-a-driver` in [main.dart](file:///c:/RatnaPrakash-Applications/RQ%20APPS/PickUP-FlutterApp/lib/main.dart) pointing to [driver_profile_screen.dart](file:///c:/RatnaPrakash-Applications/RQ%20APPS/PickUP-FlutterApp/lib/screens/driver_profile_screen.dart).
* **Parity with Web App**: Direct 1-to-1 match with the Angular `BecomeadriverComponent` and `driver-profile.service.ts`.
* **3-Tab Architecture**:
  1. **Self-Submission Form**: Personal details, CDL / Standard Driver's License fields, Vehicle categories (Pickup, Cargo Van, 16ft Box Truck, 26ft Box Truck, Flatbed), cargo equipment chips (Liftgate, Ramp, Straps, Blankets, Dolly), Commercial Insurance & USDOT / MC authority.
  2. **PDF / Document Upload Center**: Category-based file attachments for Driver's License, Commercial Insurance COI, Vehicle Registration, and DOT Medical Cards with review status badges ("Verified" / "Under Review").
  3. **Review & Verification**: Dynamic completion percentage tracker, MVR background check consent, Terms of Carrier Service authorization, and full verification submission.

### H. Visual Image Catalog Across All 42 Subcategories
* **Asset Directory Bundling**: Flutter asset bundle loader is non-recursive. Registered all 42 category image directories explicitly in `pubspec.yaml` under `flutter.assets`.
* **Model Extension**: Extended `_FurnitureSizeOption` in [new_shipment_screen.dart](file:///c:/RatnaPrakash-Applications/RQ%20APPS/PickUP-FlutterApp/lib/screens/new_shipment_screen.dart) with `final String? image;`.
* **Complete Subcategory Mapping**: 225+ distinct images mapped across all 42 subcategories (Sofas, Beds, Tables, Chairs, Cabinets, Refrigerators, Washers, Microwaves, Dishwashers, TVs, Home Theater, Lawn Mowers, Grills, Patio Sets, Garden Tools, Snow Blowers, Bicycles, Treadmills, Antiques, Pianos, Pool Tables, etc.).
* **Visual Card UI**:
  * Horizontal scrolling cards rendered with `Image.asset(opt.image!, fit: BoxFit.cover, errorBuilder: ...)` and fallback icons.
  * Selection state shows green circular checkmark badge, primary colored border with soft elevation.
  * Card metadata displays item title, dimensions (`L" x W" x H"`), and weight (`lbs` badge).
  * Auto-filled confirmation banner rendered below the card selector dynamically detailing populated dimensions and weight.

### I. Official PayPal Gateway Integration
* **Architecture**: Centralized config in `lib/services/paypal_config.dart` and `lib/services/paypal_service.dart`.
* **Checkout UX**: Branded official PayPal Gold button (`#FFC439`) with PayPal logo and "Debit or Credit Card" secondary button in [price_confirmation_screen.dart](file:///c:/RatnaPrakash-Applications/RQ%20APPS/PickUP-FlutterApp/lib/screens/price_confirmation_screen.dart).
* **Parity**: Matching implementation in Angular's `priceandconfirmation.component.ts` with `isLiveMode` gating.

### J. Driver Portal Mobile Layout & Natural Scrolling
* **Fixed Badge Overflow**: Replaced wide `CARRIER & DRIVER PORTAL` with `DRIVER PORTAL` and added responsive `Wrap` so the "Draft Application" pill never overflows horizontally.
* **Top-of-Tab Reset**: Tapping tabs or clicking "Next / Back" triggers `_switchTab(index)` which resets `_scrollController.jumpTo(0)` so the user never lands trapped mid-page.
* **Unconstrained Natural Scrolling**: Removed `AnimatedSwitcher` child constraint locking; added `SafeArea(bottom: true)` and generous bottom padding so the final document cards and buttons are 100% visible clear of Android 3-button navigation bars.
* **Responsive Stacking**: Stacked License Class and Expiration date vertically on screens < 620px to prevent text truncation.

### K. Post-Delivery 6-Digit Handover PIN & 3-Hour Escrow Cooling Period
* **Deterministic Algorithm**: `(((sid * 7919 + 123456) % 900000) + 100000).toString()` ensures both shipper and driver see the identical PIN across Flutter and Angular without schema barriers.
* **Shipper View**: Displays 6 distinct digit boxes `[ 7 ] [ 4 ] [ 2 ] [ 9 ] [ 1 ] [ 6 ]` with a 1-tap "Copy PIN" button and handover safety advisory.
* **Driver View**: Provides "Enter 6-Digit Delivery PIN" action opening a numeric verification sheet.
* **3-Hour Escrow Cooling Hold**: Once verified, shipment transitions to `Completed` / `Delivered` and initiates a 3-hour inspection hold before automatic driver payout release.
* **Web Parity**: Implemented matching UI in Angular `history.component.html` and `history.component.ts` with an interactive OTP modal.

### L. Official Zelle Instant Bank Transfer Integration (+1 602-419-4720)
* **Registered Recipient**: Phone: `+1 (602) 419-4720` (raw: `+16024194720`), Name: `Pikup N Go LLC`.
* **Architecture**: Centralized config in `lib/services/zelle_config.dart` and `lib/services/zelle_service.dart` for Flutter; matching `environment.zelle` in Angular.
* **Multi-Payment Selector**: Segmented tabs allowing shippers to choose between **PayPal & Cards** (official PayPal Gold `#FFC439` + Debit/Credit Card) and **Zelle Instant Pay** (`#7414CA` theme with 0% extra fees).
* **Interactive Clipboard UX**: 1-tap copy buttons with visual feedback for recipient phone, exact dollar amount, and unique order memo (`PKG-XXXXXX`).
* **Reference & Receipt Verification**: Shippers provide their bank confirmation / reference code to instantly complete booking with verified receipt, automated API shipment creation, and tracking navigation.
* **S3 APK Build**: Deployed as **Build 11 (`PikupNGo_v1.11.apk`)** on `https://ratnaandroidapk.s3.amazonaws.com/pickupngo/index.html`.
* **IIS Web Release**: Live bundle `main.8bd1f3ecdeff4392.js` deployed to `216.225.195.84` (`https://pikupngo.com`).

---

## 3. General Guidelines for Future Agent Sessions
* **Linting & Compilation**: Always run `flutter analyze` inside the workspace after modifications to ensure there are no compilation errors or build context lifecycle issues.
* **State Preservation**: When refactoring forms, make sure that `TextEditingController`s or keys are not disposed or reset in ways that break the dynamic size auto-population logic.

