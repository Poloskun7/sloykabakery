# Release preparation

GitHub Actions checks Android debug and unsigned release compilation, plus iOS simulator debug and unsigned device release compilation. These checks use no production credentials. A build intended for distribution needs its own signing and runtime configuration.

## Android

Create an upload keystore with Android Studio or `keytool`. Store it outside the repository and back it up securely. Copy `android/key.properties.example` to `android/key.properties` and provide the keystore location, alias and passwords. The actual properties file and keystore belong outside version control.

With signing and the local `dart_defines.json` configured, build:

```sh
bash tool/flutter_local.sh build apk --release
bash tool/flutter_local.sh build appbundle --release
```

Verify the APK signature with `apksigner verify --print-certs` and compare it with your intended signing certificate. Smoke-test menu, favorites and the map on a device before distributing the APK. Review the security of any token provisioned in a public binary.

## iOS

Configure a distribution team, profile and signing in Xcode before archiving. With local API configuration, run `bash tool/flutter_local.sh build ipa --release`. Use TestFlight or the App Store for distribution.

The current app identifiers are placeholders. Set permanent Android and iOS identifiers before the first store upload. Confirm store requirements and permissions before submitting.
