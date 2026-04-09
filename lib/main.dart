import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'services/supabase_client.dart';
import 'utils/app_routes.dart';
import 'themes/theme_data.dart';
import 'package:provider/provider.dart';
import 'providers/activity_provider.dart';
import 'providers/auth_provider.dart';
import 'services/activity_service.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await dotenv.load(fileName: ".env");
    await SupabaseService.initialize();
    await NotificationService.init();
  } catch (e) {
    debugPrint("Failed to initialize Supabase: $e");
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => ActivityProvider(ActivityService()),
        ),
      ],
      child: const LifeClockApp(),
    ),
  );
}

class LifeClockApp extends StatelessWidget {
  const LifeClockApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LifeClock – Personal Time Analyzer',
      theme: AppThemeData.lightTheme,
      darkTheme: AppThemeData.darkTheme,
      themeMode: ThemeMode.system, // Dynamically switches between Light & Dark modes
      initialRoute: AppRoutes.splash,
      routes: AppRoutes.routes,
      debugShowCheckedModeBanner: false,
    );
  }
}
