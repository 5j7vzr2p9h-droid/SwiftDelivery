/// Whether the app can read the device's location, and what's missing when it can't.
enum LocationAccess {
  granted,
  /// The device's location (GPS) is turned off.
  serviceDisabled,
  /// The device's location is on, but not Google Location Accuracy, which the high accuracy needs on Android.
  accuracyDisabled,
  /// Refused, it can still be asked for again.
  denied,
  /// Refused for good, it can only be given back from the app's settings.
  deniedForever
}
