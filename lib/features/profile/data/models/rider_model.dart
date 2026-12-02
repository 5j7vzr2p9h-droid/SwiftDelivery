import '../../domain/entities/rider_entity.dart';

final class const RiderModel({
  required super.name,
  required super.imageUrl,
  required super.unreadNotificationsCount
}) extends RiderEntity{

  factory RiderModel.fromJson(dynamic json){
    // The backend has neither the driver's photo nor notifications yet, they're read once it sends them.
    final String? imageUrl = json["imageUrl"];
    return RiderModel(
      name: json["driverName"] ?? json["name"] ?? '',
      imageUrl: imageUrl == null || imageUrl.isEmpty ? null : imageUrl,
      unreadNotificationsCount: json["unreadNotificationsCount"] ?? 0
    );
  }
}
