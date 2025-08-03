import '../entities/epg_program.dart';

abstract class EpgRepository {
  Future<List<EpgProgram>> getEpgPrograms(String channelId);
  Future<List<EpgProgram>> getEpgByDate(String channelId, DateTime date);
  Future<void> saveEpgPrograms(List<EpgProgram> programs);
}
