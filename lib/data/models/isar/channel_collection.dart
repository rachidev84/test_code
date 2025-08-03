import 'package:isar/isar.dart';

part 'channel_collection.g.dart';

@collection
class ChannelCollection {
  Id id = Isar.autoIncrement;

  late int playlistId;
  late String name;
  late String streamUrl;

  String? logoUrl;
  late String groupTitle;
  String? tvgId;
  String? tvgName;
  String? tvgShift;

  bool hasEpg = false;
  bool hasCatchup = false;
  int catchupDays = 0;
  String? catchupSource;

  // User customizations (CRITICAL: preserve during updates)
  bool isFavorite = false;
  bool isHidden = false;
  int customOrder = 0;
  String? userNotes;
  bool isDeleted = false; // Mark as deleted instead of removing

  // Metadata
  late DateTime addedAt;
  DateTime? lastWatched;

  @Index()
  List<String> get searchTerms => [name, groupTitle];
}
