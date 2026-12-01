import 'package:flutter_test/flutter_test.dart';
import 'package:white_label_delivery/core/enums/order_status.dart';
import 'package:white_label_delivery/core/models/paginated_list_model.dart';
import 'package:white_label_delivery/features/orders/data/models/order_details_model.dart';
import 'package:white_label_delivery/features/orders/data/models/order_model.dart';

void main(){
  test("reads a page of orders", () {
    final PaginatedListModel<OrderModel> page = PaginatedListModel<OrderModel>.fromJson(
      <String, dynamic>{
        "pageIndex": 0,
        "pageSize": 20,
        "count": 1,
        "data": <Map<String, dynamic>>[
          <String, dynamic>{
            "id": 7,
            "orderNumber": 3567,
            "status": "inDelivery",
            "customerName": "محمد عبد الله",
            "customerPhone": "01001234567",
            "address": "المعادي - شارع النصر",
            "distanceInKm": 3,
            "total": 315
          }
        ]
      },
      OrderModel.fromJson
    );

    final OrderModel order = page.items.single;
    expect(order.number, "3567");
    expect(order.status, OrderStatus.inDelivery);
    expect(order.distanceInKm, 3.0);
    expect(order.total, 315.0);
  });

  test("reads an order's details, tolerating the missing and unknown fields", () {
    final OrderDetailsModel order = OrderDetailsModel.fromJson(<String, dynamic>{
      "id": 7,
      "status": "someNewStatus",
      "customerName": "محمد عبد الله",
      "customerPhone": "01001234567",
      "address": <String, dynamic>{"description": "المعادي"},
      "items": <Map<String, dynamic>>[
        <String, dynamic>{"name": "كريب شيش طاووق", "quantity": 2}
      ],
      "subtotal": 300,
      "deliveryFee": 15.5,
      "total": 315.5
    });

    expect(order.number, "7");
    expect(order.status, isNull);
    expect(order.address.latitude, isNull);
    expect(order.items.single.quantity, 2);
    expect(order.deliveryFee, 15.5);
    expect(order.copyWith(status: OrderStatus.delivered).status, OrderStatus.delivered);
  });
}
