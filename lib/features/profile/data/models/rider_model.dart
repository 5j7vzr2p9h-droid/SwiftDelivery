import '../../domain/entities/rider_entity.dart';

final class const RiderModel({
  required super.name,
  required super.phone,
  required super.branchName,
  required super.imageUrl
}) extends RiderEntity{

  factory RiderModel.fromJson(dynamic json){
    // The backend has no driver's photo yet, it's read once it sends one.
    // The bell's count comes with the notifications instead, see UnreadNotificationsCountCubit.
    return RiderModel(
      name: json["driverName"] ?? json["name"] ?? '',
      phone: _nonBlank(json["phone"]),
      branchName: _nonBlank(json["branchName"]),
      imageUrl: _nonBlank(json["imageUrl"])
    );
  }

  /// An empty value is shown as a missing one.
  static String? _nonBlank(String? value) => value == null || value.trim().isEmpty ? null : value.trim();
}
