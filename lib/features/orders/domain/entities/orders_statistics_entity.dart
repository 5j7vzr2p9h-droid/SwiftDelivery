class const OrdersStatisticsEntity({
  required final int deliveredCount,
  /// On their way to the customer.
  required final int inDeliveryCount,
  /// Still with the rider: on their way, or waiting to be picked up.
  required final int activeCount,
  required final int totalCount
}){

  /// Every order that isn't with the rider anymore, delivered or not.
  int get finishedCount => totalCount - activeCount;
}
