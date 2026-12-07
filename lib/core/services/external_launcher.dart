import 'package:url_launcher/url_launcher.dart';

/// Opens the other apps the rider works with, e.g. the dialer and the maps.
abstract interface class ExternalLauncher {
  /// Whether an app was opened.
  Future<bool> dial(String phone);

  /// Opens a new email to [address] in the mail app. Whether an app was opened.
  Future<bool> email(String address);

  /// Opens the way to the location at [latitude] and [longitude] in Google Maps when they're known,
  /// otherwise to the [address].
  Future<bool> openDirections({
    required String address,
    double? latitude,
    double? longitude
  });
}

final class const ExternalLauncherImpl() implements ExternalLauncher{

  @override
  Future<bool> dial(String phone)
  => _launch(Uri(scheme: "tel", path: phone));

  @override
  Future<bool> email(String address)
  => _launch(Uri(scheme: "mailto", path: address));

  @override
  Future<bool> openDirections({
    required String address,
    double? latitude,
    double? longitude
  }) => _launch(
    // Google's cross-platform URL, opened by the Google Maps app when installed, from the device's location.
    Uri.https(
      "www.google.com",
      "/maps/dir/",
      <String, String>{
        "api": "1",
        "destination": latitude != null && longitude != null ? "$latitude,$longitude" : address,
        "travelmode": "driving"
      }
    )
  );

  Future<bool> _launch(Uri uri)
  => launchUrl(uri, mode: .externalApplication).catchError((Object _) => false);
}
