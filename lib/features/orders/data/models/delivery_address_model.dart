import '../../domain/entities/delivery_address_entity.dart';

final class const DeliveryAddressModel({
  required super.description,
  required super.latitude,
  required super.longitude
}) extends DeliveryAddressEntity{

  /// Read from the order itself, where the address is flat.
  factory DeliveryAddressModel.fromJson(dynamic json){
    final String address = (json["address"] ?? '').trim(),
      area = (json["area"] ?? '').trim();
    final double? latitude = (json["latitude"] as num?)?.toDouble(),
      longitude = (json["longitude"] as num?)?.toDouble();
    // 0, 0 is in the ocean, it's what's sent when the customer didn't pin the location.
    final bool isPinned = latitude != null && longitude != null && (latitude != 0 || longitude != 0);
    return DeliveryAddressModel(
      description: area.isEmpty || address.contains(area) ? address : "$area - $address",
      latitude: isPinned ? latitude : null,
      longitude: isPinned ? longitude : null
    );
  }
}
