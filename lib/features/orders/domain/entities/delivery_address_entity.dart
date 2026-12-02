class const DeliveryAddressEntity({
  required final String description,
  /// Null when the customer didn't pin the location, so the [description] is searched for instead.
  required final double? latitude,
  required final double? longitude
});
