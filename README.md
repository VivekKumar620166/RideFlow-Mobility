# RideFlow-Mobility — Multi-Package Rider & Driver Monorepo (Flutter / BLoC)

A monorepo ride-hailing platform containing **2 Flutter apps (`rider_app`, `driver_app`)** and **3 shared Dart/Flutter packages (`core_network`, `core_location`, `utils`)**, built with **BLoC, Clean Architecture, OSRM routing, and anti-spoof GPS checks**.

## Engineering Highlights
- **Shared Packages (`packages/`):**
  - `core_network`: `OsrmRouteClient` + `FareCalculator` (`RideVehicleTier` Auto/Mini/Sedan, `SAVE20`/`CORP15` promos, minimum fare floor).
  - `core_location`: `LocationGuard` bearing math and spoofed GPS jump detection.
  - `utils`: Shared `MobilityCard`, `MobilityChipStrip`, `MobilityInputField`, `MobilityMetricRow`, and `MobilityFormatters`.
- **Rider App (`apps/rider_app`):** Tier selector, promo code validation, itemized fare breakdown, ride cancellation, and 3-5 star driver rating.
- **Driver App (`apps/driver_app`):** Online/offline dispatch toggle, trip lifecycle, and `earnings` feature with 15% commission ledger + instant UPI payout withdrawal.

## Architecture

```mermaid
flowchart TD
    Rider["apps/rider_app"] --> Net["packages/core_network"]
    Driver["apps/driver_app"] --> Net
    Rider --> Loc["packages/core_location"]
    Driver --> Loc
    Rider --> Utils["packages/utils"]
    Driver --> Utils
```

## Verification & CI
```bash
dart analyze && dart test   # core_network, core_location
flutter analyze --no-fatal-infos && flutter test   # utils, rider_app, driver_app
```
- **Test Suite:** `8` tests passing across all 5 packages (`core_network`: 2, `core_location`: 1, `utils`: 1, `rider_app`: 2, `driver_app`: 2).
