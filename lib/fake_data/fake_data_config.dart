/// Runs the app on the in-memory data of this folder until the backend is ready.
///
/// On by default for now; run against a real backend with `--dart-define=USE_FAKE_DATA=false`.
/// Once the API is linked, delete this folder and its branches in `di.dart`.
const bool useFakeData = bool.fromEnvironment("USE_FAKE_DATA", defaultValue: true);

/// Delays each fake request, so the loading states are seen as they will be with the real API.
Future<void> simulateLatency() => Future<void>.delayed(const Duration(milliseconds: 700));
