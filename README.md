# Sloyka Bakery

Sloyka (Слойка) is a Flutter app for exploring a Saint Petersburg bakery menu and finding its cafés. The interface is in Russian and the app supports Android and iOS.

- Browse the showcase and menu by category, search for dishes, and open product details.
- Save dishes to favorites. Favorites stay on the device.
- Find café addresses on an embedded Yandex map and hand off directions to an external app.
- Reopen previously loaded menu and café data offline. Pull to refresh when connectivity returns.

The app uses Riverpod for state, GoRouter for navigation, Dio for API requests, Hive for local storage, and WebView for the Yandex map.

## Screenshots

<table>
  <tr>
    <th scope="col">Showcase</th>
    <th scope="col">Full category</th>
    <th scope="col">Dish details</th>
    <th scope="col">Cafe map</th>
  </tr>
  <tr>
    <td><img src="docs/screenshots/showcase.png" alt="Showcase featuring a salmon croissant" width="220"></td>
    <td><img src="docs/screenshots/breakfast-section.png" alt="Full breakfast category" width="220"></td>
    <td><img src="docs/screenshots/dish-details.png" alt="Milk porridge details" width="220"></td>
    <td><img src="docs/screenshots/cafes-map.png" alt="Cafe screen with a loaded Yandex map" width="220"></td>
  </tr>
</table>

## Run locally

Use Flutter **3.41.7**, the version pinned by CI. Android requires API 26 or later. iOS requires iOS 15 or later and Xcode with CocoaPods for local builds.

```sh
flutter pub get --enforce-lockfile
cp dart_defines.example.json dart_defines.json
```

Set `API_TOKEN` in the local JSON to a token issued by the backend maintainer, then run:

```sh
bash tool/flutter_local.sh run
```

The repository contains an empty example. A build without a token shows a setup screen. The token is part of any configured app binary and can be extracted from it. Keep the local JSON out of version control.

## Checks

```sh
dart format --output=none --set-exit-if-changed lib test testing integration_test
flutter analyze --fatal-infos
flutter test
```

For the integration test on a simulator or emulator, select a device from `flutter devices` and run `flutter test integration_test/menu_flow_test.dart -d DEVICE_ID`. Tests use fake API data and a substitute map. They can run without a backend token.

See [release instructions](docs/RELEASE.md) for signing and distribution.
