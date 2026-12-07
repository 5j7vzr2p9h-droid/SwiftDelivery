/// The backend's driver app API (`DriverAppController`). Every request but [login] needs the driver's token,
/// which tells the server who the driver is, so no driver id is ever sent.
abstract final class ApiEndpoints {
  /// Set per brand with `--dart-define=BASE_URL=https://...`, keeping the trailing slash.
  static const String baseUrl = String.fromEnvironment(
      "BASE_URL",
      defaultValue: "https://api.swiftemenu.tech/API/DriverApp/"
    ),
    login = "login",
    logout = "logout",
    profile = "profile",
    /// Followed by the order's id for its details.
    orders = "orders",
    ordersStatistics = "orders/statistics",
    notDeliveredReasons = "orders/not-delivered-reasons",
    /// The rider's statement (orders, collections, settlements) between `fromUtc` and `toUtc`, 93 days at most.
    account = "account",
    /// Where the rider's location is sent periodically, so the dispatch follows them.
    riderLocation = "location",
    /// Where the device's Firebase Installation ID is registered for the logged in rider's notifications.
    device = "device",
    /// The rider's notifications, newest first, with their unread count.
    notifications = "notifications",
    /// Marks the given notifications of the rider as read.
    readNotifications = "notifications/read",
    /// Marks every notification of the rider as read.
    readAllNotifications = "notifications/read-all";

  static String orderDetails(int id) => "$orders/$id";

  static String markOrderAsDelivered(int id) => "$orders/$id/delivered";

  static String markOrderAsNotDelivered(int id) => "$orders/$id/not-delivered";
}
