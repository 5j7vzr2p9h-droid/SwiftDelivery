import '../../../../core/entities/device_position_entity.dart';

/// The rider's position as the server receives it.
final class const RiderLocationModel({
  required super.point,
  required super.heading,
  required super.speed,
  required super.accuracy,
  required super.timestamp
}) extends DevicePositionEntity{

  factory RiderLocationModel.fromEntity(DevicePositionEntity position)
  => RiderLocationModel(
    point: position.point,
    heading: position.heading,
    speed: position.speed,
    accuracy: position.accuracy,
    timestamp: position.timestamp
  );

  Map<String, dynamic> toJson()
  => <String, dynamic>{
    "latitude": point.latitude,
    "longitude": point.longitude,
    "heading": ?heading,
    "speed": speed,
    "accuracy": accuracy,
    // When the device located itself, which can be a while before it's sent.
    "recordedAt": timestamp.toUtc().toIso8601String()
  };
}
