import 'package:isar/isar.dart';
import 'package:intl/intl.dart';

part 'epg_program_collection.g.dart';

@collection
class EpgProgramCollection {
  Id id = Isar.autoIncrement;

  late int channelId;
  late String title;
  String? description;
  String? category;

  late DateTime startTime;
  late DateTime endTime;

  String? posterUrl;
  String? backdropUrl;

  bool hasArchive = false;
  String? archiveUrl;
  bool isCurrentlyPlaying = false;

  List<String> genres = [];
  double? rating;
  String? director;
  List<String> actors = [];

  // Computed property for time range display
  String get timeRange {
    final startStr = DateFormat('HH:mm').format(startTime);
    final endStr = DateFormat('HH:mm').format(endTime);
    return '$startStr - $endStr';
  }

  @ignore
  Duration get duration => endTime.difference(startTime);
}
