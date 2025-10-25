// lib/main.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:planetic/features/maps/data/events_repository_impl.dart';
import 'package:provider/provider.dart';

import 'package:planetic/features/events/data/datasources/events_remote_ds.dart';
import 'package:planetic/features/events/data/repositories/events_repository_impl.dart';
import 'package:planetic/features/events/presentation/provider/event_provider.dart';

import 'package:planetic/features/maps/data/location_repository_impl.dart';
import 'package:planetic/features/maps/domain/usecases/get_event_pins.dart';
import 'package:planetic/features/maps/presentation/provider/map_provider.dart';

import 'package:planetic/shared/providers/setting_provider.dart';
import 'package:planetic/features/auth/presentation/provider/user_provider.dart';

import 'app/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  final db = FirebaseFirestore.instance;

  // Events (CRUD) stack
  final eventsRemote = EventsRemoteDataSource(db);
  final eventsRepo = EventsRepositoryImpl(eventsRemote);

  // Maps stack
  final mapEventsRepo = MapEventsRepositoryImpl();
  final getEventPins = GetEventPins(mapEventsRepo); // << inject here
  final locationRepo = LocationRepositoryImpl();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(
          create: (_) => EventProvider(eventsRepo)..getEvents(),
        ),
        ChangeNotifierProvider(
          create: (_) => MapProvider(getEventPins, locationRepo)..load(),
        ),
      ],
      child: const Planetic(),
    ),
  );
}
