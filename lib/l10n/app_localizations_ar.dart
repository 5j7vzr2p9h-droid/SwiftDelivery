// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get contactSupport => 'تواصل مع الدعم';

  @override
  String appVersion(String version) {
    return 'الإصدار $version';
  }

  @override
  String get ridersApp => 'تطبيق الطيارين';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get loginSubtitle => 'ادخل بيانات حسابك للمتابعة';

  @override
  String get password => 'كلمة المرور';

  @override
  String get rememberMe => 'تذكرني';

  @override
  String get passwordIsRequired => 'كلمة المرور مطلوبة';

  @override
  String greeting(String name) {
    return 'مرحباً، $name';
  }

  @override
  String get deliveryRider => 'طيار توصيل';

  @override
  String get delivered => 'تم التسليم';

  @override
  String get inDelivery => 'قيد التوصيل';

  @override
  String get notDelivered => 'لم يتم التسليم';

  @override
  String get cancelled => 'ملغي';

  @override
  String get totalOrders => 'إجمالي الطلبات';

  @override
  String get allOrders => 'كل الطلبات';

  @override
  String get finishedOrders => 'المنتهية';

  @override
  String filterWithCount(String label, int count) {
    return '$label ($count)';
  }

  @override
  String get searchOrdersHint => 'ابحث برقم الطلب أو اسم العميل';

  @override
  String get noOrders => 'لا توجد طلبات';

  @override
  String get noActiveOrdersDescription =>
      'ستظهر هنا الطلبات المسندة إليك للتوصيل';

  @override
  String get noFinishedOrdersDescription => 'ستظهر هنا الطلبات التي أنهيتها';

  @override
  String get noSearchResults => 'لا توجد نتائج مطابقة لبحثك';

  @override
  String get home => 'الرئيسية';

  @override
  String get orders => 'الطلبات';

  @override
  String get reports => 'التقارير';

  @override
  String get account => 'الحساب';

  @override
  String get orderDetails => 'تفاصيل الطلب';

  @override
  String get address => 'العنوان';

  @override
  String get openAddressOnMap => 'فتح العنوان على الخريطة';

  @override
  String itemsCount(int count) {
    return '$count صنف';
  }

  @override
  String get orderValue => 'قيمة الطلب';

  @override
  String get deliveryFee => 'رسوم التوصيل';

  @override
  String get total => 'الإجمالي';

  @override
  String amountWithCurrency(String amount) {
    return '$amount ج.م';
  }

  @override
  String distanceInKm(String distance) {
    return '$distance كم';
  }

  @override
  String get notDeliveredReasonTitle => 'سبب عدم التسليم';

  @override
  String get chooseReason => 'اختر السبب';

  @override
  String get notDeliveredNoteHint => 'اكتب سببًا تفصيليًا (اختياري)';

  @override
  String get confirm => 'تأكيد';

  @override
  String get cancel => 'إلغاء';

  @override
  String get close => 'إغلاق';

  @override
  String get deliveredSuccessfully => 'تم التسليم بنجاح';

  @override
  String get orderStatusUpdated => 'تم تحديث حالة الطلب';

  @override
  String get backToOrders => 'العودة إلى الطلبات';

  @override
  String get callCustomer => 'اتصال بالعميل';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get search => 'بحث';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get unknownError => 'حدث خطأ غير متوقع، حاول مرة أخرى';

  @override
  String get noInternetTitle => 'لا يوجد اتصال بالإنترنت';

  @override
  String get noInternetMessage => 'تحقق من اتصالك بالإنترنت وحاول مرة أخرى';

  @override
  String get couldNotOpenLink => 'تعذر فتح الرابط';

  @override
  String get routeToCustomer => 'الطريق إلى العميل';

  @override
  String get locatingYou => 'جاري تحديد موقعك...';

  @override
  String get findingRoute => 'جاري البحث عن أفضل طريق...';

  @override
  String get arrivedAtCustomer => 'وصلت إلى عنوان العميل';

  @override
  String get routeNotFound => 'تعذر إيجاد طريق إلى عنوان العميل';

  @override
  String durationInMinutes(String minutes) {
    return '$minutes د';
  }

  @override
  String durationInHoursAndMinutes(String hours, String minutes) {
    return '$hours س $minutes د';
  }

  @override
  String distanceInMeters(String distance) {
    return '$distance م';
  }

  @override
  String get showWholeRoute => 'عرض الطريق كاملًا';

  @override
  String get followMyLocation => 'تتبع موقعي';

  @override
  String get openInGoogleMaps => 'فتح في خرائط جوجل';

  @override
  String get locationServiceDisabled =>
      'خدمة الموقع متوقفة، فعّلها لتتمكن الإدارة من متابعة توصيلاتك';

  @override
  String get locationPermissionDenied =>
      'اسمح للتطبيق بالوصول إلى موقعك لتتمكن الإدارة من متابعة توصيلاتك';

  @override
  String get locationAccuracyDisabled =>
      'دقة الموقع من Google متوقفة، فعّلها لتتمكن الإدارة من متابعة توصيلاتك';

  @override
  String get enableLocation => 'تفعيل الموقع';

  @override
  String get enableLocationAccuracy => 'تفعيل الدقة';

  @override
  String get allowLocationAccess => 'السماح';

  @override
  String get openSettings => 'الإعدادات';

  @override
  String get locationSharingNotification =>
      'تتم مشاركة موقعك مع الإدارة أثناء العمل';

  @override
  String get username => 'اسم المستخدم';

  @override
  String get usernameIsRequired => 'اسم المستخدم مطلوب';

  @override
  String get assigned => 'بانتظار الاستلام';

  @override
  String get pickedUp => 'تم الاستلام';

  @override
  String get onTheWay => 'في الطريق';

  @override
  String get discount => 'الخصم';

  @override
  String get tax => 'الضريبة';

  @override
  String get serviceFee => 'الخدمة';

  @override
  String get amountToCollect => 'المطلوب تحصيله';

  @override
  String get amountCollected => 'تم تحصيل';

  @override
  String collectedAmount(String amount) {
    return 'تم تحصيل $amount';
  }

  @override
  String get customerNote => 'ملاحظة العميل';

  @override
  String get notDeliveredRequiredNoteHint => 'اكتب سببًا تفصيليًا (مطلوب)';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get logoutConfirmationTitle => 'تسجيل الخروج؟';

  @override
  String get logoutConfirmationMessage =>
      'لن تصلك الطلبات الجديدة حتى تسجل دخولك مرة أخرى';

  @override
  String get phoneNumber => 'رقم الهاتف';

  @override
  String get branch => 'الفرع';

  @override
  String get todaySummary => 'ملخص اليوم';

  @override
  String get currentOrders => 'الطلبات الحالية';

  @override
  String get viewAll => 'عرض الكل';

  @override
  String get periodToday => 'اليوم';

  @override
  String get periodLast7Days => 'آخر 7 أيام';

  @override
  String get periodThisMonth => 'هذا الشهر';

  @override
  String get periodCustom => 'فترة أخرى';

  @override
  String dateRange(String from, String to) {
    return '$from - $to';
  }

  @override
  String statementRangeTooLong(int days) {
    return 'اختر فترة لا تزيد عن $days يومًا';
  }

  @override
  String get collectedTotal => 'المحصّل';

  @override
  String get settledTotal => 'تمت تسويته';

  @override
  String get balanceToSettle => 'المتبقي معك';

  @override
  String get collections => 'التحصيلات';

  @override
  String get settlements => 'التسويات';

  @override
  String get noStatementRecords => 'لا يوجد شيء في هذه الفترة';

  @override
  String orderWithNumber(String number) {
    return 'طلب #$number';
  }

  @override
  String get settlement => 'تسوية';

  @override
  String get accountStatement => 'كشف الحساب';

  @override
  String get markAllAsRead => 'تحديد الكل كمقروء';

  @override
  String get noNotifications => 'لا توجد إشعارات';

  @override
  String get noNotificationsDescription =>
      'ستظهر هنا الطلبات الجديدة المسندة إليك';
}
