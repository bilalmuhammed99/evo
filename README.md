# Riyadh Tracking

One Flutter screen: choose a pickup and destination in Riyadh, see the road route, and follow a simulated captain to arrival.

## Run

```
flutter pub get
flutter run
flutter test
```

An internet connection is needed for map tiles, routes and place names. No API keys are required.

## Architecture

- `domain`: entities, repository contracts, use cases, and `RouteGeometry`, which converts a travelled distance to a position and bearing.
- `data`: OSRM routing, Nominatim place names, and the local `CaptainSimulator`.
- `presentation`: `TripBloc`, `TripScreen` and its widgets.

## Tracking

`CaptainSimulator` sends the travelled distance every second at 10 times real speed. The marker animates that distance along the route, so the car stays on the road through turns. Remaining time is scaled from the real OSRM duration.

The "قطع الاتصال" button simulates a lost connection. The captain keeps moving inside the simulator, while the screen holds the last known position. When the connection returns, the car catches up along the route.

## Services

Map data © OpenStreetMap contributors. The OSM tile, OSRM and Nominatim public servers are suitable for demos only.
