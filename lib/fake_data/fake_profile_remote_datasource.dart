import '../features/profile/data/datasources/profile_remote_datasource.dart';
import '../features/profile/data/models/rider_model.dart';
import 'fake_data_config.dart';

final class const FakeProfileRemoteDatasource() implements ProfileRemoteDatasource{

  @override
  Future<RiderModel> getProfile() async{
    await simulateLatency();
    return const RiderModel(
      name: "أحمد محمود",
      // No image, so the placeholder avatar is shown without needing the internet.
      imageUrl: null,
      unreadNotificationsCount: 3
    );
  }
}
