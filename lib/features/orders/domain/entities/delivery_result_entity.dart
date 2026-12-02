/// What the backend recorded when the order was delivered.
class const DeliveryResultEntity({
  /// The cash the rider took from the customer, 0 when it was paid already.
  required final double collectedAmount
});
