import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../models/isar/playlist_collection.dart';
import '../models/isar/channel_collection.dart';
import '../models/isar/epg_program_collection.dart';
import '../models/isar/reminder_collection.dart';
import '../models/isar/performance_event_collection.dart';

class IsarDatabaseService {
  static Isar? _isar;

  Future<void> initializeDatabase() async {
    if (_isar?.isOpen != true) {
      final dir = await getApplicationDocumentsDirectory();

      _isar = await Isar.open([
        PlaylistCollectionSchema,
        ChannelCollectionSchema,
        EpgProgramCollectionSchema,
        ReminderCollectionSchema,
        PerformanceEventCollectionSchema,
      ], directory: dir.path);
    }
  }

  Future<void> closeDatabase() async {
    await _isar?.close();
    _isar = null;
  }

  // Playlist operations
  Future<void> savePlaylist(PlaylistCollection playlist) async {
    await _ensureDatabaseInitialized();
    await _isar!.writeTxn(() async {
      await _isar!.playlistCollections.put(playlist);
    });
  }

  Future<List<PlaylistCollection>> getAllPlaylists() async {
    await _ensureDatabaseInitialized();
    try {
      return await _isar!.playlistCollections.where().findAll();
    } catch (e) {
      // Return empty list if there's an error or no playlists exist
      return [];
    }
  }

  Future<PlaylistCollection?> getPlaylistById(int playlistId) async {
    await _ensureDatabaseInitialized();
    return await _isar!.playlistCollections.get(playlistId);
  }

  Future<void> deletePlaylist(int playlistId) async {
    await _ensureDatabaseInitialized();
    await _isar!.writeTxn(() async {
      // Delete playlist and all associated data
      await _isar!.playlistCollections.delete(playlistId);
      await _isar!.channelCollections
          .filter()
          .playlistIdEqualTo(playlistId)
          .deleteAll();
      // Delete associated EPG and other data
    });
  }

  // Helper method to ensure database is initialized
  Future<void> _ensureDatabaseInitialized() async {
    if (_isar?.isOpen != true) {
      await initializeDatabase();
    }
  }

  // Channel operations (CRITICAL: preserve user customizations)
  Future<void> saveChannels(List<ChannelCollection> channels) async {
    await _isar!.writeTxn(() async {
      await _isar!.channelCollections.putAll(channels);
    });
  }

  Future<List<ChannelCollection>> getChannelsByPlaylist(int playlistId) async {
    return await _isar!.channelCollections
        .filter()
        .playlistIdEqualTo(playlistId)
        .and()
        .isDeletedEqualTo(false)
        .findAll();
  }

  Future<List<ChannelCollection>> getFavoriteChannels() async {
    return await _isar!.channelCollections
        .filter()
        .isFavoriteEqualTo(true)
        .and()
        .isDeletedEqualTo(false)
        .findAll();
  }

  Future<void> updateChannelUserSettings(
    int channelId, {
    bool? isFavorite,
    bool? isHidden,
    int? customOrder,
    String? userNotes,
  }) async {
    await _isar!.writeTxn(() async {
      final channel = await _isar!.channelCollections.get(channelId);
      if (channel != null) {
        if (isFavorite != null) channel.isFavorite = isFavorite;
        if (isHidden != null) channel.isHidden = isHidden;
        if (customOrder != null) channel.customOrder = customOrder;
        if (userNotes != null) channel.userNotes = userNotes;
        await _isar!.channelCollections.put(channel);
      }
    });
  }

  // CRITICAL: Smart playlist update preserving user settings
  Future<void> updatePlaylistData(
    int playlistId,
    List<ChannelCollection> newChannels,
  ) async {
    await _isar!.writeTxn(() async {
      final existingChannels = await _isar!.channelCollections
          .filter()
          .playlistIdEqualTo(playlistId)
          .findAll();

      final existingChannelMap = <String, ChannelCollection>{};
      for (final channel in existingChannels) {
        existingChannelMap[channel.streamUrl] = channel;
      }

      final updatedChannels = <ChannelCollection>[];
      final foundUrls = <String>{};

      // Process new/updated channels
      for (final newChannel in newChannels) {
        foundUrls.add(newChannel.streamUrl);

        final existing = existingChannelMap[newChannel.streamUrl];
        if (existing != null) {
          // Update existing channel but preserve user settings
          existing.name = newChannel.name;
          existing.logoUrl = newChannel.logoUrl;
          existing.groupTitle = newChannel.groupTitle;
          existing.tvgId = newChannel.tvgId;
          existing.hasEpg = newChannel.hasEpg;
          existing.hasCatchup = newChannel.hasCatchup;
          // Keep: isFavorite, isHidden, customOrder, userNotes, isDeleted
          updatedChannels.add(existing);
        } else {
          // New channel
          newChannel.playlistId = playlistId;
          newChannel.addedAt = DateTime.now();
          updatedChannels.add(newChannel);
        }
      }

      // Mark deleted channels (don't actually delete them)
      for (final existing in existingChannels) {
        if (!foundUrls.contains(existing.streamUrl) && !existing.isDeleted) {
          existing.isDeleted = true;
          existing.isHidden = true; // Also hide them
          updatedChannels.add(existing);
        }
      }

      await _isar!.channelCollections.putAll(updatedChannels);
    });
  }

  // EPG operations
  Future<void> saveEpgPrograms(List<EpgProgramCollection> programs) async {
    await _isar!.writeTxn(() async {
      await _isar!.epgProgramCollections.putAll(programs);
    });
  }

  Future<List<EpgProgramCollection>> getEpgForChannel(
    int channelId,
    DateTime date,
  ) async {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(Duration(days: 1));

    return await _isar!.epgProgramCollections
        .filter()
        .channelIdEqualTo(channelId)
        .and()
        .startTimeBetween(startOfDay, endOfDay)
        .sortByStartTime()
        .findAll();
  }

  // Performance operations (replace SharedPreferences)
  Future<void> savePerformanceEvent(PerformanceEventCollection event) async {
    await _isar!.writeTxn(() async {
      await _isar!.performanceEventCollections.put(event);
    });
  }

  Future<List<PerformanceEventCollection>> getPerformanceHistory(
    int days,
  ) async {
    final cutoff = DateTime.now().subtract(Duration(days: days));
    return await _isar!.performanceEventCollections
        .filter()
        .timestampGreaterThan(cutoff)
        .sortByTimestampDesc()
        .findAll();
  }

  // Reminder operations
  Future<void> saveReminder(ReminderCollection reminder) async {
    await _isar!.writeTxn(() async {
      await _isar!.reminderCollections.put(reminder);
    });
  }

  Future<List<ReminderCollection>> getActiveReminders() async {
    return await _isar!.reminderCollections
        .filter()
        .isActiveEqualTo(true)
        .sortByScheduledTime()
        .findAll();
  }

  Future<List<ReminderCollection>> getUpcomingReminders(int hours) async {
    final now = DateTime.now();
    final cutoff = now.add(Duration(hours: hours));

    return await _isar!.reminderCollections
        .filter()
        .isActiveEqualTo(true)
        .and()
        .scheduledTimeBetween(now, cutoff)
        .sortByScheduledTime()
        .findAll();
  }

  // Search operations
  Future<List<ChannelCollection>> searchChannels(String query) async {
    return await _isar!.channelCollections
        .filter()
        .nameContains(query, caseSensitive: false)
        .or()
        .groupTitleContains(query, caseSensitive: false)
        .and()
        .isDeletedEqualTo(false)
        .findAll();
  }

  // Auto-cleanup operations
  Future<void> cleanupOldData() async {
    await _isar!.writeTxn(() async {
      // Cleanup old EPG (older than 7 days)
      final epgCutoff = DateTime.now().subtract(Duration(days: 7));
      await _isar!.epgProgramCollections
          .filter()
          .endTimeLessThan(epgCutoff)
          .deleteAll();

      // Cleanup old performance data (older than 7 days)
      await _isar!.performanceEventCollections
          .filter()
          .timestampLessThan(epgCutoff)
          .deleteAll();

      // Cleanup inactive reminders older than 30 days
      final reminderCutoff = DateTime.now().subtract(Duration(days: 30));
      await _isar!.reminderCollections
          .filter()
          .isActiveEqualTo(false)
          .and()
          .scheduledTimeLessThan(reminderCutoff)
          .deleteAll();
    });
  }
}
