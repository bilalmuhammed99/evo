# Riyadh Tracking

One Flutter screen: choose a pickup and destination in Riyadh on Google Maps, see the road route, and follow a simulated captain to arrival.

## API keys

Copy `.env.example` to `.env` and fill in the keys. `.env` is ignored by git.

| Key | Google API |
|---|---|
| `MAPS_API_KEY_ANDROID` | Maps SDK for Android |
| `MAPS_API_KEY_IOS` | Maps SDK for iOS |
| `GEOCODING_API_KEY` | Geocoding API |

Without a valid map key the map stays blank and taps return wrong locations.

## Run

```
flutter pub get
flutter run
```

## Architecture

- `domain`: entities, repository contracts, use cases, and `RouteGeometry`, which converts a travelled distance to a position and bearing.
- `data`: OSRM routing, Google place names, device connectivity, and the local `CaptainSimulator`.
- `presentation`: `TripBloc`, `TripScreen`, the Google map in `map/` and the panel in `widgets/`.

Google Maps types stay inside `presentation/map`.

## Tracking

`CaptainSimulator` sends the travelled distance every second at 10 times real speed. The marker animates that distance along the route, so the car stays on the road through turns. The camera follows the car until the user touches the map; the location button resumes following. Remaining time is scaled from the real OSRM duration.

## Connection handling

The app watches the device's network changes and confirms real internet access, so Wi-Fi without internet also counts as offline.

- **Lost:** a banner appears, the car stays at its last known position, and distance and time are dimmed.
- **Restored:** the car catches up along the route. Missing place names and a route that failed while offline load automatically.

To try it, start a trip and turn on airplane mode.

## Services

Google provides the map and place names. Routes come from the public OSRM server, which uses © OpenStreetMap data and is suitable for demos only.
