import 'package:flutter_bloc/flutter_bloc.dart';

// Events
abstract class PlayerEvent {}

class PlayChannel extends PlayerEvent {
  final String channelId;
  PlayChannel(this.channelId);
}

class PausePlayer extends PlayerEvent {}

class ResumePlayer extends PlayerEvent {}

class StopPlayer extends PlayerEvent {}

// States
abstract class PlayerState {}

class PlayerInitial extends PlayerState {}

class PlayerLoading extends PlayerState {}

class PlayerPlaying extends PlayerState {
  final String channelId;
  PlayerPlaying(this.channelId);
}

class PlayerPaused extends PlayerState {}

class PlayerError extends PlayerState {
  final String message;
  PlayerError(this.message);
}

class PlayerBloc extends Bloc<PlayerEvent, PlayerState> {
  PlayerBloc() : super(PlayerInitial()) {
    on<PlayChannel>(_onPlayChannel);
    on<PausePlayer>(_onPausePlayer);
    on<ResumePlayer>(_onResumePlayer);
    on<StopPlayer>(_onStopPlayer);
  }

  Future<void> _onPlayChannel(
    PlayChannel event,
    Emitter<PlayerState> emit,
  ) async {
    emit(PlayerLoading());
    try {
      // TODO: Implement channel playing logic
      emit(PlayerPlaying(event.channelId));
    } catch (e) {
      emit(PlayerError(e.toString()));
    }
  }

  Future<void> _onPausePlayer(
    PausePlayer event,
    Emitter<PlayerState> emit,
  ) async {
    emit(PlayerPaused());
  }

  Future<void> _onResumePlayer(
    ResumePlayer event,
    Emitter<PlayerState> emit,
  ) async {
    // TODO: Implement resume logic
  }

  Future<void> _onStopPlayer(
    StopPlayer event,
    Emitter<PlayerState> emit,
  ) async {
    emit(PlayerInitial());
  }
}
