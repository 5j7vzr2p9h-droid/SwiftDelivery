abstract final class ApiEndpoints {
  /// Set per brand with `--dart-define=BASE_URL=https://...`.
  static const String baseUrl = String.fromEnvironment(
      "BASE_URL",
      defaultValue: "https://api.swiftemenu.tech/"
    ),
    login = "API/DriverApp/auth/login",
    logout = "API/DriverApp/auth/logout",
    profile = "API/DriverApp/profile",
    /// Followed by the order's id for its details.
    orders = "API/DriverApp/orders",
    ordersStatistics = "API/DriverApp/orders/statistics",
    notDeliveredReasons = "API/DriverApp/orders/not-delivered-reasons",
    /// Where the rider's location is sent periodically, so the dispatch follows them.
    riderLocation = "API/DriverApp/location",
    device = "API/DriverApp/device",
    account = "API/DriverApp/account";

  static String orderDetails(int id) => "$orders/$id";

  static String markOrderAsPickedUp(int id) => "$orders/$id/picked-up";

  static String markOrderAsOnTheWay(int id) => "$orders/$id/on-the-way";

  static String markOrderAsDelivered(int id) => "$orders/$id/delivered";

  static String markOrderAsNotDelivered(int id) => "$orders/$id/not-delivered";
}
