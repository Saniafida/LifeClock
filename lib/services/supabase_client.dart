import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart';

class SupabaseService {
  static Future<void> initialize() async {
    try {
      final String supabaseUrl = dotenv.env['SUPABASE_URL'] ?? 'https://txeddswiiivengwsxxpr.supabase.co';
      final String supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'] ?? 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InR4ZWRkc3dpaWl2ZW5nd3N4eHByIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzU0NTQxMjUsImV4cCI6MjA5MTAzMDEyNX0.X0S-76Ki3Zwn7426OYEEDcnfzHypNnYZ67RL3GWTMCQ';

      if (supabaseUrl.isEmpty || supabaseUrl.contains('your_supabase_url')) {
        throw Exception('Invalid or missing Supabase credentials in .env file.');
      }

      await Supabase.initialize(
        url: supabaseUrl,
        anonKey: supabaseAnonKey,
      );
      
      debugPrint('Supabase initialized successfully.');
    } catch (e) {
      debugPrint('Error initializing Supabase: $e');
      rethrow;
    }
  }

  /// Global access to the initialized Supabase client instance
  static SupabaseClient get client => Supabase.instance.client;
}
