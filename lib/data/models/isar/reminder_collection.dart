import 'package:isar/isar.dart';

part 'reminder_collection.g.dart';

@collection
class ReminderCollection {
  Id id = Isar.autoIncrement;

  late String title;
  String? channelId;
  String? channelName;
  String? programId;

  late DateTime scheduledTime;

  @Enumerated(EnumType.name)
  late ReminderType type;

  @Enumerated(EnumType.name)
  late ReminderAction action;

  int minutesBefore = 5;
  bool isActive = true;

  @ignore
  Map<String, String> metadata = {};

  @ignore
  DateTime get notificationTime =>
      scheduledTime.subtract(Duration(minutes: minutesBefore));
}

enum ReminderType { program, manual, favorite }

enum ReminderAction { notificationOnly, autoSwitch }
