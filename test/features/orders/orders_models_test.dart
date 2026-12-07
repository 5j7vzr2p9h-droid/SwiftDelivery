import 'package:flutter_test/flutter_test.dart';
import 'package:white_label_delivery/core/enums/order_status.dart';
import 'package:white_label_delivery/core/models/paginated_list_model.dart';
import 'package:white_label_delivery/features/orders/data/models/not_delivered_reason_model.dart';
import 'package:white_label_delivery/features/orders/data/models/order_details_model.dart';
import 'package:white_label_delivery/features/orders/data/models/order_model.dart';
import 'package:white_label_delivery/features/orders/data/models/orders_statistics_model.dart';
import 'package:white_label_delivery/features/orders/domain/entities/order_details_entity.dart';

/// A `DriverOrder` as the backend sends it.
Map<String, dynamic> _driverOrder([Map<String, dynamic> overrides = const <String, dynamic>{}])
=> <String, dynamic>{
  "id": 7,
  "orderNumber": "3567",
  "branchId": 2,
  "status": "onTheWay",
  "customerName": "محمد عبد الله",
  "customerPhone": "01001234567",
  "address": "شارع النصر",
  "area": "المعادي",
  "latitude": 29.96,
  "longitude": 31.25,
  "total": 315,
  "amountDue": 300.5,
  "deliveryFee": 15,
  "expectedCollection": 300.5,
  "collectionStatus": "pending",
  "state": "outForDelivery",
  "canDeliver": true,
  "stateHint": null,
  "isEMenu": false,
  "itemsCount": 1,
  "note": "  ",
  "createdAt": "2026-12-02T10:00:00Z",
  "deliveredAt": null,
  ...overrides
};

void main(){
  test("reads a page of orders", () {
    final PaginatedListModel<OrderModel> page = PaginatedListModel<OrderModel>.fromJson(
      <String, dynamic>{
        "items": <Map<String, dynamic>>[_driverOrder()],
        "total": 1,
        "pageIndex": 1,
        "pageSize": 20
      },
      OrderModel.fromJson
    );

    final OrderModel order = page.items.single;
    expect(page.count, 1);
    expect(order.number, "3567");
    expect(order.status, OrderStatus.onTheWay);
    expect(order.address.description, "المعادي - شارع النصر");
    expect(order.address.latitude, 29.96);
    expect(order.total, 315.0);
    expect(order.amountDue, 300.5);
    expect(order.canDeliver, isTrue);
    expect(order.note, isNull);
  });

  test("reads an order's details, tolerating the missing and unknown fields", () {
    final OrderDetailsModel order = OrderDetailsModel.fromJson(<String, dynamic>{
      ..._driverOrder(<String, dynamic>{
        "orderNumber": null,
        "status": "someNewStatus",
        "area": null,
        "latitude": 0,
        "longitude": 0,
        "amountDue": null,
        "canDeliver": false,
        "stateHint": "الطلب في المطبخ"
      }),
      "lines": <Map<String, dynamic>>[
        <String, dynamic>{"name": "كريب شيش طاووق", "quantity": 2, "unitPrice": 150, "totalPrice": 300, "note": "بدون بصل"}
      ],
      "subtotal": 300,
      "discount": 0,
      "tax": 0,
      "service": 0
    });

    expect(order.number, "7");
    expect(order.status, isNull);
    expect(order.address.description, "شارع النصر");
    // 0, 0 is what's sent when the customer didn't pin the location.
    expect(order.address.latitude, isNull);
    expect(order.amountDue, order.total);
    expect(order.stateHint, "الطلب في المطبخ");
    expect(order.items.single.quantity, 2);
    expect(order.items.single.note, "بدون بصل");
    expect(order.subtotal, 300.0);
    expect(order.copyWith(status: OrderStatus.delivered).status, OrderStatus.delivered);
  });

  test("an order moved along keeps its details", () {
    final OrderDetailsModel details = OrderDetailsModel.fromJson(<String, dynamic>{
      ..._driverOrder(<String, dynamic>{"status": "assigned", "canDeliver": false}),
      "lines": <Map<String, dynamic>>[<String, dynamic>{"name": "كريب", "quantity": 1}],
      "subtotal": 300
    });

    final OrderDetailsEntity updated = details.withOrder(
      OrderModel.fromJson(_driverOrder(<String, dynamic>{"status": "pickedUp"}))
    );

    expect(updated.status, OrderStatus.pickedUp);
    expect(updated.canDeliver, isTrue);
    expect(updated.items.single.name, "كريب");
    expect(updated.copyWith(status: OrderStatus.delivered).canDeliver, isFalse);
  });

  test("what's paid of an order is its total less what's still due", () {
    final OrderDetailsModel details = OrderDetailsModel.fromJson(<String, dynamic>{
      ..._driverOrder(<String, dynamic>{"total": 315, "amountDue": 300}),
      "subtotal": 270
    });

    expect(details.paidAmount, 15.0);
    // Once delivered nothing is due anymore, so all of it is paid.
    final OrderDetailsEntity delivered = details.copyWith(status: OrderStatus.delivered, amountDue: 0);
    expect(delivered.amountDue, 0.0);
    expect(delivered.paidAmount, 315.0);
  });

  test("reads the statistics and the not delivered reasons", () {
    final OrdersStatisticsModel statistics = OrdersStatisticsModel.fromJson(<String, dynamic>{
      "totalOrders": 10,
      "inDelivery": 2,
      "active": 3,
      "delivered": 6,
      "notDelivered": 1,
      "collectedToday": 900,
      "remainingToHandOver": 400,
      "deliveredCount": 6,
      "inDeliveryCount": 2,
      "totalCount": 10
    });
    expect(statistics.activeCount, 3);
    expect(statistics.finishedCount, 7);

    final NotDeliveredReasonModel reason = NotDeliveredReasonModel.fromJson(
      <String, dynamic>{"id": 4, "name": "أخرى", "noteRequired": true}
    );
    expect(reason.isNoteRequired, isTrue);
  });
}
