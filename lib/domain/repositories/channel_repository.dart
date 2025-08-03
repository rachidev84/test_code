import '../entities/channel.dart';

abstract class ChannelRepository {
  Future<List<Channel>> getChannelsByPlaylist(String playlistId);
  Future<List<Channel>> getFavoriteChannels();
  Future<List<Channel>> searchChannels(String query);
  Future<void> updateChannelUserSettings(
    String channelId, {
    bool? isFavorite,
    bool? isHidden,
    int? customOrder,
    String? userNotes,
  });
}
