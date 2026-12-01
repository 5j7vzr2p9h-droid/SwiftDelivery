abstract final class GoogleMapsConfig {
  /// From `.env` at the project root, read here through `--dart-define-from-file=.env`,
  /// and by the Android and iOS builds for the map itself.
  static const String apiKey = String.fromEnvironment("MAPS_API_KEY");

  static const String routesBaseUrl = "https://routes.googleapis.com/",
    computeRoutes = "directions/v2:computeRoutes",
    /// The riders' vehicle: DRIVE, or TWO_WHEELER for motorcycles where Google supports it.
    travelMode = "TWO_WHEELER";
}
