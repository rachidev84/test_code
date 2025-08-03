import '../repositories/channel_repository.dart';

class UpdateChannelSettingsUseCase {
  final ChannelRepository repository;

  UpdateChannelSettingsUseCase({required this.repository});

  Future<void> call(
    String channelId, {
    bool? isFavorite,
    bool? isHidden,
    int? customOrder,
    String? userNotes,
  }) async {
    await repository.updateChannelUserSettings(
      channelId,
      isFavorite: isFavorite,
      isHidden: isHidden,
      customOrder: customOrder,
      userNotes: userNotes,
    );
  }
}
