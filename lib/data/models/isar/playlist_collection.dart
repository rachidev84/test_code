import 'package:isar/isar.dart';

part 'playlist_collection.g.dart';

@collection
class PlaylistCollection {
  Id id = Isar.autoIncrement;

  late String name;
  late String url;

  @Enumerated(EnumType.name)
  late PlaylistType type;

  String? username;
  String? password;

  DateTime createdAt = DateTime.now();
  DateTime lastUpdated = DateTime.now();

  bool autoUpdate = true;
  int channelCount = 0;
  int movieCount = 0;
  int seriesCount = 0;

  @Index()
  List<String> get searchTerms => [name, url];
}

enum PlaylistType { m3u, xtreamCodes }
