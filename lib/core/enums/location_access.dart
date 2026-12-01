/// Whether the app can read the device's location, and what's missing when it can't.
enum LocationAccess {
  granted,
  /// The device's location (GPS) is turned off.
  serviceDisabled,
  /// Refused, it can still be asked for again.
  denied,
  /// Refused for good, it can only be given back from the app's settings.
  deniedForever
}
