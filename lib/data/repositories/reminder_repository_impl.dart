import '../../domain/entities/reminder.dart' as domain;
import '../../domain/repositories/reminder_repository.dart';
import '../services/isar_database_service.dart';
import '../models/isar/reminder_collection.dart';

class ReminderRepositoryImpl implements ReminderRepository {
  final IsarDatabaseService _databaseService;

  ReminderRepositoryImpl(this._databaseService);

  @override
  Future<List<domain.Reminder>> getReminders() async {
    try {
      final collections = await _databaseService.getActiveReminders();
      return collections.map(_convertToDomainEntity).toList();
    } catch (e) {
      throw Exception('Failed to get reminders: $e');
    }
  }

  @override
  Future<domain.Reminder> createReminder(domain.Reminder reminder) async {
    try {
      final collection = _convertToCollection(reminder);
      await _databaseService.saveReminder(collection);
      return _convertToDomainEntity(collection);
    } catch (e) {
      throw Exception('Failed to create reminder: $e');
    }
  }

  @override
  Future<void> updateReminder(domain.Reminder reminder) async {
    try {
      final collection = _convertToCollection(reminder);
      await _databaseService.saveReminder(collection);
    } catch (e) {
      throw Exception('Failed to update reminder: $e');
    }
  }

  @override
  Future<void> deleteReminder(String id) async {
    try {
      final reminderId = int.tryParse(id);
      if (reminderId != null) {
        // Mark as inactive instead of deleting
        final reminders = await _databaseService.getActiveReminders();
        final reminder = reminders.firstWhere((r) => r.id == reminderId);
        reminder.isActive = false;
        await _databaseService.saveReminder(reminder);
      }
    } catch (e) {
      throw Exception('Failed to delete reminder: $e');
    }
  }

  // Helper method to convert Isar collection to domain entity
  domain.Reminder _convertToDomainEntity(ReminderCollection collection) {
    return domain.Reminder(
      id: collection.id.toString(),
      title: collection.title,
      channelId: collection.channelId,
      channelName: collection.channelName,
      scheduledTime: collection.scheduledTime,
      type: _convertReminderType(collection.type),
      action: _convertReminderAction(collection.action),
      minutesBefore: collection.minutesBefore,
      isActive: collection.isActive,
    );
  }

  // Helper method to convert domain entity to Isar collection
  ReminderCollection _convertToCollection(domain.Reminder reminder) {
    return ReminderCollection()
      ..id = int.tryParse(reminder.id) ?? 0
      ..title = reminder.title
      ..channelId = reminder.channelId
      ..channelName = reminder.channelName
      ..scheduledTime = reminder.scheduledTime
      ..type = _convertToReminderType(reminder.type)
      ..action = _convertToReminderAction(reminder.action)
      ..minutesBefore = reminder.minutesBefore
      ..isActive = reminder.isActive;
  }

  // Helper methods for enum conversion
  domain.ReminderType _convertReminderType(ReminderType type) {
    switch (type) {
      case ReminderType.program:
        return domain.ReminderType.program;
      case ReminderType.manual:
        return domain.ReminderType.manual;
      case ReminderType.favorite:
        return domain.ReminderType.favorite;
    }
  }

  ReminderType _convertToReminderType(domain.ReminderType type) {
    switch (type) {
      case domain.ReminderType.program:
        return ReminderType.program;
      case domain.ReminderType.manual:
        return ReminderType.manual;
      case domain.ReminderType.favorite:
        return ReminderType.favorite;
      case domain.ReminderType.recording:
        return ReminderType.manual; // Map recording to manual for now
    }
  }

  domain.ReminderAction _convertReminderAction(ReminderAction action) {
    switch (action) {
      case ReminderAction.notificationOnly:
        return domain.ReminderAction.notificationOnly;
      case ReminderAction.autoSwitch:
        return domain.ReminderAction.autoSwitch;
    }
  }

  ReminderAction _convertToReminderAction(domain.ReminderAction action) {
    switch (action) {
      case domain.ReminderAction.notificationOnly:
        return ReminderAction.notificationOnly;
      case domain.ReminderAction.autoSwitch:
        return ReminderAction.autoSwitch;
      case domain.ReminderAction.recordProgram:
        return ReminderAction
            .notificationOnly; // Map recordProgram to notificationOnly for now
    }
  }
}
