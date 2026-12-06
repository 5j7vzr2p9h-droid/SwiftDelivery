import 'package:flutter_test/flutter_test.dart';
import 'package:white_label_delivery/core/enums/order_status.dart';
import 'package:white_label_delivery/features/reports/data/models/account_statement_model.dart';

void main(){
  test("reads the statement's rows and the totals the backend sends", () {
    final AccountStatementModel statement = AccountStatementModel.fromJson(<String, dynamic>{
      "fromUtc": "2026-11-30T00:00:00Z",
      "toUtc": "2026-12-06T12:00:00Z",
      "summary": <String, dynamic>{
        "totalCollected": 500,
        "totalSettled": "200.5",
        "totalDeliveryFees": 45,
        "balance": 299.5
      },
      "orders": <Map<String, dynamic>>[
        <String, dynamic>{
          "orderId": 7,
          "orderNumber": "3567",
          "status": "delivered",
          "orderTotal": 315.5,
          "collectedAmount": 315.5,
          "deliveryFee": 15,
          // ASP.NET may drop the "Z", it's UTC anyway.
          "deliveredAtUtc": "2026-12-05T10:30:00"
        },
        <String, dynamic>{"id": 8, "status": "notDelivered", "total": 100}
      ],
      "collections": <Map<String, dynamic>>[
        <String, dynamic>{"orderNumber": 3567, "amount": 315.5, "collectedAtUtc": "2026-12-05T10:30:00Z"}
      ],
      "settlements": <Map<String, dynamic>>[
        <String, dynamic>{"amount": 200.5, "settledAtUtc": "2026-12-05T20:00:00Z", "note": " نقدي "}
      ]
    });

    expect(statement.collectedAmount, 500.0);
    expect(statement.settledAmount, 200.5);
    expect(statement.deliveryFees, 45.0);
    expect(statement.balance, 299.5);
    expect(statement.deliveredCount, 1);
    expect(statement.notDeliveredCount, 1);

    expect(statement.orders.first.id, 7);
    expect(statement.orders.first.number, "3567");
    expect(statement.orders.first.status, OrderStatus.delivered);
    expect(statement.orders.first.date, DateTime.utc(2026, 12, 5, 10, 30).toLocal());
    // Known by its id when it has no number.
    expect(statement.orders.last.number, "8");
    expect(statement.orders.last.date, isNull);

    expect(statement.collections.single.orderNumber, "3567");
    expect(statement.settlements.single.note, "نقدي");
  });

  test("sums the totals from the rows when the backend doesn't send them", () {
    final AccountStatementModel statement = AccountStatementModel.fromJson(<String, dynamic>{
      "orders": <Map<String, dynamic>>[
        <String, dynamic>{"id": 1, "status": "delivered", "deliveryFee": 15},
        <String, dynamic>{"id": 2, "status": "delivered", "deliveryFee": 20},
        // Its fee isn't earned.
        <String, dynamic>{"id": 3, "status": "notDelivered", "deliveryFee": 10}
      ],
      "collections": <Map<String, dynamic>>[
        <String, dynamic>{"amount": 300},
        <String, dynamic>{"amount": 150}
      ],
      "settlements": <Map<String, dynamic>>[
        <String, dynamic>{"amount": 100}
      ]
    });

    expect(statement.collectedAmount, 450.0);
    expect(statement.settledAmount, 100.0);
    expect(statement.deliveryFees, 35.0);
    expect(statement.balance, 350.0);
  });

  test("shows an empty statement when the lists are missing", () {
    final AccountStatementModel statement = AccountStatementModel.fromJson(<String, dynamic>{});

    expect(statement.orders, isEmpty);
    expect(statement.collections, isEmpty);
    expect(statement.settlements, isEmpty);
    expect(statement.balance, 0.0);
  });
}
