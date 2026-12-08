import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:white_label_delivery/core/entities/date_range_entity.dart';
import 'package:white_label_delivery/core/entities/device_position_entity.dart';
import 'package:white_label_delivery/core/entities/paginated_list_entity.dart';
import 'package:white_label_delivery/core/entities/push_notification_entity.dart';
import 'package:white_label_delivery/core/enums/location_access.dart';
import 'package:white_label_delivery/core/enums/order_status.dart';
import 'package:white_label_delivery/core/enums/orders_filter.dart';
import 'package:white_label_delivery/core/errors/failures.dart';
import 'package:white_label_delivery/core/services/location_service.dart';
import 'package:white_label_delivery/core/services/push_notifications_service.dart';
import 'package:white_label_delivery/features/auth/domain/repositories/auth_repository.dart';
import 'package:white_label_delivery/features/notifications/domain/entities/notification_entity.dart';
import 'package:white_label_delivery/features/notifications/domain/entities/notifications_page_entity.dart';
import 'package:white_label_delivery/features/notifications/domain/entities/notifications_read_result_entity.dart';
import 'package:white_label_delivery/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:white_label_delivery/features/orders/domain/entities/delivery_address_entity.dart';
import 'package:white_label_delivery/features/orders/domain/entities/delivery_result_entity.dart';
import 'package:white_label_delivery/features/orders/domain/entities/not_delivered_reason_entity.dart';
import 'package:white_label_delivery/features/orders/domain/entities/order_details_entity.dart';
import 'package:white_label_delivery/features/orders/domain/entities/order_entity.dart';
import 'package:white_label_delivery/features/orders/domain/entities/orders_statistics_entity.dart';
import 'package:white_label_delivery/features/orders/domain/repositories/orders_repository.dart';
import 'package:white_label_delivery/features/profile/domain/entities/rider_entity.dart';
import 'package:white_label_delivery/features/profile/domain/repositories/profile_repository.dart';
import 'package:white_label_delivery/features/reports/domain/entities/account_statement_entity.dart';
import 'package:white_label_delivery/features/reports/domain/entities/statement_order_entity.dart';
import 'package:white_label_delivery/features/reports/domain/entities/statement_transaction_entity.dart';
import 'package:white_label_delivery/features/reports/domain/repositories/reports_repository.dart';
import 'package:white_label_delivery/features/tracking/domain/repositories/tracking_repository.dart';

/// The made-up rider, orders and money shown in the store's screenshots.
abstract final class SampleData {
  static const RiderEntity rider = RiderEntity(
    name: "أحمد محمود",
    phone: "01012345678",
    branchName: "فرع مدينة نصر",
    imageUrl: null
  );

  static OrderEntity _order(
    int id,
    String number,
    OrderStatus status,
    String customer,
    String address,
    double total,
    {double? amountDue, bool canDeliver = true, String? note}
  ) => OrderEntity(
    id: id,
    number: number,
    status: status,
    customerName: customer,
    customerPhone: "0100${(1234567 + id * 7919).toString().padLeft(7, '0')}",
    address: DeliveryAddressEntity(description: address, latitude: 30.05, longitude: 31.33),
    total: total,
    amountDue: amountDue ?? (status == .delivered ? 0.0 : total),
    deliveryFee: 25.0,
    canDeliver: canDeliver && status.isActive,
    stateHint: null,
    note: note
  );

  static final List<OrderEntity> activeOrders = <OrderEntity>[
    _order(1, "3587", .onTheWay, "محمد عبد الرحمن", "15 شارع عباس العقاد، مدينة نصر، الدور الرابع", 385.0),
    _order(2, "3591", .pickedUp, "سارة إبراهيم", "8 شارع مكرم عبيد، المنطقة السادسة", 240.0, amountDue: 0.0),
    _order(3, "3594", .assigned, "يوسف حسن", "22 شارع الطيران، أمام النادي الأهلي", 515.0, canDeliver: false),
    _order(4, "3598", .assigned, "منى خالد", "5 شارع ذاكر حسين، الحي السابع", 170.0, canDeliver: false)
  ];

  static final List<OrderEntity> finishedOrders = <OrderEntity>[
    _order(11, "3571", .delivered, "عمر فاروق", "40 شارع مصطفى النحاس", 290.0),
    _order(12, "3566", .delivered, "نورهان سمير", "3 شارع أحمد فخري", 455.0),
    _order(13, "3560", .notDelivered, "كريم عادل", "17 شارع يوسف عباس", 210.0),
    _order(14, "3552", .delivered, "هبة مصطفى", "9 شارع الطيران", 330.0),
    _order(15, "3549", .cancelled, "إسلام رضا", "12 شارع حسن المأمون", 180.0),
    _order(16, "3541", .delivered, "رنا وليد", "26 شارع الثورة", 265.0)
  ];

  static final List<OrderEntity> allOrders = <OrderEntity>[...activeOrders, ...finishedOrders];

  static OrderDetailsEntity details(int id){
    final OrderEntity order = allOrders.firstWhere((OrderEntity order) => order.id == id);
    return OrderDetailsEntity(
      id: order.id,
      number: order.number,
      status: order.status,
      customerName: order.customerName,
      customerPhone: order.customerPhone,
      address: order.address,
      total: order.total,
      amountDue: order.amountDue,
      deliveryFee: order.deliveryFee,
      canDeliver: order.canDeliver,
      stateHint: null,
      note: "من فضلك اتصل قبل الوصول بخمس دقائق",
      items: const <OrderItemEntity>[
        OrderItemEntity(name: "وجبة برجر دبل تشيز", quantity: 2, note: "بدون بصل"),
        OrderItemEntity(name: "بطاطس مقلية كبيرة", quantity: 1, note: null),
        OrderItemEntity(name: "مشروب غازي", quantity: 2, note: null)
      ],
      subtotal: 340.0,
      discount: 20.0,
      tax: 40.0,
      serviceFee: 0.0
    );
  }

  static DateTime _at(int daysAgo, int hour, int minute){
    final DateTime now = DateTime.now();
    return DateTime(now.year, now.month, now.day - daysAgo, hour, minute);
  }

  static AccountStatementEntity statement(DateRangeEntity range){
    final bool isToday = range.daysCount == 1;
    final List<StatementOrderEntity> orders = <StatementOrderEntity>[
      for(final (int index, OrderEntity order) in finishedOrders.indexed)
        StatementOrderEntity(
          id: order.id,
          number: order.number,
          status: order.status,
          total: order.total,
          collectedAmount: order.status == .delivered ? order.total : 0.0,
          deliveryFee: order.deliveryFee,
          date: _at(isToday ? 0 : index ~/ 2, 14 - index, 10 + index * 7)
        ),
      if(!isToday)
        for(int index = 0; index < 18; index++)
          StatementOrderEntity(
            id: null,
            number: "${3530 - index * 3}",
            status: index % 7 == 3 ? .notDelivered : .delivered,
            total: 180.0 + (index * 37) % 260,
            collectedAmount: index % 7 == 3 ? 0.0 : 180.0 + (index * 37) % 260,
            deliveryFee: 25.0,
            date: _at(3 + index ~/ 4, 20 - index % 8, 5 + index)
          )
    ];
    final List<StatementTransactionEntity> collections = <StatementTransactionEntity>[
      for(final StatementOrderEntity order in orders)
        if(order.collectedAmount > 0)
          StatementTransactionEntity(amount: order.collectedAmount, date: order.date, orderNumber: order.number, note: null)
    ];
    final List<StatementTransactionEntity> settlements = <StatementTransactionEntity>[
      StatementTransactionEntity(amount: isToday ? 600.0 : 4200.0, date: _at(0, 11, 30), orderNumber: null, note: "تسوية نقدية مع الفرع"),
      if(!isToday)
        StatementTransactionEntity(amount: 1500.0, date: _at(4, 22, 15), orderNumber: null, note: null)
    ];
    final double collected = collections.fold<double>(0.0, (double sum, StatementTransactionEntity item) => sum + item.amount);
    final double settled = settlements.fold<double>(0.0, (double sum, StatementTransactionEntity item) => sum + item.amount);
    return AccountStatementEntity(
      orders: orders,
      collections: collections,
      settlements: settlements,
      collectedAmount: collected,
      settledAmount: settled,
      deliveryFees: orders.length * 25.0,
      balance: collected - settled
    );
  }

  static final List<NotificationEntity> notifications = <NotificationEntity>[
    NotificationEntity(
      id: 1, eventType: "assigned", orderId: 4, title: "طلب جديد #3598",
      body: "تم إسناد طلب جديد إليك، العميل منى خالد", createdAt: _at(0, 15, 2), isRead: false
    ),
    NotificationEntity(
      id: 2, eventType: "assigned", orderId: 3, title: "طلب جديد #3594",
      body: "تم إسناد طلب جديد إليك، العميل يوسف حسن", createdAt: _at(0, 14, 48), isRead: false
    )
  ];
}

final class SampleOrdersRepository implements OrdersRepository {
  @override
  Future<Either<Failure, PaginatedListEntity<OrderEntity>>> getOrders({
    required OrdersFilter filter,
    required String searchQuery,
    required int pageIndex,
    required int pageSize
  }) async{
    final List<OrderEntity> orders = switch(filter){
      .active => SampleData.activeOrders,
      .finished => SampleData.finishedOrders
    };
    return Right(PaginatedListEntity<OrderEntity>(
      pageIndex: pageIndex,
      pageSize: pageSize,
      count: orders.length,
      items: orders.take(pageSize).toList()
    ));
  }

  @override
  Future<Either<Failure, OrdersStatisticsEntity>> getOrdersStatistics() async
  => Right(OrdersStatisticsEntity(
    deliveredCount: 4,
    inDeliveryCount: 2,
    activeCount: SampleData.activeOrders.length,
    totalCount: SampleData.allOrders.length
  ));

  @override
  Future<Either<Failure, OrderDetailsEntity>> getOrderDetails(int id) async => Right(SampleData.details(id));

  @override
  Future<Either<Failure, DeliveryResultEntity>> markAsDelivered({required int id, required String requestId}) async
  => Right(DeliveryResultEntity(collectedAmount: SampleData.details(id).amountDue));

  @override
  Future<Either<Failure, OrderEntity>> markAsNotDelivered({required int id, required int reasonId, required String note}) async
  => Right(SampleData.details(id));

  @override
  Future<Either<Failure, List<NotDeliveredReasonEntity>>> getNotDeliveredReasons() async
  => const Right(<NotDeliveredReasonEntity>[
    NotDeliveredReasonEntity(id: 1, name: "العميل لا يرد", isNoteRequired: false),
    NotDeliveredReasonEntity(id: 2, name: "العنوان غير صحيح", isNoteRequired: false),
    NotDeliveredReasonEntity(id: 3, name: "سبب آخر", isNoteRequired: true)
  ]);
}

final class SampleProfileRepository implements ProfileRepository {
  @override
  Future<Either<Failure, RiderEntity>> getProfile() async => const Right(SampleData.rider);
}

final class SampleReportsRepository implements ReportsRepository {
  @override
  Future<Either<Failure, AccountStatementEntity>> getAccountStatement(DateRangeEntity range) async
  => Right(SampleData.statement(range));
}

final class SampleNotificationsRepository implements NotificationsRepository {
  @override
  Future<Either<Failure, Unit>> registerDevice(String fid) async => const Right(unit);

  @override
  Future<Either<Failure, NotificationsPageEntity>> getNotifications({required int pageIndex, required int pageSize}) async
  => Right(NotificationsPageEntity(
    pageIndex: pageIndex,
    pageSize: pageSize,
    count: SampleData.notifications.length,
    items: SampleData.notifications.take(pageSize).toList(),
    unread: 2
  ));

  @override
  Future<Either<Failure, NotificationsReadResultEntity>> markAsRead(List<int> ids) async
  => const Right(NotificationsReadResultEntity(marked: 0, unread: 2));

  @override
  Future<Either<Failure, NotificationsReadResultEntity>> markAllAsRead() async
  => const Right(NotificationsReadResultEntity(marked: 2, unread: 0));
}

final class SampleTrackingRepository implements TrackingRepository {
  @override
  Future<Either<Failure, Unit>> sendLocation(DevicePositionEntity position) async => const Right(unit);
}

final class SampleAuthRepository implements AuthRepository {
  @override
  Future<Either<Failure, Unit>> login({required String username, required String password, required bool rememberMe}) async
  => const Right(unit);

  @override
  Future<Either<Failure, Unit>> logout() async => const Right(unit);
}

/// Never answers, so the tracking stays quiet and its banner hidden, as when the location is shared.
final class SampleLocationService implements LocationService {
  @override
  Future<LocationAccess> requestAccess() => Completer<LocationAccess>().future;

  @override
  Future<LocationAccess> checkAccess() async => .granted;

  @override
  Future<LocationAccess> accessAfter(Object error) async => .granted;

  @override
  Stream<DevicePositionEntity> get positions => const Stream<DevicePositionEntity>.empty();

  @override
  DevicePositionEntity? get lastPosition => null;

  @override
  Future<bool> resolve(LocationAccess access) async => true;
}

final class SamplePushNotificationsService implements PushNotificationsService {
  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<String?> register() async => null;

  @override
  Stream<String> get registrations => const Stream<String>.empty();

  @override
  Stream<PushNotificationEntity> get received => const Stream<PushNotificationEntity>.empty();

  @override
  Stream<PushNotificationEntity> get opened => const Stream<PushNotificationEntity>.empty();

  @override
  bool get isShownWhileOpen => true;

  @override
  Future<void> unregister() async{}
}
