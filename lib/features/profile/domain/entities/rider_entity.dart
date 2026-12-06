class const RiderEntity({
  required final String name,
  required final String? phone,
  /// The restaurant's branch the rider delivers for.
  required final String? branchName,
  required final String? imageUrl,
  required final int unreadNotificationsCount
}){

  /// What the rider is greeted with.
  String get firstName => name.trim().split(RegExp(r"\s+")).first;
}
