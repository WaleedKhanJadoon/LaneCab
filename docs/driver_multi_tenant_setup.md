# Driver App Multi-Tenant Setup

This project now includes a complete driver UX module at:

- `lib/features/driver_platform/driver_platform_app.dart`

## What Is Implemented

- Company-level login step (tenant/company credential login)
- Driver-level login step after company authentication
- Driver home with tabs:
  - Job queue
  - Active trip
  - Driver profile and shift summary
- Clean structure for replacing mock data with live APIs
- Backend-facing interfaces in the same file:
  - `CompanyAuthRepository`
  - `DriverAuthRepository`
  - `DispatchRepository`

## How To Run This Screen

Use `DriverPlatformApp` as your home widget or route target.

Example in your app root:

```dart
MaterialApp(
  home: const DriverPlatformApp(),
)
```

## Multi-Company (Tenant) Backend Contract

For each request from the mobile app, include tenant context from company login:

- `companyCode`
- `companyToken` (JWT or API token)

Recommended headers:

- `X-Company-Code: <companyCode>`
- `Authorization: Bearer <companyToken>`

## Dispatcher Website Integration

Your web dispatcher/admin panel should manage per-company configuration and expose APIs for:

- Driver authentication per tenant
- Job dispatch queue per tenant
- Job status updates (`accepted`, `arrived`, `on_trip`, `completed`)
- Driver availability (`online`, `break`, `offline`)
- Optional messaging/events (WebSocket/Firebase)

## Production Upgrades (Next)

1. Replace mock login delays with real repository/API calls.
2. Add local secure token storage.
3. Add realtime trip/job updates.
4. Integrate maps/navigation and GPS tracking.
5. Add robust states: no jobs, poor network, reconnect, forced logout.
6. Add complete test coverage for login and trip lifecycle.
