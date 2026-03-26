import '../models/user.dart';

class VirtuePointService {
  const VirtuePointService();

  List<User> grantPoints({
    required String organizerId,
    required List<String> participantIds,
    required List<User> users,
  }) {
    final bonus = (participantIds.isEmpty ? 1 : participantIds.length) * 5;
    return users
        .map(
          (user) => user.id == organizerId
              ? user.copyWith(virtuePoint: user.virtuePoint + bonus)
              : user,
        )
        .toList();
  }
}
