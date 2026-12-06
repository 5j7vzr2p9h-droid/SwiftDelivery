import 'package:flutter_test/flutter_test.dart';
import 'package:white_label_delivery/features/profile/data/models/rider_model.dart';

void main(){
  test("reads the driver's profile as the backend sends it", () {
    final RiderModel rider = RiderModel.fromJson(<String, dynamic>{
      "driverId": 4,
      "name": "أحمد",
      "driverName": "أحمد محمود",
      "phone": " 01001234567 ",
      "branchId": 2,
      "branchName": "فرع المعادي",
      "paymentType": "commission"
    });

    expect(rider.name, "أحمد محمود");
    expect(rider.firstName, "أحمد");
    expect(rider.phone, "01001234567");
    expect(rider.branchName, "فرع المعادي");
    expect(rider.imageUrl, isNull);
    expect(rider.unreadNotificationsCount, 0);
  });

  test("treats a missing or blank phone and branch as unknown", () {
    final RiderModel rider = RiderModel.fromJson(<String, dynamic>{
      "driverName": "أحمد محمود",
      "phone": "  ",
      "branchName": null
    });

    expect(rider.phone, isNull);
    expect(rider.branchName, isNull);
  });
}
