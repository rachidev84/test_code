import 'package:dio/dio.dart';
import '../../../domain/entities/channel.dart';

abstract class XtreamApi {
  Future<List<Channel>> getChannels(
    String username,
    String password,
    String server,
  );
  Future<String> getStreamUrl(
    String username,
    String password,
    String server,
    String streamId,
  );
}

class XtreamApiImpl implements XtreamApi {
  final Dio dio;

  XtreamApiImpl({required this.dio});

  @override
  Future<List<Channel>> getChannels(
    String username,
    String password,
    String server,
  ) async {
    // TODO: Implement API call
    throw UnimplementedError();
  }

  @override
  Future<String> getStreamUrl(
    String username,
    String password,
    String server,
    String streamId,
  ) async {
    // TODO: Implement API call
    throw UnimplementedError();
  }
}
