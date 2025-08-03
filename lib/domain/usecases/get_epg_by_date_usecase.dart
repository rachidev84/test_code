import '../entities/epg_program.dart';
import '../repositories/epg_repository.dart';

class GetEpgByDateUseCase {
  final EpgRepository repository;

  GetEpgByDateUseCase({required this.repository});

  Future<List<EpgProgram>> call(String channelId, DateTime date) async {
    return await repository.getEpgByDate(channelId, date);
  }
}
