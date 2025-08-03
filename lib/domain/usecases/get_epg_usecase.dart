import '../entities/epg_program.dart';
import '../repositories/epg_repository.dart';

class GetEpgUseCase {
  final EpgRepository repository;

  GetEpgUseCase({required this.repository});

  Future<List<EpgProgram>> call(String channelId) async {
    return await repository.getEpgPrograms(channelId);
  }
}
