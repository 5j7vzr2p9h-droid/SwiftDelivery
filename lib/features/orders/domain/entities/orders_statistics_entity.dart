class const OrdersStatisticsEntity({
  required final int deliveredCount,
  required final int inDeliveryCount,
  required final int totalCount
}){

  /// Every order that isn't on its way anymore, delivered or not.
  int get finishedCount => totalCount - inDeliveryCount;
}
