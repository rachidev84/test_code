import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/playlist.dart';
import '../../../domain/usecases/load_playlist_usecase.dart';

// Events
abstract class PlaylistEvent {}

class LoadPlaylists extends PlaylistEvent {}

class AddPlaylist extends PlaylistEvent {
  final Playlist playlist;
  AddPlaylist(this.playlist);
}

class DeletePlaylist extends PlaylistEvent {
  final String playlistId;
  DeletePlaylist(this.playlistId);
}

// States
abstract class PlaylistState {}

class PlaylistInitial extends PlaylistState {}

class PlaylistLoading extends PlaylistState {}

class PlaylistLoaded extends PlaylistState {
  final List<Playlist> playlists;
  PlaylistLoaded(this.playlists);
}

class PlaylistError extends PlaylistState {
  final String message;
  PlaylistError(this.message);
}

class PlaylistBloc extends Bloc<PlaylistEvent, PlaylistState> {
  final LoadPlaylistUseCase loadPlaylist;

  PlaylistBloc({required this.loadPlaylist}) : super(PlaylistInitial()) {
    on<LoadPlaylists>(_onLoadPlaylists);
    on<AddPlaylist>(_onAddPlaylist);
    on<DeletePlaylist>(_onDeletePlaylist);
  }

  Future<void> _onLoadPlaylists(
    LoadPlaylists event,
    Emitter<PlaylistState> emit,
  ) async {
    emit(PlaylistLoading());
    try {
      final playlists = await loadPlaylist();
      // Empty playlists is a valid state for first-time users
      emit(PlaylistLoaded(playlists));
    } catch (e) {
      // Only emit error for actual errors, not empty playlists
      if (e.toString().contains('Failed to get playlists')) {
        // For database errors, still show empty state
        emit(PlaylistLoaded([]));
      } else {
        emit(PlaylistError(e.toString()));
      }
    }
  }

  Future<void> _onAddPlaylist(
    AddPlaylist event,
    Emitter<PlaylistState> emit,
  ) async {
    try {
      // Load the M3U playlist and parse channels
      await loadPlaylist.repository.loadM3UPlaylist(
        event.playlist.url,
        event.playlist.name,
      );

      // Reload playlists to refresh the UI
      final playlists = await loadPlaylist();
      emit(PlaylistLoaded(playlists));
    } catch (e) {
      emit(PlaylistError('Failed to add playlist: ${e.toString()}'));
    }
  }

  Future<void> _onDeletePlaylist(
    DeletePlaylist event,
    Emitter<PlaylistState> emit,
  ) async {
    try {
      // Delete the playlist from the repository
      await loadPlaylist.repository.deletePlaylist(event.playlistId);

      // Reload playlists to refresh the UI
      final playlists = await loadPlaylist();
      emit(PlaylistLoaded(playlists));
    } catch (e) {
      emit(PlaylistError('Failed to delete playlist: ${e.toString()}'));
    }
  }
}
