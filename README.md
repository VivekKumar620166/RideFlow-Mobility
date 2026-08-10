# RideFlow Mobility

**Domain 3: On-Demand Mobility & Cab Dispatch** | Flutter Melos Monorepo + Feature-First Clean Architecture + BLoC

## Workspace Layout

- `packages/core_network`: OSRM driving route client with haversine offline fallback, fare calculator, `AppException`, and `--dart-define` `MobilityEnvConfig`.
- `packages/core_location`: Bearing calculation and mock-GPS / velocity-jump detection (`LocationGuard`).
- `packages/utils`: Shared theme tokens, INR/distance formatters, and reusable cards/pills/buttons.
- `apps/rider_app`: Rider quote -> booking -> trip -> UPI payment state machine (`RideBloc`).
- `apps/driver_app`: Driver online duty -> incoming dispatch -> earnings ledger (`DriverBloc`).

## Verification

```bash
flutter analyze && flutter test
```
