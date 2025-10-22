// lib/main.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:planetic/features/events/data/datasources/events_remote_ds.dart';
import 'package:planetic/features/events/data/repositories/events_repository_impl.dart';
import 'package:planetic/features/events/presentation/provider/event_provider.dart';
import 'package:planetic/shared/providers/setting_provider.dart';
import 'package:planetic/features/auth/presentation/provider/user_provider.dart';
import 'package:provider/provider.dart';
import 'app/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  final FirebaseFirestore db = FirebaseFirestore.instance;

  final eventsRemote = EventsRemoteDataSource(db);
  final eventsRepo = EventsRepositoryImpl(eventsRemote);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(
          create: (_) => EventProvider(eventsRepo)..getEvents(),
        ),
      ],
      child: const Planetic(),
    ),
  );
}
