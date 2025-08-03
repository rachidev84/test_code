import 'package:equatable/equatable.dart';
import '../../../domain/entities/epg_program.dart';
import '../../../domain/entities/reminder.dart';

abstract class EpgEvent extends Equatable {
  const EpgEvent();

  @override
  List<Object?> get props => [];
}

/// Load EPG data for specific channel and date
class LoadEpgEvent extends EpgEvent {
  final String channelId;
  final DateTime date;

  const LoadEpgEvent({required this.channelId, required this.date});

  @override
  List<Object?> get props => [channelId, date];
}

/// Refresh EPG for multiple channels
class RefreshEpgEvent extends EpgEvent {
  final List<String> channelIds;
  final DateTime date;

  const RefreshEpgEvent({required this.channelIds, required this.date});

  @override
  List<Object?> get props => [channelIds, date];
}

/// Add reminder and update EPG visual state
class AddReminderToEpgEvent extends EpgEvent {
  final Reminder reminder;
  final String programId;

  const AddReminderToEpgEvent({
    required this.reminder,
    required this.programId,
  });

  @override
  List<Object?> get props => [reminder, programId];
}

/// Remove reminder and update EPG visual state
class RemoveReminderFromEpgEvent extends EpgEvent {
  final String programId;

  const RemoveReminderFromEpgEvent({required this.programId});

  @override
  List<Object?> get props => [programId];
}

/// Smart toggle for reminder (add/remove)
class ToggleProgramReminderEvent extends EpgEvent {
  final EpgProgram program;
  final Reminder? existingReminder;

  const ToggleProgramReminderEvent({
    required this.program,
    this.existingReminder,
  });

  @override
  List<Object?> get props => [program, existingReminder];
}

/// Update current playing program for visual indicators
class UpdateCurrentPlayingEvent extends EpgEvent {
  final String? currentProgramId;
  final String? currentChannelId;

  const UpdateCurrentPlayingEvent({
    this.currentProgramId,
    this.currentChannelId,
  });

  @override
  List<Object?> get props => [currentProgramId, currentChannelId];
}
