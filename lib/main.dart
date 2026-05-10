import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/speech/speech_service.dart';
import 'data/models/note.dart';
import 'data/notes_repository.dart';
import 'data/settings_repository.dart';
import 'providers/notes_provider.dart';
import 'providers/settings_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Status / navigation chrome: true-black, content sits on top.
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.black,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  // intl locale data — DateFormat('EEEE', 'ar') etc. need this preloaded.
  await initializeDateFormatting('ar', null);
  await initializeDateFormatting('en_US', null);
  // Fonts: handled inside CortexApp via a FutureBuilder gate so the very
  // first rendered frame already has the IBM Plex metrics. See app.dart.

  // Hive (Notes).
  await Hive.initFlutter();
  Hive.registerAdapter(NoteAdapter());
  final notesBox = await Hive.openBox<Note>(NotesRepository.boxName);
  final notesRepo = NotesRepository(notesBox);

  // SharedPreferences (settings).
  final prefs = await SharedPreferences.getInstance();
  final settingsRepo = SettingsRepository(prefs);

  // One-time data migration: purge legacy demo notes from pre-v2 installs so
  // upgraders don't carry the seed forward into the cleaned-up app.
  if (settingsRepo.dataVersion < SettingsRepository.currentDataVersion) {
    await notesBox.clear();
    await settingsRepo.setDataVersion(SettingsRepository.currentDataVersion);
  }

  // Speech is a long-lived service; init lazily on first use.
  final speech = SpeechService();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider(settingsRepo)),
        ChangeNotifierProvider(create: (_) => NotesProvider(notesRepo)),
        Provider<SpeechService>.value(value: speech),
      ],
      child: CortexApp(speech: speech),
    ),
  );
}
