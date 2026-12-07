import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @privacyPolicy.
  ///
  /// In ar, this message translates to:
  /// **'سياسة الخصوصية'**
  String get privacyPolicy;

  /// No description provided for @contactSupport.
  ///
  /// In ar, this message translates to:
  /// **'تواصل مع الدعم'**
  String get contactSupport;

  /// No description provided for @appVersion.
  ///
  /// In ar, this message translates to:
  /// **'الإصدار {version}'**
  String appVersion(String version);

  /// No description provided for @ridersApp.
  ///
  /// In ar, this message translates to:
  /// **'تطبيق الطيارين'**
  String get ridersApp;

  /// No description provided for @login.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get login;

  /// No description provided for @loginSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'ادخل بيانات حسابك للمتابعة'**
  String get loginSubtitle;

  /// No description provided for @password.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور'**
  String get password;

  /// No description provided for @rememberMe.
  ///
  /// In ar, this message translates to:
  /// **'تذكرني'**
  String get rememberMe;

  /// No description provided for @passwordIsRequired.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور مطلوبة'**
  String get passwordIsRequired;

  /// No description provided for @greeting.
  ///
  /// In ar, this message translates to:
  /// **'مرحباً، {name}'**
  String greeting(String name);

  /// No description provided for @deliveryRider.
  ///
  /// In ar, this message translates to:
  /// **'طيار توصيل'**
  String get deliveryRider;

  /// No description provided for @delivered.
  ///
  /// In ar, this message translates to:
  /// **'تم التسليم'**
  String get delivered;

  /// No description provided for @inDelivery.
  ///
  /// In ar, this message translates to:
  /// **'قيد التوصيل'**
  String get inDelivery;

  /// No description provided for @notDelivered.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم التسليم'**
  String get notDelivered;

  /// No description provided for @cancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغي'**
  String get cancelled;

  /// No description provided for @totalOrders.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي الطلبات'**
  String get totalOrders;

  /// No description provided for @allOrders.
  ///
  /// In ar, this message translates to:
  /// **'كل الطلبات'**
  String get allOrders;

  /// No description provided for @finishedOrders.
  ///
  /// In ar, this message translates to:
  /// **'المنتهية'**
  String get finishedOrders;

  /// No description provided for @filterWithCount.
  ///
  /// In ar, this message translates to:
  /// **'{label} ({count})'**
  String filterWithCount(String label, int count);

  /// No description provided for @searchOrdersHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث برقم الطلب أو اسم العميل'**
  String get searchOrdersHint;

  /// No description provided for @noOrders.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طلبات'**
  String get noOrders;

  /// No description provided for @noActiveOrdersDescription.
  ///
  /// In ar, this message translates to:
  /// **'ستظهر هنا الطلبات المسندة إليك للتوصيل'**
  String get noActiveOrdersDescription;

  /// No description provided for @noFinishedOrdersDescription.
  ///
  /// In ar, this message translates to:
  /// **'ستظهر هنا الطلبات التي أنهيتها'**
  String get noFinishedOrdersDescription;

  /// No description provided for @noSearchResults.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نتائج مطابقة لبحثك'**
  String get noSearchResults;

  /// No description provided for @home.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get home;

  /// No description provided for @orders.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات'**
  String get orders;

  /// No description provided for @reports.
  ///
  /// In ar, this message translates to:
  /// **'التقارير'**
  String get reports;

  /// No description provided for @account.
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get account;

  /// No description provided for @orderDetails.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الطلب'**
  String get orderDetails;

  /// No description provided for @address.
  ///
  /// In ar, this message translates to:
  /// **'العنوان'**
  String get address;

  /// No description provided for @openAddressOnMap.
  ///
  /// In ar, this message translates to:
  /// **'فتح العنوان على الخريطة'**
  String get openAddressOnMap;

  /// No description provided for @itemsCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} صنف'**
  String itemsCount(int count);

  /// No description provided for @orderValue.
  ///
  /// In ar, this message translates to:
  /// **'قيمة الطلب'**
  String get orderValue;

  /// No description provided for @deliveryFee.
  ///
  /// In ar, this message translates to:
  /// **'رسوم التوصيل'**
  String get deliveryFee;

  /// No description provided for @total.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي'**
  String get total;

  /// No description provided for @amountWithCurrency.
  ///
  /// In ar, this message translates to:
  /// **'{amount} ج.م'**
  String amountWithCurrency(String amount);

  /// No description provided for @distanceInKm.
  ///
  /// In ar, this message translates to:
  /// **'{distance} كم'**
  String distanceInKm(String distance);

  /// No description provided for @notDeliveredReasonTitle.
  ///
  /// In ar, this message translates to:
  /// **'سبب عدم التسليم'**
  String get notDeliveredReasonTitle;

  /// No description provided for @chooseReason.
  ///
  /// In ar, this message translates to:
  /// **'اختر السبب'**
  String get chooseReason;

  /// No description provided for @notDeliveredNoteHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب سببًا تفصيليًا (اختياري)'**
  String get notDeliveredNoteHint;

  /// No description provided for @confirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get confirm;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get close;

  /// No description provided for @deliveredSuccessfully.
  ///
  /// In ar, this message translates to:
  /// **'تم التسليم بنجاح'**
  String get deliveredSuccessfully;

  /// No description provided for @orderStatusUpdated.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث حالة الطلب'**
  String get orderStatusUpdated;

  /// No description provided for @backToOrders.
  ///
  /// In ar, this message translates to:
  /// **'العودة إلى الطلبات'**
  String get backToOrders;

  /// No description provided for @callCustomer.
  ///
  /// In ar, this message translates to:
  /// **'اتصال بالعميل'**
  String get callCustomer;

  /// No description provided for @notifications.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get notifications;

  /// No description provided for @search.
  ///
  /// In ar, this message translates to:
  /// **'بحث'**
  String get search;

  /// No description provided for @retry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get retry;

  /// No description provided for @unknownError.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ غير متوقع، حاول مرة أخرى'**
  String get unknownError;

  /// No description provided for @noInternetTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال بالإنترنت'**
  String get noInternetTitle;

  /// No description provided for @noInternetMessage.
  ///
  /// In ar, this message translates to:
  /// **'تحقق من اتصالك بالإنترنت وحاول مرة أخرى'**
  String get noInternetMessage;

  /// No description provided for @couldNotOpenLink.
  ///
  /// In ar, this message translates to:
  /// **'تعذر فتح الرابط'**
  String get couldNotOpenLink;

  /// No description provided for @routeToCustomer.
  ///
  /// In ar, this message translates to:
  /// **'الطريق إلى العميل'**
  String get routeToCustomer;

  /// No description provided for @locatingYou.
  ///
  /// In ar, this message translates to:
  /// **'جاري تحديد موقعك...'**
  String get locatingYou;

  /// No description provided for @findingRoute.
  ///
  /// In ar, this message translates to:
  /// **'جاري البحث عن أفضل طريق...'**
  String get findingRoute;

  /// No description provided for @arrivedAtCustomer.
  ///
  /// In ar, this message translates to:
  /// **'وصلت إلى عنوان العميل'**
  String get arrivedAtCustomer;

  /// No description provided for @routeNotFound.
  ///
  /// In ar, this message translates to:
  /// **'تعذر إيجاد طريق إلى عنوان العميل'**
  String get routeNotFound;

  /// No description provided for @durationInMinutes.
  ///
  /// In ar, this message translates to:
  /// **'{minutes} د'**
  String durationInMinutes(String minutes);

  /// No description provided for @durationInHoursAndMinutes.
  ///
  /// In ar, this message translates to:
  /// **'{hours} س {minutes} د'**
  String durationInHoursAndMinutes(String hours, String minutes);

  /// No description provided for @distanceInMeters.
  ///
  /// In ar, this message translates to:
  /// **'{distance} م'**
  String distanceInMeters(String distance);

  /// No description provided for @showWholeRoute.
  ///
  /// In ar, this message translates to:
  /// **'عرض الطريق كاملًا'**
  String get showWholeRoute;

  /// No description provided for @followMyLocation.
  ///
  /// In ar, this message translates to:
  /// **'تتبع موقعي'**
  String get followMyLocation;

  /// No description provided for @openInGoogleMaps.
  ///
  /// In ar, this message translates to:
  /// **'فتح في خرائط جوجل'**
  String get openInGoogleMaps;

  /// No description provided for @locationServiceDisabled.
  ///
  /// In ar, this message translates to:
  /// **'خدمة الموقع متوقفة، فعّلها لتتمكن الإدارة من متابعة توصيلاتك'**
  String get locationServiceDisabled;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In ar, this message translates to:
  /// **'اسمح للتطبيق بالوصول إلى موقعك لتتمكن الإدارة من متابعة توصيلاتك'**
  String get locationPermissionDenied;

  /// No description provided for @locationAccuracyDisabled.
  ///
  /// In ar, this message translates to:
  /// **'دقة الموقع من Google متوقفة، فعّلها لتتمكن الإدارة من متابعة توصيلاتك'**
  String get locationAccuracyDisabled;

  /// No description provided for @enableLocation.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل الموقع'**
  String get enableLocation;

  /// No description provided for @enableLocationAccuracy.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل الدقة'**
  String get enableLocationAccuracy;

  /// No description provided for @allowLocationAccess.
  ///
  /// In ar, this message translates to:
  /// **'السماح'**
  String get allowLocationAccess;

  /// No description provided for @openSettings.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get openSettings;

  /// No description provided for @locationSharingNotification.
  ///
  /// In ar, this message translates to:
  /// **'تتم مشاركة موقعك مع الإدارة أثناء العمل'**
  String get locationSharingNotification;

  /// No description provided for @username.
  ///
  /// In ar, this message translates to:
  /// **'اسم المستخدم'**
  String get username;

  /// No description provided for @usernameIsRequired.
  ///
  /// In ar, this message translates to:
  /// **'اسم المستخدم مطلوب'**
  String get usernameIsRequired;

  /// No description provided for @assigned.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار الاستلام'**
  String get assigned;

  /// No description provided for @pickedUp.
  ///
  /// In ar, this message translates to:
  /// **'تم الاستلام'**
  String get pickedUp;

  /// No description provided for @onTheWay.
  ///
  /// In ar, this message translates to:
  /// **'في الطريق'**
  String get onTheWay;

  /// No description provided for @discount.
  ///
  /// In ar, this message translates to:
  /// **'الخصم'**
  String get discount;

  /// No description provided for @tax.
  ///
  /// In ar, this message translates to:
  /// **'الضريبة'**
  String get tax;

  /// No description provided for @serviceFee.
  ///
  /// In ar, this message translates to:
  /// **'الخدمة'**
  String get serviceFee;

  /// No description provided for @amountToCollect.
  ///
  /// In ar, this message translates to:
  /// **'المطلوب تحصيله'**
  String get amountToCollect;

  /// No description provided for @amountCollected.
  ///
  /// In ar, this message translates to:
  /// **'تم تحصيل'**
  String get amountCollected;

  /// No description provided for @collectedAmount.
  ///
  /// In ar, this message translates to:
  /// **'تم تحصيل {amount}'**
  String collectedAmount(String amount);

  /// No description provided for @customerNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة العميل'**
  String get customerNote;

  /// No description provided for @notDeliveredRequiredNoteHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب سببًا تفصيليًا (مطلوب)'**
  String get notDeliveredRequiredNoteHint;

  /// No description provided for @logout.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get logout;

  /// No description provided for @logoutConfirmationTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج؟'**
  String get logoutConfirmationTitle;

  /// No description provided for @logoutConfirmationMessage.
  ///
  /// In ar, this message translates to:
  /// **'لن تصلك الطلبات الجديدة حتى تسجل دخولك مرة أخرى'**
  String get logoutConfirmationMessage;

  /// No description provided for @phoneNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف'**
  String get phoneNumber;

  /// No description provided for @branch.
  ///
  /// In ar, this message translates to:
  /// **'الفرع'**
  String get branch;

  /// No description provided for @todaySummary.
  ///
  /// In ar, this message translates to:
  /// **'ملخص اليوم'**
  String get todaySummary;

  /// No description provided for @currentOrders.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات الحالية'**
  String get currentOrders;

  /// No description provided for @viewAll.
  ///
  /// In ar, this message translates to:
  /// **'عرض الكل'**
  String get viewAll;

  /// No description provided for @periodToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get periodToday;

  /// No description provided for @periodLast7Days.
  ///
  /// In ar, this message translates to:
  /// **'آخر 7 أيام'**
  String get periodLast7Days;

  /// No description provided for @periodThisMonth.
  ///
  /// In ar, this message translates to:
  /// **'هذا الشهر'**
  String get periodThisMonth;

  /// No description provided for @periodCustom.
  ///
  /// In ar, this message translates to:
  /// **'فترة أخرى'**
  String get periodCustom;

  /// No description provided for @dateRange.
  ///
  /// In ar, this message translates to:
  /// **'{from} - {to}'**
  String dateRange(String from, String to);

  /// No description provided for @statementRangeTooLong.
  ///
  /// In ar, this message translates to:
  /// **'اختر فترة لا تزيد عن {days} يومًا'**
  String statementRangeTooLong(int days);

  /// No description provided for @collectedTotal.
  ///
  /// In ar, this message translates to:
  /// **'المحصّل'**
  String get collectedTotal;

  /// No description provided for @settledTotal.
  ///
  /// In ar, this message translates to:
  /// **'تمت تسويته'**
  String get settledTotal;

  /// No description provided for @balanceToSettle.
  ///
  /// In ar, this message translates to:
  /// **'المتبقي معك'**
  String get balanceToSettle;

  /// No description provided for @collections.
  ///
  /// In ar, this message translates to:
  /// **'التحصيلات'**
  String get collections;

  /// No description provided for @settlements.
  ///
  /// In ar, this message translates to:
  /// **'التسويات'**
  String get settlements;

  /// No description provided for @noStatementRecords.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد شيء في هذه الفترة'**
  String get noStatementRecords;

  /// No description provided for @orderWithNumber.
  ///
  /// In ar, this message translates to:
  /// **'طلب #{number}'**
  String orderWithNumber(String number);

  /// No description provided for @settlement.
  ///
  /// In ar, this message translates to:
  /// **'تسوية'**
  String get settlement;

  /// No description provided for @accountStatement.
  ///
  /// In ar, this message translates to:
  /// **'كشف الحساب'**
  String get accountStatement;

  /// No description provided for @markAllAsRead.
  ///
  /// In ar, this message translates to:
  /// **'تحديد الكل كمقروء'**
  String get markAllAsRead;

  /// No description provided for @noNotifications.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد إشعارات'**
  String get noNotifications;

  /// No description provided for @noNotificationsDescription.
  ///
  /// In ar, this message translates to:
  /// **'ستظهر هنا الطلبات الجديدة المسندة إليك'**
  String get noNotificationsDescription;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
