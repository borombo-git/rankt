import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:rankt/app.dart';
import 'package:rankt/shared/models/category.dart';
import 'package:rankt/shared/models/rank_item.dart';
import 'package:rankt/shared/models/ranking.dart';
import 'package:rankt/shared/services/image_resolver.dart';
import 'package:rankt/shared/services/openai_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');

  OpenAiService.initialize(dotenv.env['OPENAI_API_KEY'] ?? '');

  ImageResolver.initialize(
    tmdbApiKey: dotenv.env['TMDB_API_KEY'] ?? '',
    rawgApiKey: dotenv.env['RAWG_API_KEY'] ?? '',
    unsplashAccessKey: dotenv.env['UNSPLASH_ACCESS_KEY'] ?? '',
  );

  await Hive.initFlutter();
  Hive.registerAdapter(RankCategoryAdapter());
  Hive.registerAdapter(RankItemAdapter());
  Hive.registerAdapter(RankingAdapter());

  runApp(RanktApp());
}
