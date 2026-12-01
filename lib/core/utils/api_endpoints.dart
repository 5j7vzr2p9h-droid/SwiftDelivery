abstract final class ApiEndpoints {
  /// Set per brand with `--dart-define=BASE_URL=https://...`.
  static const String baseUrl = String.fromEnvironment(
      "BASE_URL",
      defaultValue: "https://api.example.com/api/"
    ),
    login = "rider/v1/auth/login",
    logout = "rider/v1/auth/logout",
    profile = "rider/v1/profile",
    /// Followed by the order's id for its details.
    orders = "rider/v1/orders",
    ordersStatistics = "rider/v1/orders/statistics",
    notDeliveredReasons = "rider/v1/orders/not-delivered-reasons",
    /// Where the rider's location is sent periodically, so the dispatch follows them.
    riderLocation = "rider/v1/location";

  static String orderDetails(int id) => "$orders/$id";

  static String markOrderAsDelivered(int id) => "$orders/$id/delivered";

  static String markOrderAsNotDelivered(int id) => "$orders/$id/not-delivered";
}
