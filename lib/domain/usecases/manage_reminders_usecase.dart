import '../entities/reminder.dart';
import '../repositories/reminder_repository.dart';

class ManageRemindersUseCase {
  final ReminderRepository repository;

  ManageRemindersUseCase({required this.repository});

  Future<List<Reminder>> getReminders() async {
    return await repository.getReminders();
  }

  Future<Reminder> createReminder(Reminder reminder) async {
    return await repository.createReminder(reminder);
  }

  Future<void> deleteReminder(String id) async {
    await repository.deleteReminder(id);
  }

  Future<void> updateReminder(Reminder reminder) async {
    await repository.updateReminder(reminder);
  }
}
