import '../../domain/entities/channel.dart' as domain;
import '../../domain/repositories/channel_repository.dart';
import '../services/isar_database_service.dart';
import '../models/isar/channel_collection.dart';

class ChannelRepositoryImpl implements ChannelRepository {
  final IsarDatabaseService _databaseService;

  ChannelRepositoryImpl(this._databaseService);

  @override
  Future<List<domain.Channel>> getChannelsByPlaylist(String playlistId) async {
    try {
      final playlistIdInt = int.tryParse(playlistId);
      if (playlistIdInt == null) throw Exception('Invalid playlist ID');

      final collections = await _databaseService.getChannelsByPlaylist(
        playlistIdInt,
      );
      return collections.map(_convertToDomainEntity).toList();
    } catch (e) {
      throw Exception('Failed to get channels: $e');
    }
  }

  @override
  Future<List<domain.Channel>> getFavoriteChannels() async {
    try {
      final collections = await _databaseService.getFavoriteChannels();
      return collections.map(_convertToDomainEntity).toList();
    } catch (e) {
      throw Exception('Failed to get favorite channels: $e');
    }
  }

  @override
  Future<List<domain.Channel>> searchChannels(String query) async {
    try {
      final collections = await _databaseService.searchChannels(query);
      return collections.map(_convertToDomainEntity).toList();
    } catch (e) {
      throw Exception('Failed to search channels: $e');
    }
  }

  @override
  Future<void> updateChannelUserSettings(
    String channelId, {
    bool? isFavorite,
    bool? isHidden,
    int? customOrder,
    String? userNotes,
  }) async {
    try {
      final channelIdInt = int.tryParse(channelId);
      if (channelIdInt == null) throw Exception('Invalid channel ID');

      await _databaseService.updateChannelUserSettings(
        channelIdInt,
        isFavorite: isFavorite,
        isHidden: isHidden,
        customOrder: customOrder,
        userNotes: userNotes,
      );
    } catch (e) {
      throw Exception('Failed to update channel settings: $e');
    }
  }

  // Helper method to convert Isar collection to domain entity
  domain.Channel _convertToDomainEntity(ChannelCollection collection) {
    return domain.Channel(
      id: collection.id.toString(),
      name: collection.name,
      streamUrl: collection.streamUrl,
      logoUrl: collection.logoUrl,
      groupTitle: collection.groupTitle,
      tvgId: collection.tvgId,
      tvgName: collection.tvgName,
      tvgShift: collection.tvgShift,
      hasEpg: collection.hasEpg,
      hasCatchup: collection.hasCatchup,
      catchupDays: collection.catchupDays,
      catchupSource: collection.catchupSource,
      lastUpdated: collection.addedAt,
    );
  }

  // /// Convert Channel entity to ChannelCollection
  // ChannelCollection _toCollection(domain.Channel channel) {
  //   return ChannelCollection()
  //     ..id = int.tryParse(channel.id) ?? 0
  //     ..name = channel.name
  //     ..streamUrl = channel.streamUrl
  //     ..logoUrl = channel.logoUrl
  //     ..groupTitle = channel.groupTitle
  //     ..tvgId = channel.tvgId
  //     ..tvgName = channel.tvgName
  //     ..tvgShift = channel.tvgShift
  //     ..hasEpg = channel.hasEpg
  //     ..hasCatchup = channel.hasCatchup
  //     ..catchupDays = channel.catchupDays ?? 0
  //     ..catchupSource = channel.catchupSource
  //     ..addedAt = channel.lastUpdated ?? DateTime.now();
  // }

  // Helper method to convert domain entity to Isar collection
  // ChannelCollection _convertToCollection(domain.Channel channel) {
  //   return ChannelCollection()
  //     ..id = int.tryParse(channel.id) ?? 0
  //     ..name = channel.name
  //     ..streamUrl = channel.streamUrl
  //     ..logoUrl = channel.logoUrl
  //     ..groupTitle = channel.groupTitle
  //     ..tvgId = channel.tvgId
  //     ..tvgName = channel.tvgName
  //     ..tvgShift = channel.tvgShift
  //     ..hasEpg = channel.hasEpg
  //     ..hasCatchup = channel.hasCatchup
  //     ..catchupDays = channel.catchupDays ?? 0
  //     ..catchupSource = channel.catchupSource
  //     ..addedAt = channel.lastUpdated ?? DateTime.now();
  // }
}
