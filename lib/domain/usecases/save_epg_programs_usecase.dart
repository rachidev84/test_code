import '../entities/epg_program.dart';
import '../repositories/epg_repository.dart';

class SaveEpgProgramsUseCase {
  final EpgRepository repository;

  SaveEpgProgramsUseCase({required this.repository});

  Future<void> call(List<EpgProgram> programs) async {
    if (programs.isNotEmpty) {
      await repository.saveEpgPrograms(programs);
    }
  }
}
