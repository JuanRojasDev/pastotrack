import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app.dart';
import 'core/di/injection_container.dart';
import 'features/pasto/data/models/pasto_entry_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: '.env');

  await Hive.initFlutter();
  Hive.registerAdapter(PastoEntryModelAdapter());
  final cacheBox = await Hive.openBox<PastoEntryModel>('pasto_data_cache');

  await initDependencies(cacheBox);

  runApp(const PastoApp());
}
