import 'package:isar/isar.dart';

part 'performance_event_collection.g.dart';

@collection
class PerformanceEventCollection {
  Id id = Isar.autoIncrement;

  @Enumerated(EnumType.name)
  late EventType type;

  String? channelId;
  String? channelName;

  late DateTime timestamp;

  // Duration in milliseconds
  int? duration;

  // Metadata as JSON string
  String? metadata;

  double? networkSpeed;
  int? pingMs;
  String? errorMessage;
}

enum EventType {
  streamStart,
  streamStop,
  buffering,
  error,
  qualityChange,
  networkChange,
  channelSwitch,
}
