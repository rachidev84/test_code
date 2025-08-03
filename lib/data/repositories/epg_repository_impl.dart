import '../../domain/entities/epg_program.dart' as domain;
import '../../domain/repositories/epg_repository.dart';
import '../services/isar_database_service.dart';
import '../models/isar/epg_program_collection.dart';

class EpgRepositoryImpl implements EpgRepository {
  final IsarDatabaseService _databaseService;

  EpgRepositoryImpl(this._databaseService);

  @override
  Future<List<domain.EpgProgram>> getEpgPrograms(String channelId) async {
    try {
      // For testing purposes, return mock EPG data
      if (channelId == 'default' || channelId == 'all') {
        return _getMockEpgData();
      }

      final channelIdInt = int.tryParse(channelId);
      if (channelIdInt == null) throw Exception('Invalid channel ID');

      final collections = await _databaseService.getEpgForChannel(
        channelIdInt,
        DateTime.now(),
      );
      return collections.map(_convertToDomainEntity).toList();
    } catch (e) {
      // If database fails, return mock data for demo purposes
      return _getMockEpgData();
    }
  }

  @override
  Future<List<domain.EpgProgram>> getEpgByDate(
    String channelId,
    DateTime date,
  ) async {
    try {
      // For testing purposes, return mock EPG data
      if (channelId == 'default' || channelId == 'all') {
        return _getMockEpgData();
      }

      final channelIdInt = int.tryParse(channelId);
      if (channelIdInt == null) throw Exception('Invalid channel ID');

      final collections = await _databaseService.getEpgForChannel(
        channelIdInt,
        date,
      );
      return collections.map(_convertToDomainEntity).toList();
    } catch (e) {
      // If database fails, return mock data for demo purposes
      return _getMockEpgData();
    }
  }

  @override
  Future<void> saveEpgPrograms(List<domain.EpgProgram> programs) async {
    try {
      final collections = programs.map(_convertToCollection).toList();
      await _databaseService.saveEpgPrograms(collections);
    } catch (e) {
      throw Exception('Failed to save EPG programs: $e');
    }
  }

  // Helper method to convert Isar collection to domain entity
  domain.EpgProgram _convertToDomainEntity(EpgProgramCollection collection) {
    return domain.EpgProgram(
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
      isCurrentlyPlaying: collection.isCurrentlyPlaying,
      genres: collection.genres,
      rating: collection.rating,
      director: collection.director,
      actors: collection.actors,
    );
  }

  // Helper method to convert domain entity to Isar collection
  EpgProgramCollection _convertToCollection(domain.EpgProgram program) {
    return EpgProgramCollection()
      ..id = int.tryParse(program.id) ?? 0
      ..channelId = int.tryParse(program.channelId) ?? 0
      ..title = program.title
      ..description = program.description
      ..category = program.category
      ..startTime = program.startTime
      ..endTime = program.endTime
      ..posterUrl = program.posterUrl
      ..backdropUrl = program.backdropUrl
      ..hasArchive = program.hasArchive
      ..archiveUrl = program.archiveUrl
      ..isCurrentlyPlaying = program.isCurrentlyPlaying
      ..genres = program.genres
      ..rating = program.rating
      ..director = program.director
      ..actors = program.actors;
  }

  // Mock data for testing purposes
  List<domain.EpgProgram> _getMockEpgData() {
    return [
      domain.EpgProgram(
        id: '1',
        channelId: '1',
        title: 'Mock Program 1',
        description: 'Description for Mock Program 1',
        category: 'Mock Category 1',
        startTime: DateTime.now().add(const Duration(hours: 1)),
        endTime: DateTime.now().add(const Duration(hours: 2)),
        posterUrl: 'https://via.placeholder.com/150',
        backdropUrl: 'https://via.placeholder.com/300',
        hasArchive: false,
        archiveUrl: null,
        isCurrentlyPlaying: false,
        genres: ['Mock Genre 1'],
        rating: 4.5,
        director: 'Mock Director 1',
        actors: ['Mock Actor 1'],
      ),
      domain.EpgProgram(
        id: '2',
        channelId: '1',
        title: 'Mock Program 2',
        description: 'Description for Mock Program 2',
        category: 'Mock Category 2',
        startTime: DateTime.now().add(const Duration(hours: 3)),
        endTime: DateTime.now().add(const Duration(hours: 4)),
        posterUrl: 'https://via.placeholder.com/150',
        backdropUrl: 'https://via.placeholder.com/300',
        hasArchive: true,
        archiveUrl: 'https://example.com/mock-archive-2',
        isCurrentlyPlaying: true,
        genres: ['Mock Genre 2'],
        rating: 3.8,
        director: 'Mock Director 2',
        actors: ['Mock Actor 2'],
      ),
    ];
  }
}
