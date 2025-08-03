import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/constants/theme_constants.dart';
import 'injection_container.dart' as di;
import 'presentation/pages/main_app.dart';
import 'presentation/blocs/playlist/playlist_bloc.dart';
import 'presentation/blocs/player/player_bloc.dart';
import 'presentation/blocs/epg/epg_bloc.dart';
import 'presentation/blocs/reminder/reminder_bloc.dart';
import 'presentation/blocs/settings/settings_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize dependency injection
  try {
    await di.init();
  } catch (e) {
    print('Dependency injection error: $e');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => di.sl<PlaylistBloc>()),
        BlocProvider(create: (context) => di.sl<PlayerBloc>()),
        BlocProvider(create: (context) => di.sl<EpgBloc>()),
        BlocProvider(create: (context) => di.sl<ReminderBloc>()),
        BlocProvider(create: (context) => di.sl<SettingsBloc>()),
      ],
      child: MaterialApp(
        title: 'IPTV Player Pro',
        theme: ThemeConstants.darkTheme,
        home: const MainApp(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
