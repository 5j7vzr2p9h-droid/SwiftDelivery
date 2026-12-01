import '../../domain/entities/rider_entity.dart';

final class const RiderModel({
  required super.name,
  required super.imageUrl,
  required super.unreadNotificationsCount
}) extends RiderEntity{

  factory RiderModel.fromJson(dynamic json){
    final String? imageUrl = json["imageUrl"];
    return RiderModel(
      name: json["name"] ?? '',
      imageUrl: imageUrl == null || imageUrl.isEmpty ? null : imageUrl,
      unreadNotificationsCount: json["unreadNotificationsCount"] ?? 0
    );
  }
}
