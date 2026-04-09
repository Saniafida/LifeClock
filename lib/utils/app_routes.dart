import 'package:flutter/material.dart';
import '../screens/dashboard_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/add_activity_screen.dart';
import '../screens/activity_history_screen.dart';
import '../screens/analytics_screen.dart';
import '../screens/main_navigation_screen.dart';
import '../screens/login_screen.dart';
import '../screens/signup_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String dashboard = '/dashboard';
  static const String addActivity = '/add-activity';
  static const String history = '/history';
  static const String analytics = '/analytics';
  static const String login = '/login';
  static const String signup = '/signup';

  static Map<String, WidgetBuilder> get routes => {
        splash: (context) => const SplashScreen(),
        dashboard: (context) => const MainNavigationScreen(),
        addActivity: (context) => const AddActivityScreen(),
        history: (context) => const ActivityHistoryScreen(),
        analytics: (context) => const AnalyticsScreen(),
        login: (context) => const LoginScreen(),
        signup: (context) => const SignupScreen(),
      };
}
