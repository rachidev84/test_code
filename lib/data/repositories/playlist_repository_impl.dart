import '../../domain/entities/playlist.dart' as domain;
import '../../domain/repositories/playlist_repository.dart';
import '../services/isar_database_service.dart';
import '../services/m3u_parser_service.dart';
import '../services/xtream_codes_service.dart';
import '../models/isar/playlist_collection.dart';
import '../models/isar/channel_collection.dart';

class PlaylistRepositoryImpl implements PlaylistRepository {
  final IsarDatabaseService _databaseService;
  final M3UParserService _m3uParserService;

  PlaylistRepositoryImpl(this._databaseService, this._m3uParserService);

  @override
  Future<List<domain.Playlist>> getPlaylists() async {
    try {
      final collections = await _databaseService.getAllPlaylists();
      // Return empty list if no playlists exist (this is normal for first-time users)
      if (collections.isEmpty) {
        return [];
      }
      return collections.map(_convertToDomainEntity).toList();
    } catch (e) {
      // Return empty list instead of throwing exception for first-time users
      print('Warning: Could not load playlists: $e');
      return [];
    }
  }

  @override
  Future<domain.Playlist> createPlaylist(domain.Playlist playlist) async {
    try {
      final playlistCollection = _convertToCollection(playlist);
      await _databaseService.savePlaylist(playlistCollection);
      return _convertToDomainEntity(playlistCollection);
    } catch (e) {
      throw Exception('Failed to create playlist: $e');
    }
  }

  @override
  Future<void> deletePlaylist(String id) async {
    try {
      final playlistId = int.tryParse(id);
      if (playlistId != null) {
        await _databaseService.deletePlaylist(playlistId);
      }
    } catch (e) {
      throw Exception('Failed to delete playlist: $e');
    }
  }

  // Additional methods for M3U and Xtream loading
  @override
  Future<domain.Playlist> loadM3UPlaylist(String url, String name) async {
    try {
      final channels = await _m3uParserService.parseM3UFromUrl(url);

      // Create playlist collection
      final playlistCollection = PlaylistCollection()
        ..name = name
        ..url = url
        ..type = PlaylistType.m3u
        ..createdAt = DateTime.now()
        ..lastUpdated = DateTime.now()
        ..channelCount = channels.length;

      // Save the playlist first to get its ID
      await _databaseService.savePlaylist(playlistCollection);

      // Convert channels to database format and save them
      final channelCollections = channels.map((channel) {
        return ChannelCollection()
          ..id = int.tryParse(channel.id) ?? channel.hashCode
          ..playlistId = playlistCollection.id
          ..name = channel.name
          ..streamUrl = channel.streamUrl
          ..logoUrl = channel.logoUrl
          ..groupTitle = channel.groupTitle
          ..hasEpg = channel.hasEpg
          ..hasCatchup = channel.hasCatchup
          ..isFavorite = false
          ..isDeleted = false;
      }).toList();

      // Save all channels to the database
      await _databaseService.saveChannels(channelCollections);

      return _convertToDomainEntity(playlistCollection);
    } catch (e) {
      throw Exception('Failed to load M3U playlist: $e');
    }
  }

  @override
  Future<domain.Playlist> loadXtreamPlaylist({
    required String serverUrl,
    required String username,
    required String password,
    required String name,
  }) async {
    try {
      // Create XtreamCodesService instance
      final xtreamService = XtreamCodesService(
        baseUrl: serverUrl,
        username: username,
        password: password,
      );

      // Get live streams to count channels
      final liveStreams = await xtreamService.getLiveStreams();

      // Create playlist collection
      final playlistCollection = PlaylistCollection()
        ..name = name
        ..url = serverUrl
        ..type = PlaylistType.xtreamCodes
        ..username = username
        ..password = password
        ..createdAt = DateTime.now()
        ..lastUpdated = DateTime.now()
        ..channelCount = liveStreams.length;

      await _databaseService.savePlaylist(playlistCollection);
      return _convertToDomainEntity(playlistCollection);
    } catch (e) {
      throw Exception('Failed to load Xtream playlist: $e');
    }
  }

  // Helper methods for conversion
  domain.Playlist _convertToDomainEntity(PlaylistCollection collection) {
    return domain.Playlist(
      id: collection.id.toString(),
      name: collection.name,
      url: collection.url,
      type: collection.type == PlaylistType.m3u
          ? domain.PlaylistType.m3u
          : domain.PlaylistType.xtreamCodes,
      username: collection.username,
      password: collection.password,
      lastUpdated: collection.lastUpdated,
      channelCount: collection.channelCount,
      movieCount: collection.movieCount,
      seriesCount: collection.seriesCount,
    );
  }

  PlaylistCollection _convertToCollection(domain.Playlist playlist) {
    return PlaylistCollection()
      ..id = int.tryParse(playlist.id) ?? 0
      ..name = playlist.name
      ..url = playlist.url
      ..type = playlist.type == domain.PlaylistType.m3u
          ? PlaylistType.m3u
          : PlaylistType.xtreamCodes
      ..username = playlist.username
      ..password = playlist.password
      ..lastUpdated = playlist.lastUpdated
      ..channelCount = playlist.channelCount
      ..movieCount = playlist.movieCount
      ..seriesCount = playlist.seriesCount;
  }
}
