import 'dart:math';

import 'package:dartz/dartz.dart';

import '../core/enums/order_status.dart';
import '../core/enums/orders_filter.dart';
import '../core/errors/exceptions.dart';
import '../core/models/paginated_list_model.dart';
import '../features/orders/data/datasources/orders_remote_datasource.dart';
import '../features/orders/data/models/not_delivered_reason_model.dart';
import '../features/orders/data/models/order_details_model.dart';
import '../features/orders/data/models/order_model.dart';
import '../features/orders/data/models/orders_statistics_model.dart';
import 'fake_data_config.dart';

/// Kept in memory, so marking an order as delivered or not moves it to the finished orders
/// and updates the statistics, until the app is restarted.
final class FakeOrdersRemoteDatasource implements OrdersRemoteDatasource{
  final List<_FakeOrder> _orders = _generateOrders();

  @override
  Future<PaginatedListModel<OrderModel>> getOrders({
    required OrdersFilter filter,
    required String searchQuery,
    required int pageIndex,
    required int pageSize
  }) async{
    await simulateLatency();
    final String query = searchQuery.trim().toLowerCase();
    final List<_FakeOrder> matches = _orders.where((_FakeOrder order)
      => (filter == .active) == order.status.isActive && order.matches(query)
    ).toList();
    return PaginatedListModel<OrderModel>(
      pageIndex: pageIndex,
      pageSize: pageSize,
      count: matches.length,
      items: matches.skip(pageIndex * pageSize).take(pageSize)
        .map<OrderModel>((_FakeOrder order) => order.toModel()).toList()
    );
  }

  @override
  Future<OrdersStatisticsModel> getOrdersStatistics() async{
    await simulateLatency();
    return OrdersStatisticsModel(
      deliveredCount: _orders.where((_FakeOrder order) => order.status == .delivered).length,
      inDeliveryCount: _orders.where((_FakeOrder order) => order.status == .inDelivery).length,
      totalCount: _orders.length
    );
  }

  @override
  Future<OrderDetailsModel> getOrderDetails(int id) async{
    await simulateLatency();
    return _find(id).toDetailsModel();
  }

  @override
  Future<Unit> markAsPickedUp(int id) async => unit;

  @override
  Future<Unit> markAsOnTheWay(int id) async => unit;

  @override
  Future<Unit> markAsDelivered(int id) async{
    await simulateLatency();
    _finish(id, .delivered);
    return unit;
  }

  @override
  Future<Unit> markAsNotDelivered({
    required int id,
    required int reasonId,
    required String note
  }) async{
    await simulateLatency();
    if(!_notDeliveredReasons.any((NotDeliveredReasonModel reason) => reason.id == reasonId))
      throw const ServerException("سبب غير معروف");
    _finish(id, .notDelivered);
    return unit;
  }

  @override
  Future<List<NotDeliveredReasonModel>> getNotDeliveredReasons() async{
    await simulateLatency();
    return _notDeliveredReasons;
  }

  _FakeOrder _find(int id){
    for(final _FakeOrder order in _orders)
      if(order.id == id)
        return order;
    throw const ServerException("الطلب غير موجود");
  }

  void _finish(int id, OrderStatus status){
    final _FakeOrder order = _find(id);
    // As the backend is expected to refuse it.
    if(!order.status.isActive)
      throw const ServerException("تم إنهاء هذا الطلب بالفعل");
    order.status = status;
  }
}

const List<NotDeliveredReasonModel> _notDeliveredReasons = <NotDeliveredReasonModel>[
  NotDeliveredReasonModel(id: 1, name: "العميل لا يرد على الهاتف"),
  NotDeliveredReasonModel(id: 2, name: "العنوان غير صحيح"),
  NotDeliveredReasonModel(id: 3, name: "العميل رفض استلام الطلب"),
  NotDeliveredReasonModel(id: 4, name: "العميل غير موجود بالعنوان"),
  NotDeliveredReasonModel(id: 5, name: "أخرى")
];

final class _FakeOrder{
  final int id;
  OrderStatus status;
  final String customerName, customerPhone, address;
  final double? latitude, longitude, distanceInKm;
  final List<OrderItemModel> items;
  final double subtotal, deliveryFee;

  _FakeOrder({
    required this.id,
    required this.status,
    required this.customerName,
    required this.customerPhone,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.distanceInKm,
    required this.items,
    required this.subtotal,
    required this.deliveryFee
  });

  String get number => "${10240 + id}";

  double get total => subtotal + deliveryFee;

  bool matches(String query)
  => query.isEmpty
    || number.contains(query)
    || customerName.toLowerCase().contains(query)
    || customerPhone.contains(query);

  OrderModel toModel() => OrderModel(
    id: id,
    number: number,
    status: status,
    customerName: customerName,
    customerPhone: customerPhone,
    address: address,
    distanceInKm: distanceInKm,
    total: total
  );

  OrderDetailsModel toDetailsModel() => OrderDetailsModel(
    id: id,
    number: number,
    status: status,
    customerName: customerName,
    customerPhone: customerPhone,
    address: DeliveryAddressModel(description: address, latitude: latitude, longitude: longitude),
    items: items,
    subtotal: subtotal,
    deliveryFee: deliveryFee,
    total: total
  );
}

/// 26 orders on their way, more than a page of the orders tab, so loading more is seen too,
/// then finished ones of each status. Seeded, so the same data comes on every launch.
List<_FakeOrder> _generateOrders(){
  const int activeCount = 26, finishedCount = 18;
  const List<String> names = <String>[
    "محمد علي", "سارة أحمد", "مصطفى حسن", "نورهان خالد", "يوسف إبراهيم",
    "منة الله سمير", "عمر عبد الرحمن", "هبة مصطفى", "كريم السيد", "ريم طارق",
    "Ahmed Samir", "Mariam Adel"
  ];
  const List<String> phonePrefixes = <String>["010", "011", "012", "015"];
  const List<(String, double, double)> places = <(String, double, double)>[
    ("15 شارع التحرير، الدقي، الجيزة", 30.0385, 31.2118),
    ("شارع عباس العقاد، مدينة نصر، القاهرة", 30.0566, 31.3408),
    ("22 شارع 9، المعادي، القاهرة", 29.9602, 31.2569),
    ("ميدان الحجاز، مصر الجديدة، القاهرة", 30.0989, 31.3366),
    ("شارع جامعة الدول العربية، المهندسين، الجيزة", 30.0563, 31.2003),
    ("التجمع الخامس، شارع التسعين الشمالي، القاهرة الجديدة", 30.0285, 31.4720),
    ("8 شارع شبرا، شبرا، القاهرة", 30.0711, 31.2445),
    ("الحي السابع، الشيخ زايد، الجيزة", 30.0436, 30.9765)
  ];
  const List<(String, double)> products = <(String, double)>[
    ("وجبة برجر كلاسيك", 145), ("بيتزا مارجريتا كبيرة", 210), ("علبة بيبسي", 20),
    ("بطاطس مقلية", 45), ("سلطة سيزر", 85), ("وجبة شاورما فراخ", 120),
    ("مياه معدنية 1.5 لتر", 12), ("كيكة شوكولاتة", 95), ("قهوة لاتيه", 60)
  ];
  const List<OrderStatus> finishedStatuses = <OrderStatus>[
    .delivered, .delivered, .delivered, .delivered, .notDelivered, .cancelled
  ];

  final Random random = Random(7);
  return List<_FakeOrder>.generate(activeCount + finishedCount, (int index){
    final (String address, double latitude, double longitude) = places[random.nextInt(places.length)];
    // Some customers don't pin their location, so the address is searched for on the map instead.
    final bool isPinned = random.nextInt(4) != 0;

    final List<(String, double)> pickedProducts = (products.toList()..shuffle(random)).take(1 + random.nextInt(4)).toList();
    final List<int> quantities = pickedProducts.map<int>((_) => 1 + random.nextInt(3)).toList();
    double subtotal = 0;
    for(int i = 0; i < pickedProducts.length; i++)
      subtotal += pickedProducts[i].$2 * quantities[i];

    final int id = activeCount + finishedCount - index;
    return _FakeOrder(
      // Newest first, as the backend is expected to sort them.
      id: id,
      status: index < activeCount ? .inDelivery : finishedStatuses[random.nextInt(finishedStatuses.length)],
      customerName: names[random.nextInt(names.length)],
      customerPhone: "${phonePrefixes[random.nextInt(phonePrefixes.length)]}${10000000 + random.nextInt(89999999)}",
      address: address,
      latitude: isPinned ? latitude : null,
      longitude: isPinned ? longitude : null,
      distanceInKm: isPinned ? (5 + random.nextInt(150)) / 10 : null,
      items: <OrderItemModel>[
        for(int i = 0; i < pickedProducts.length; i++)
          OrderItemModel(name: pickedProducts[i].$1, quantity: quantities[i])
      ],
      subtotal: subtotal,
      deliveryFee: <double>[15, 20, 25, 30][random.nextInt(4)]
    );
  });
}
