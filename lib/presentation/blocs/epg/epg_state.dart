import 'package:equatable/equatable.dart';
import '../../../domain/entities/epg_program.dart';

abstract class EpgState extends Equatable {
  const EpgState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class EpgInitial extends EpgState {
  const EpgInitial();
}

/// Loading EPG data
class EpgLoading extends EpgState {
  const EpgLoading();
}

/// EPG data loaded with reminder tracking
class EpgLoaded extends EpgState {
  final Map<String, List<EpgProgram>> channelPrograms;
  final Set<String> programsWithReminders;
  final DateTime currentDate;
  final String? currentPlayingProgramId;
  final String? currentPlayingChannelId;
  final bool hasError;

  const EpgLoaded({
    required this.channelPrograms,
    required this.programsWithReminders,
    required this.currentDate,
    this.currentPlayingProgramId,
    this.currentPlayingChannelId,
    this.hasError = false,
  });

  /// Check if a specific program has a reminder
  bool hasReminder(String programId) {
    return programsWithReminders.contains(programId);
  }

  /// Check if a specific program is currently playing
  bool isCurrentlyPlaying(String programId) {
    return currentPlayingProgramId == programId;
  }

  /// Get programs for a specific channel
  List<EpgProgram> getProgramsForChannel(String channelId) {
    return channelPrograms[channelId] ?? [];
  }

  /// Get all channel IDs that have EPG data
  List<String> get channelIds {
    return channelPrograms.keys.toList();
  }

  /// Create a copy with updated properties
  EpgLoaded copyWith({
    Map<String, List<EpgProgram>>? channelPrograms,
    Set<String>? programsWithReminders,
    DateTime? currentDate,
    String? currentPlayingProgramId,
    String? currentPlayingChannelId,
    bool? hasError,
  }) {
    return EpgLoaded(
      channelPrograms: channelPrograms ?? this.channelPrograms,
      programsWithReminders:
          programsWithReminders ?? this.programsWithReminders,
      currentDate: currentDate ?? this.currentDate,
      currentPlayingProgramId:
          currentPlayingProgramId ?? this.currentPlayingProgramId,
      currentPlayingChannelId:
          currentPlayingChannelId ?? this.currentPlayingChannelId,
      hasError: hasError ?? this.hasError,
    );
  }

  @override
  List<Object?> get props => [
    channelPrograms,
    programsWithReminders,
    currentDate,
    currentPlayingProgramId,
    currentPlayingChannelId,
    hasError,
  ];
}

/// Error state with message
class EpgError extends EpgState {
  final String message;
  final Map<String, List<EpgProgram>>? cachedChannelPrograms;
  final Set<String>? cachedProgramsWithReminders;

  const EpgError({
    required this.message,
    this.cachedChannelPrograms,
    this.cachedProgramsWithReminders,
  });

  @override
  List<Object?> get props => [
    message,
    cachedChannelPrograms,
    cachedProgramsWithReminders,
  ];
}
