abstract final class Routes{
  static const String login = "login",
    main = "main",
    /// Takes the order's id as its argument.
    orderDetails = "order_details",
    /// Takes the customer's [DeliveryAddressEntity] as its argument.
    directions = "directions";
}
