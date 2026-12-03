# Changelog

## TBA

* Removed CocoaPods integration for iOS. Use Swift Package Manager instead. [(#138)](https://github.com/wultra/flutter-powerauth-mobile-sdk/issues/138)

## 3.0.0

* Added `PowerAuthPassword.addCodePoints()`, `removeCodePointAt()`, and `removeLastCodePoint()`. Deprecated `addCharacter()`, `insertCharacter()`, `removeCharacterAt()`, and `removeLastCharacter()`. `addCharacter()` and `insertCharacter()` still store only the first code point of a string. [(#105)](https://github.com/wultra/flutter-powerauth-mobile-sdk/issues/105)
* Updated the native PowerAuth Mobile SDK dependencies to version 2.1 (iOS `~> 2.1.0`, Android `2.1.+`). [(#127)](https://github.com/wultra/flutter-powerauth-mobile-sdk/issues/127)
* Raised the minimum supported iOS version to 15.0 to support Xcode 27. [(#127)](https://github.com/wultra/flutter-powerauth-mobile-sdk/issues/127)
* Added `PowerAuthActivationStatus.blockExpirationTime` with the time when a temporarily blocked activation will be unblocked. [(#127)](https://github.com/wultra/flutter-powerauth-mobile-sdk/issues/127)
* For all breaking changes, see the [migration guide from version 2.0.x to 3.0.x](Migration-from-2.0-to-3.0.md).

## 2.0.1

* Android now resolves the latest PowerAuth Mobile SDK 2.0.x patch version (`2.0.+`), matching the iOS `~> 2.0.0` dependency.
* Added Swift Package Manager installation guidance for iOS.

## 2.0.0

* Updated the native PowerAuth Mobile SDK dependencies to version 2.0.
* Added PowerAuth protocol 4.0 algorithms and authenticated protocol upgrade support.
* Added new APIs for digital and JWS signatures, certificate signing requests, device public-key export, biometric status, and Secure Vault keys.
* Replaced password change with the two-step `beginPasswordChange()` and `finishPasswordChange()` API.
* Replaced request-signature methods with `authenticationHeaderForRequestWithParams()` and `authenticationHeaderForRequestWithBody()`.
* Changed end-to-end encryption to use a single-use `PowerAuthEncryptor` for each request and response exchange.
* Changed binary input and output from encoded strings to `Uint8List`.
* Updated the minimum supported SDK version to Flutter 3.44 and Dart 3.12.
* Updated the minimum supported Android version to Android 6.0 (API 23).
* Migrated to built-in Kotlin.
* Changed the `configuration` property to an asynchronous property.
* Changed the `clientConfiguration`, `biometryConfiguration`, `keychainConfiguration`, and `sharingConfiguration` properties to asynchronous properties that return the effective native configurations.
* PowerAuth configuration now outlives the Dart hot-restart feature [(#70)](https://github.com/wultra/flutter-powerauth-mobile-sdk/issues/70). 
* For all breaking changes, see the [migration guide from version 1.4.x to 2.0.x](Migration-from-1.4-to-2.0.md).

## 1.4.0

* Added `PowerAuthUtils.migrateiOSSharingConfiguration` to migrate the iOS keychain initialization flag when enabling or changing [activation data sharing](./Additional-Utilities.md#migrateiossharingconfiguration). (iOS only, no-op on Android)

## 1.3.0

* Added crypto utility functions for hash SHA256 and generation of random bytes. (see [Crypto Utilities](./Crypto-Utilities.md) for more details)

## 1.2.0

* Updated native PowerAuth Mobile SDK to version 1.9.5.
* Token-based authentication now automatically synchronizes time if needed (see [Token-Based Authentication](./Token-Based-Authentication.md) for more details)
* Logging improvements (see [Logging](./Logging.md) for more details)

## 1.1.0

* Added [additional utilities](Additional-Utilities.md) that provides `getEnvironmentInfo` with device, system and app info.
* Added the [time synchronization](Time-Synchronization.md) with the server.

## 1.0.0

* First stable release of our PowerAuth Mobile Flutter SDK – v1.0.0! 🎉
