abstract final class Routes{
  static const String login = "login",
    main = "main",
    /// Takes the order's id as its argument.
    orderDetails = "order_details",
    notifications = "notifications",
    privacyPolicy = "privacy_policy",
    /// Takes the customer's [DeliveryAddressEntity] as its argument.
    directions = "directions";
}
