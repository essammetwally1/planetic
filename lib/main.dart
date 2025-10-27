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
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await Supabase.initialize(
    url: 'https://gfaqvflfrisjnltebamo.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImdmYXF2Zmxmcmlzam5sdGViYW1vIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjE0NzAwODYsImV4cCI6MjA3NzA0NjA4Nn0.TlIB4nz7-G9PzLY09JPEE9W0F8omHTnbzaOsMtY2uIM',
  );

  final db = FirebaseFirestore.instance;

  // Events (CRUD) stack
  final eventsRemote = EventsRemoteDataSource(db);
  final eventsRepo = EventsRepositoryImpl(eventsRemote);

  // Maps stack
  final mapEventsRepo = MapEventsRepositoryImpl();
  final getEventPins = GetEventPins(mapEventsRepo);
  final locationRepo = LocationRepositoryImpl();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => EventProvider(eventsRepo)),
        ChangeNotifierProvider(
          create: (_) => MapProvider(getEventPins, locationRepo)..load(),
        ),
      ],
      child: const Planetic(),
    ),
  );
}
