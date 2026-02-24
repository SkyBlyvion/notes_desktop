import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'app.dart';
import 'data/app_db.dart';
import 'data/notes_repository.dart';
import 'features/notes/notes_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Desktop SQLite FFI init
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  final db = AppDb();
  await db.open();

  final repo = NotesRepository(db);

  runApp(
    MultiProvider(
      providers: [
        Provider<AppDb>.value(value: db),
        Provider<NotesRepository>.value(value: repo),
        ChangeNotifierProvider<NotesController>(
          create: (_) => NotesController(repo)..bootstrap(),
        ),
      ],
      child: const NotesApp(),
    ),
  );
}