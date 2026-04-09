import 'package:supabase/supabase.dart';

void main() async {
  final supabaseUrl = 'https://txeddswiiivengwsxxpr.supabase.co';
  final supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InR4ZWRkc3dpaWl2ZW5nd3N4eHByIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzU0NTQxMjUsImV4cCI6MjA5MTAzMDEyNX0.X0S-76Ki3Zwn7426OYEEDcnfzHypNnYZ67RL3GWTMCQ';

  final client = SupabaseClient(supabaseUrl, supabaseAnonKey);

  try {
    final activity = {
      'id': '11111111-1111-1111-1111-111111111111',
      'title': 'Test Activity',
      'category': 'Test Category',
      'start_time': DateTime.now().toIso8601String(),
      'user_id': '00000000-0000-0000-0000-000000000000',
      'created_at': DateTime.now().toIso8601String(),
    };

    final response = await client
        .from('activities')
        .insert(activity)
        .select()
        .single();
    print('Success: $response');
  } catch (e) {
    print('Exception: $e');
  }
}
