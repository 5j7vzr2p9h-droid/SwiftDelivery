import '../../../../../core/enums/location_access.dart';

sealed class const LocationTrackingState();

final class const LocationTrackingInitialState() extends LocationTrackingState;

/// The rider's location is being sent.
final class const LocationTrackingActiveState() extends LocationTrackingState;

/// Stopped until the rider gives the missing [access].
final class const LocationTrackingUnavailableState(
  final LocationAccess access
) extends LocationTrackingState;
