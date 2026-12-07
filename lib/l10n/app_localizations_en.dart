// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get contactSupport => 'Contact support';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get ridersApp => 'Riders App';

  @override
  String get login => 'Login';

  @override
  String get loginSubtitle => 'Enter your account details to continue';

  @override
  String get password => 'Password';

  @override
  String get rememberMe => 'Remember me';

  @override
  String get passwordIsRequired => 'Password is required';

  @override
  String greeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get deliveryRider => 'Delivery rider';

  @override
  String get delivered => 'Delivered';

  @override
  String get inDelivery => 'In delivery';

  @override
  String get notDelivered => 'Not delivered';

  @override
  String get cancelled => 'Cancelled';

  @override
  String get totalOrders => 'Total orders';

  @override
  String get allOrders => 'All orders';

  @override
  String get finishedOrders => 'Finished';

  @override
  String filterWithCount(String label, int count) {
    return '$label ($count)';
  }

  @override
  String get searchOrdersHint => 'Search by order number or customer name';

  @override
  String get noOrders => 'No orders';

  @override
  String get noActiveOrdersDescription =>
      'The orders assigned to you will show here';

  @override
  String get noFinishedOrdersDescription =>
      'The orders you finished will show here';

  @override
  String get noSearchResults => 'No orders match your search';

  @override
  String get home => 'Home';

  @override
  String get orders => 'Orders';

  @override
  String get reports => 'Reports';

  @override
  String get account => 'Account';

  @override
  String get orderDetails => 'Order details';

  @override
  String get address => 'Address';

  @override
  String get openAddressOnMap => 'Open address on the map';

  @override
  String itemsCount(int count) {
    return '$count items';
  }

  @override
  String get orderValue => 'Order value';

  @override
  String get deliveryFee => 'Delivery fee';

  @override
  String get total => 'Total';

  @override
  String amountWithCurrency(String amount) {
    return '$amount EGP';
  }

  @override
  String distanceInKm(String distance) {
    return '$distance km';
  }

  @override
  String get notDeliveredReasonTitle => 'Reason for not delivering';

  @override
  String get chooseReason => 'Choose the reason';

  @override
  String get notDeliveredNoteHint => 'Write a detailed reason (optional)';

  @override
  String get confirm => 'Confirm';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get deliveredSuccessfully => 'Delivered successfully';

  @override
  String get orderStatusUpdated => 'The order\'s status was updated';

  @override
  String get backToOrders => 'Back to orders';

  @override
  String get callCustomer => 'Call the customer';

  @override
  String get notifications => 'Notifications';

  @override
  String get search => 'Search';

  @override
  String get retry => 'Retry';

  @override
  String get unknownError => 'Something went wrong, please try again';

  @override
  String get noInternetTitle => 'No internet connection';

  @override
  String get noInternetMessage =>
      'Check your internet connection and try again';

  @override
  String get couldNotOpenLink => 'Couldn\'t open the link';

  @override
  String get routeToCustomer => 'Route to customer';

  @override
  String get locatingYou => 'Finding your location...';

  @override
  String get findingRoute => 'Finding the best route...';

  @override
  String get arrivedAtCustomer => 'You have arrived at the customer\'s address';

  @override
  String get routeNotFound =>
      'Couldn\'t find a route to the customer\'s address';

  @override
  String durationInMinutes(String minutes) {
    return '$minutes min';
  }

  @override
  String durationInHoursAndMinutes(String hours, String minutes) {
    return '$hours h $minutes min';
  }

  @override
  String distanceInMeters(String distance) {
    return '$distance m';
  }

  @override
  String get showWholeRoute => 'Show the whole route';

  @override
  String get followMyLocation => 'Follow my location';

  @override
  String get openInGoogleMaps => 'Open in Google Maps';

  @override
  String get locationServiceDisabled =>
      'Location is turned off, turn it on so dispatch can follow your deliveries';

  @override
  String get locationPermissionDenied =>
      'Allow access to your location so dispatch can follow your deliveries';

  @override
  String get locationAccuracyDisabled =>
      'Google Location Accuracy is off, turn it on so dispatch can follow your deliveries';

  @override
  String get enableLocation => 'Turn on';

  @override
  String get enableLocationAccuracy => 'Turn on';

  @override
  String get allowLocationAccess => 'Allow';

  @override
  String get openSettings => 'Settings';

  @override
  String get locationSharingNotification =>
      'Your location is shared with dispatch while you work';

  @override
  String get username => 'Username';

  @override
  String get usernameIsRequired => 'Username is required';

  @override
  String get assigned => 'Awaiting pickup';

  @override
  String get pickedUp => 'Picked up';

  @override
  String get onTheWay => 'On the way';

  @override
  String get discount => 'Discount';

  @override
  String get tax => 'Tax';

  @override
  String get serviceFee => 'Service';

  @override
  String get amountToCollect => 'To collect';

  @override
  String get amountCollected => 'Collected';

  @override
  String collectedAmount(String amount) {
    return '$amount collected';
  }

  @override
  String get customerNote => 'Customer\'s note';

  @override
  String get notDeliveredRequiredNoteHint =>
      'Write a detailed reason (required)';

  @override
  String get logout => 'Log out';

  @override
  String get logoutConfirmationTitle => 'Log out?';

  @override
  String get logoutConfirmationMessage =>
      'You won\'t get new orders until you log in again';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get branch => 'Branch';

  @override
  String get todaySummary => 'Today\'s summary';

  @override
  String get currentOrders => 'Current orders';

  @override
  String get viewAll => 'View all';

  @override
  String get periodToday => 'Today';

  @override
  String get periodLast7Days => 'Last 7 days';

  @override
  String get periodThisMonth => 'This month';

  @override
  String get periodCustom => 'Other period';

  @override
  String dateRange(String from, String to) {
    return '$from - $to';
  }

  @override
  String statementRangeTooLong(int days) {
    return 'Choose a period of $days days at most';
  }

  @override
  String get collectedTotal => 'Collected';

  @override
  String get settledTotal => 'Settled';

  @override
  String get balanceToSettle => 'Still with you';

  @override
  String get collections => 'Collections';

  @override
  String get settlements => 'Settlements';

  @override
  String get noStatementRecords => 'Nothing in this period';

  @override
  String orderWithNumber(String number) {
    return 'Order #$number';
  }

  @override
  String get settlement => 'Settlement';

  @override
  String get accountStatement => 'Account statement';

  @override
  String get markAllAsRead => 'Mark all as read';

  @override
  String get noNotifications => 'No notifications';

  @override
  String get noNotificationsDescription =>
      'New orders assigned to you will show up here';
}
