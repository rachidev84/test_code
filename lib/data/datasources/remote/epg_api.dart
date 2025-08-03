import 'package:dio/dio.dart';
import '../../../domain/entities/epg_program.dart';

abstract class EpgApi {
  Future<List<EpgProgram>> getEpgPrograms(String channelId);
  Future<List<EpgProgram>> getEpgByDate(String channelId, DateTime date);
}

class EpgApiImpl implements EpgApi {
  final Dio dio;

  EpgApiImpl({required this.dio});

  @override
  Future<List<EpgProgram>> getEpgPrograms(String channelId) async {
    // TODO: Implement API call
    throw UnimplementedError();
  }

  @override
  Future<List<EpgProgram>> getEpgByDate(String channelId, DateTime date) async {
    // TODO: Implement API call
    throw UnimplementedError();
  }
}
