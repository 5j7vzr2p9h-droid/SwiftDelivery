import '../../domain/entities/rider_entity.dart';

final class const RiderModel({
  required super.name,
  required super.phone,
  required super.branchName,
  required super.imageUrl,
  required super.unreadNotificationsCount
}) extends RiderEntity{

  factory RiderModel.fromJson(dynamic json){
    // The backend has neither the driver's photo nor notifications yet, they're read once it sends them.
    return RiderModel(
      name: json["driverName"] ?? json["name"] ?? '',
      phone: _nonBlank(json["phone"]),
      branchName: _nonBlank(json["branchName"]),
      imageUrl: _nonBlank(json["imageUrl"]),
      unreadNotificationsCount: json["unreadNotificationsCount"] ?? 0
    );
  }

  /// An empty value is shown as a missing one.
  static String? _nonBlank(String? value) => value == null || value.trim().isEmpty ? null : value.trim();
}
