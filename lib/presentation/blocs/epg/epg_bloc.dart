import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/epg_program.dart';
import '../../../domain/entities/reminder.dart';
import '../../../domain/usecases/get_epg_usecase.dart';
import '../../../domain/usecases/manage_reminders_usecase.dart';
import 'epg_event.dart';
import 'epg_state.dart';

class EpgBloc extends Bloc<EpgEvent, EpgState> {
  final GetEpgUseCase getEpg;
  final ManageRemindersUseCase manageReminders;

  EpgBloc({required this.getEpg, required this.manageReminders})
    : super(const EpgInitial()) {
    on<LoadEpgEvent>(_onLoadEpg);
    on<RefreshEpgEvent>(_onRefreshEpg);
    on<AddReminderToEpgEvent>(_onAddReminderToEpg);
    on<RemoveReminderFromEpgEvent>(_onRemoveReminderFromEpg);
    on<ToggleProgramReminderEvent>(_onToggleProgramReminder);
    on<UpdateCurrentPlayingEvent>(_onUpdateCurrentPlaying);
  }

  /// Load EPG data for specific channel and date
  Future<void> _onLoadEpg(LoadEpgEvent event, Emitter<EpgState> emit) async {
    emit(const EpgLoading());

    try {
      // Load EPG data for the channel
      final programs = await getEpg(event.channelId);

      // Load existing reminders to track visual indicators
      final reminders = await manageReminders.getReminders();
      final programsWithReminders = _extractProgramIdsFromReminders(reminders);

      // Create channel programs map
      final channelPrograms = <String, List<EpgProgram>>{
        event.channelId: programs,
      };

      emit(
        EpgLoaded(
          channelPrograms: channelPrograms,
          programsWithReminders: programsWithReminders,
          currentDate: event.date,
        ),
      );
    } catch (e) {
      // For first-time users or when no EPG data exists, show empty state
      if (e.toString().contains('No EPG data') ||
          e.toString().contains('Failed to get EPG')) {
        emit(
          EpgLoaded(
            channelPrograms: <String, List<EpgProgram>>{},
            programsWithReminders: <String>{},
            currentDate: event.date,
          ),
        );
      } else {
        emit(EpgError(message: e.toString()));
      }
    }
  }

  /// Refresh EPG for multiple channels
  Future<void> _onRefreshEpg(
    RefreshEpgEvent event,
    Emitter<EpgState> emit,
  ) async {
    if (state is EpgLoaded) {
      final currentState = state as EpgLoaded;
      emit(const EpgLoading());

      try {
        final newChannelPrograms = <String, List<EpgProgram>>{};

        // Load EPG for each channel
        for (final channelId in event.channelIds) {
          final programs = await getEpg(channelId);
          newChannelPrograms[channelId] = programs;
        }

        // Load existing reminders
        final reminders = await manageReminders.getReminders();
        final programsWithReminders = _extractProgramIdsFromReminders(
          reminders,
        );

        emit(
          EpgLoaded(
            channelPrograms: newChannelPrograms,
            programsWithReminders: programsWithReminders,
            currentDate: event.date,
            currentPlayingProgramId: currentState.currentPlayingProgramId,
            currentPlayingChannelId: currentState.currentPlayingChannelId,
          ),
        );
      } catch (e) {
        emit(
          EpgError(
            message: e.toString(),
            cachedChannelPrograms: currentState.channelPrograms,
            cachedProgramsWithReminders: currentState.programsWithReminders,
          ),
        );
      }
    }
  }

  /// Add reminder and update EPG visual state
  Future<void> _onAddReminderToEpg(
    AddReminderToEpgEvent event,
    Emitter<EpgState> emit,
  ) async {
    if (state is EpgLoaded) {
      final currentState = state as EpgLoaded;

      try {
        // Add the reminder
        await manageReminders.createReminder(event.reminder);

        // Update visual state
        final updatedReminders = Set<String>.from(
          currentState.programsWithReminders,
        );
        updatedReminders.add(event.programId);

        emit(currentState.copyWith(programsWithReminders: updatedReminders));
      } catch (e) {
        emit(currentState.copyWith(hasError: true));
      }
    }
  }

  /// Remove reminder and update EPG visual state
  Future<void> _onRemoveReminderFromEpg(
    RemoveReminderFromEpgEvent event,
    Emitter<EpgState> emit,
  ) async {
    if (state is EpgLoaded) {
      final currentState = state as EpgLoaded;

      try {
        // Find and delete the reminder
        final reminders = await manageReminders.getReminders();
        final reminderToDelete = reminders.firstWhere(
          (r) => r.metadata['programId'] == event.programId,
          orElse: () => throw Exception('Reminder not found'),
        );

        await manageReminders.deleteReminder(reminderToDelete.id);

        // Update visual state
        final updatedReminders = Set<String>.from(
          currentState.programsWithReminders,
        );
        updatedReminders.remove(event.programId);

        emit(currentState.copyWith(programsWithReminders: updatedReminders));
      } catch (e) {
        emit(currentState.copyWith(hasError: true));
      }
    }
  }

  /// Smart toggle for reminder (add/remove)
  Future<void> _onToggleProgramReminder(
    ToggleProgramReminderEvent event,
    Emitter<EpgState> emit,
  ) async {
    if (state is EpgLoaded) {
      final currentState = state as EpgLoaded;

      try {
        if (event.existingReminder != null) {
          // Remove existing reminder
          await manageReminders.deleteReminder(event.existingReminder!.id);

          final updatedReminders = Set<String>.from(
            currentState.programsWithReminders,
          );
          updatedReminders.remove(event.program.id);

          emit(currentState.copyWith(programsWithReminders: updatedReminders));
        } else {
          // Create new reminder
          final reminder = Reminder(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            title: event.program.title,
            channelId: event.program.channelId,
            scheduledTime: event.program.startTime.subtract(
              const Duration(minutes: 5),
            ),
            type: ReminderType.program,
            metadata: {
              'programId': event.program.id,
              'startTime': event.program.startTime.toIso8601String(),
              'endTime': event.program.endTime.toIso8601String(),
            },
          );

          await manageReminders.createReminder(reminder);

          final updatedReminders = Set<String>.from(
            currentState.programsWithReminders,
          );
          updatedReminders.add(event.program.id);

          emit(currentState.copyWith(programsWithReminders: updatedReminders));
        }
      } catch (e) {
        emit(currentState.copyWith(hasError: true));
      }
    }
  }

  /// Update current playing program for visual indicators
  void _onUpdateCurrentPlaying(
    UpdateCurrentPlayingEvent event,
    Emitter<EpgState> emit,
  ) {
    if (state is EpgLoaded) {
      final currentState = state as EpgLoaded;

      emit(
        currentState.copyWith(
          currentPlayingProgramId: event.currentProgramId,
          currentPlayingChannelId: event.currentChannelId,
        ),
      );
    }
  }

  /// Extract program IDs from reminders for visual tracking
  Set<String> _extractProgramIdsFromReminders(List<Reminder> reminders) {
    return reminders
        .where((r) => r.isActive)
        .map((r) => r.metadata['programId'] as String? ?? '')
        .where((id) => id.isNotEmpty)
        .toSet();
  }
}
