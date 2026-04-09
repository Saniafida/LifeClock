import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/activity_model.dart';

class ActivityService {
  final SupabaseClient _client;
  static const String _tableName = 'activities';

  ActivityService({SupabaseClient? client}) 
      : _client = client ?? Supabase.instance.client;

  /// Creates a new activity in the database.
  Future<ActivityModel> createActivity(ActivityModel activity) async {
    try {
      final data = await _client
          .from(_tableName)
          .insert(activity.toJson())
          .select()
          .single();

      return ActivityModel.fromJson(data);
    } on PostgrestException catch (e) {
      throw Exception('Database error creating activity: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error creating activity: $e');
    }
  }

  /// Fetches a list of activities for a specific user.
  /// Typically orders them descending by the time they started.
  Future<List<ActivityModel>> getActivities(String userId) async {
    try {
      final data = await _client
          .from(_tableName)
          .select()
          .eq('user_id', userId)
          .order('start_time', ascending: false);

      return (data as List).map((json) => ActivityModel.fromJson(json)).toList();
    } on PostgrestException catch (e) {
      throw Exception('Database error fetching activities: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error fetching activities: $e');
    }
  }

  /// Updates an existing activity with new details.
  Future<ActivityModel> updateActivity(ActivityModel activity) async {
    try {
      // Isolate the payload. We shouldn't mutate strictly immutable fields like id/created_at
      // but re-passing existing data is generally safe for simple updates.
      final payload = activity.toJson();
      
      final data = await _client
          .from(_tableName)
          .update(payload)
          .eq('id', activity.id)
          .select()
          .single();

      return ActivityModel.fromJson(data);
    } on PostgrestException catch (e) {
      throw Exception('Database error updating activity: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error updating activity: $e');
    }
  }

  /// Deletes an activity from the database using its unique identifier.
  Future<void> deleteActivity(String activityId) async {
    try {
      await _client
          .from(_tableName)
          .delete()
          .eq('id', activityId);
    } on PostgrestException catch (e) {
      throw Exception('Database error deleting activity: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error deleting activity: $e');
    }
  }
}
