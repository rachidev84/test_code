import 'dart:convert';
import '../../domain/entities/channel.dart';
import '../../domain/entities/epg_program.dart';
import '../../domain/entities/playlist.dart' as domain;
import '../models/isar/playlist_collection.dart';
import '../models/isar/channel_collection.dart';
import '../models/isar/epg_program_collection.dart';
import 'm3u_parser_service.dart';
import 'xtream_codes_service.dart';
import 'isar_database_service.dart';

class DataLoadingService {
  final M3UParserService _m3uParser;
  final IsarDatabaseService _databaseService;

  DataLoadingService(this._m3uParser, this._databaseService);

  /// Load data from Xtream Codes API
  Future<Map<String, dynamic>> loadXtreamData({
    required String baseUrl,
    required String username,
    required String password,
    required String playlistName,
  }) async {
    try {
      final xtreamService = XtreamCodesService(
        baseUrl: baseUrl,
        username: username,
        password: password,
      );

      // Validate credentials first
      final isValid = await xtreamService.validateCredentials();
      if (!isValid) {
        throw Exception('Invalid credentials');
      }

      // Create or get playlist
      final playlist = await _getOrCreatePlaylist(
        name: playlistName,
        url: baseUrl,
        type: PlaylistType.xtreamCodes,
        username: username,
        password: password,
      );

      // Load all data types
      final results = await Future.wait([
        _loadLiveData(xtreamService, playlist.id!),
        _loadMovieData(xtreamService, playlist.id!),
        _loadSeriesData(xtreamService, playlist.id!),
        _loadCategories(xtreamService),
      ]);

      // Cache the data in Isar
      await _cacheData(results, playlist.id!);

      return {
        'success': true,
        'playlist_id': playlist.id,
        'live_channels': results[0]['channels'],
        'movies': results[1]['movies'],
        'series': results[2]['series'],
        'categories': results[3],
      };
    } catch (e) {
      throw Exception('Failed to load Xtream data: $e');
    }
  }

  /// Load M3U playlist data
  Future<List<Channel>> loadM3UData(String url, String playlistName) async {
    try {
      final channels = await _m3uParser.parseM3UFromUrl(url);

      // Create or get playlist
      final playlist = await _getOrCreatePlaylist(
        name: playlistName,
        url: url,
        type: PlaylistType.m3u,
      );

      // Convert to ChannelCollection and save to Isar
      final channelCollections = channels
          .map(
            (channel) => ChannelCollection()
              ..name = channel.name
              ..streamUrl = channel.streamUrl
              ..logoUrl = channel.logoUrl ?? ''
              ..groupTitle = channel.groupTitle
              ..tvgId = channel.tvgId
              ..tvgName = channel.tvgName
              ..hasEpg = channel.hasEpg
              ..hasCatchup = channel.hasCatchup
              ..catchupDays = channel.catchupDays ?? 0
              ..catchupSource = channel.catchupSource
              ..playlistId = playlist.id!
              ..addedAt = DateTime.now()
              ..isFavorite = false
              ..isHidden = false
              ..isDeleted = false
              ..customOrder = 0
              ..userNotes = '',
          )
          .toList();

      // Update playlist data in Isar
      await _databaseService.updatePlaylistData(
        playlist.id!,
        channelCollections,
      );

      return channels;
    } catch (e) {
      throw Exception('Failed to load M3U data: $e');
    }
  }

  /// Load cached data from Isar
  Future<Map<String, dynamic>> loadCachedData(int playlistId) async {
    try {
      final channels = await _databaseService.getChannelsByPlaylist(playlistId);
      final playlist = await _databaseService.getPlaylistById(playlistId);

      if (playlist == null) {
        throw Exception('Playlist not found');
      }

      // Convert ChannelCollection back to Channel entities
      final channelEntities = channels
          .map(
            (collection) => Channel(
              id: collection.id.toString(),
              name: collection.name,
              streamUrl: collection.streamUrl,
              logoUrl: collection.logoUrl,
              groupTitle: collection.groupTitle,
              tvgId: collection.tvgId,
              tvgName: collection.tvgName,
              hasEpg: collection.hasEpg,
              hasCatchup: collection.hasCatchup,
              catchupDays: collection.catchupDays,
              catchupSource: collection.catchupSource,
            ),
          )
          .toList();

      return {
        'success': true,
        'playlist_id': playlistId,
        'live_channels': channelEntities,
        'playlist': playlist,
        'is_cached': true,
      };
    } catch (e) {
      throw Exception('Failed to load cached data: $e');
    }
  }

  /// Load EPG data for a channel
  Future<List<EpgProgram>> loadEpgData({
    required String baseUrl,
    required String username,
    required String password,
    required String streamId,
    DateTime? date,
  }) async {
    try {
      final xtreamService = XtreamCodesService(
        baseUrl: baseUrl,
        username: username,
        password: password,
      );

      final epgData = await xtreamService.getEpgData(streamId, date: date);

      // Cache EPG data in Isar
      await _cacheEpgData(streamId, epgData);

      return epgData;
    } catch (e) {
      throw Exception('Failed to load EPG data: $e');
    }
  }

  /// Get cached EPG data from Isar
  Future<List<EpgProgram>> getCachedEpgData(
    int channelId,
    DateTime date,
  ) async {
    try {
      final epgCollections = await _databaseService.getEpgForChannel(
        channelId,
        date,
      );

      return epgCollections
          .map(
            (collection) => EpgProgram(
              id: collection.id.toString(),
              channelId: collection.channelId.toString(),
              title: collection.title,
              description: collection.description,
              category: collection.category,
              startTime: collection.startTime,
              endTime: collection.endTime,
              posterUrl: collection.posterUrl,
              backdropUrl: collection.backdropUrl,
              hasArchive: collection.hasArchive,
              archiveUrl: collection.archiveUrl,
              genres: collection.genres,
              rating: collection.rating,
              director: collection.director,
              actors: collection.actors,
              isCurrentlyPlaying: collection.isCurrentlyPlaying,
            ),
          )
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Check if data needs to be updated
  bool shouldUpdateData(
    PlaylistCollection playlist, {
    int updateIntervalHours = 5,
  }) {
    if (playlist.lastUpdated == null) return true;

    final now = DateTime.now();
    final difference = now.difference(playlist.lastUpdated!);
    return difference.inHours >= updateIntervalHours;
  }

  /// Clear all cached data for a playlist
  Future<void> clearCachedData(int playlistId) async {
    await _databaseService.deletePlaylist(playlistId);
  }

  // Private methods for loading specific data types

  Future<Map<String, dynamic>> _loadLiveData(
    XtreamCodesService service,
    int playlistId,
  ) async {
    try {
      final streams = await service.getLiveStreams();
      final channels = service.convertLiveStreamsToChannels(streams);

      // Convert to ChannelCollection
      final channelCollections = channels
          .map(
            (channel) => ChannelCollection()
              ..name = channel.name
              ..streamUrl = channel.streamUrl
              ..logoUrl = channel.logoUrl ?? ''
              ..groupTitle = channel.groupTitle
              ..tvgId = channel.tvgId
              ..tvgName = channel.tvgName
              ..hasEpg = channel.hasEpg
              ..hasCatchup = channel.hasCatchup
              ..catchupDays = channel.catchupDays ?? 0
              ..catchupSource = channel.catchupSource
              ..playlistId = playlistId
              ..addedAt = DateTime.now()
              ..isFavorite = false
              ..isHidden = false
              ..isDeleted = false
              ..customOrder = 0
              ..userNotes = '',
          )
          .toList();

      return {
        'channels': channels,
        'channel_collections': channelCollections,
        'count': channels.length,
      };
    } catch (e) {
      throw Exception('Failed to load live data: $e');
    }
  }

  Future<Map<String, dynamic>> _loadMovieData(
    XtreamCodesService service,
    int playlistId,
  ) async {
    try {
      final movies = await service.getMovies();
      // For now, store movies as channels with a special group
      final movieChannels = movies
          .map(
            (movie) => ChannelCollection()
              ..name = movie['name'] ?? ''
              ..streamUrl =
                  '${service.baseUrl}/${service.username}/${service.password}/${movie['stream_id']}'
              ..logoUrl = movie['stream_icon'] ?? ''
              ..groupTitle = 'Movies'
              ..playlistId = playlistId
              ..addedAt = DateTime.now()
              ..isFavorite = false
              ..isHidden = false
              ..isDeleted = false
              ..customOrder = 0
              ..userNotes = '',
          )
          .toList();

      return {
        'movies': movies,
        'movie_channels': movieChannels,
        'count': movies.length,
      };
    } catch (e) {
      throw Exception('Failed to load movie data: $e');
    }
  }

  Future<Map<String, dynamic>> _loadSeriesData(
    XtreamCodesService service,
    int playlistId,
  ) async {
    try {
      final series = await service.getSeries();
      // For now, store series as channels with a special group
      final seriesChannels = series
          .map(
            (seriesItem) => ChannelCollection()
              ..name = seriesItem['name'] ?? ''
              ..streamUrl =
                  '${service.baseUrl}/${service.username}/${service.password}/${seriesItem['series_id']}'
              ..logoUrl = seriesItem['cover'] ?? ''
              ..groupTitle = 'Series'
              ..playlistId = playlistId
              ..addedAt = DateTime.now()
              ..isFavorite = false
              ..isHidden = false
              ..isDeleted = false
              ..customOrder = 0
              ..userNotes = '',
          )
          .toList();

      return {
        'series': series,
        'series_channels': seriesChannels,
        'count': series.length,
      };
    } catch (e) {
      throw Exception('Failed to load series data: $e');
    }
  }

  Future<Map<String, dynamic>> _loadCategories(
    XtreamCodesService service,
  ) async {
    try {
      final liveCategories = await service.getLiveCategories();
      final movieCategories = await service.getMovieCategories();
      final seriesCategories = await service.getSeriesCategories();

      return {
        'live': liveCategories,
        'movies': movieCategories,
        'series': seriesCategories,
      };
    } catch (e) {
      throw Exception('Failed to load categories: $e');
    }
  }

  // Private methods for caching

  Future<void> _cacheData(
    List<Map<String, dynamic>> results,
    int playlistId,
  ) async {
    final liveData = results[0];
    final movieData = results[1];
    final seriesData = results[2];

    // Combine all channels and save to Isar
    final allChannels = <ChannelCollection>[];

    if (liveData['channel_collections'] != null) {
      allChannels.addAll(liveData['channel_collections']);
    }

    if (movieData['movie_channels'] != null) {
      allChannels.addAll(movieData['movie_channels']);
    }

    if (seriesData['series_channels'] != null) {
      allChannels.addAll(seriesData['series_channels']);
    }

    // Update playlist data in Isar
    await _databaseService.updatePlaylistData(playlistId, allChannels);
  }

  Future<void> _cacheEpgData(String streamId, List<EpgProgram> epgData) async {
    // Convert to EpgProgramCollection and save to Isar
    final epgCollections = epgData
        .map(
          (program) => EpgProgramCollection()
            ..channelId = int.tryParse(program.channelId) ?? 0
            ..title = program.title
            ..description = program.description ?? ''
            ..category = program.category
            ..startTime = program.startTime
            ..endTime = program.endTime
            ..posterUrl = program.posterUrl
            ..backdropUrl = program.backdropUrl
            ..hasArchive = program.hasArchive
            ..archiveUrl = program.archiveUrl
            ..genres = program.genres
            ..rating = program.rating
            ..director = program.director
            ..actors = program.actors
            ..isCurrentlyPlaying = program.isCurrentlyPlaying,
        )
        .toList();

    await _databaseService.saveEpgPrograms(epgCollections);
  }

  // Private helper methods

  Future<PlaylistCollection> _getOrCreatePlaylist({
    required String name,
    required String url,
    required PlaylistType type,
    String? username,
    String? password,
  }) async {
    // Try to find existing playlist by URL
    final playlists = await _databaseService.getAllPlaylists();
    final existingPlaylist = playlists.where((p) => p.url == url).firstOrNull;

    if (existingPlaylist != null) {
      // Update existing playlist
      existingPlaylist.name = name;
      existingPlaylist.lastUpdated = DateTime.now();
      await _databaseService.savePlaylist(existingPlaylist);
      return existingPlaylist;
    } else {
      // Create new playlist
      final newPlaylist = PlaylistCollection()
        ..name = name
        ..url = url
        ..type = type
        ..username = username
        ..password = password
        ..createdAt = DateTime.now()
        ..lastUpdated = DateTime.now()
        ..channelCount = 0;

      await _databaseService.savePlaylist(newPlaylist);
      return newPlaylist;
    }
  }
}
