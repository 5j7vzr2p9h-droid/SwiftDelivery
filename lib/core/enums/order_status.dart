enum OrderStatus {
  inDelivery,
  delivered,
  notDelivered,
  cancelled;

  /// Null when the backend sends a status the app doesn't know.
  static OrderStatus? fromJson(dynamic value){
    switch(value){
      case "assigned":
      case "pickedUp":
      case "onTheWay":
        return inDelivery;
    }
    return OrderStatus.values.asNameMap()[value];
  }

  /// Only an order on its way can be marked as delivered or not.
  bool get isActive => this == inDelivery;
}
