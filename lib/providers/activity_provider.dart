import 'package:flutter/foundation.dart';
import '../models/activity_model.dart';
import '../services/activity_service.dart';

class ActivityProvider with ChangeNotifier {
  final ActivityService _activityService;

  List<ActivityModel> _activities = [];
  bool _isLoading = false;
  String? _errorMessage;

  ActivityProvider(this._activityService);

  List<ActivityModel> get activities => _activities;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Fetches all activities for a given user from the service and updates UI.
  Future<void> fetchActivities(String userId) async {
    _setLoading(true);
    try {
      _activities = await _activityService.getActivities(userId);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  /// Creates an activity by sending to the service, and adds to local state upon success.
  Future<void> addActivity(ActivityModel activity) async {
    try {
      final newActivity = await _activityService.createActivity(activity);
      // Inserting at 0 assumes our default ordering is by most recently started.
      _activities.insert(0, newActivity);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  /// Updates an activity via the service and replaces the local element if successful.
  Future<void> updateActivity(ActivityModel activity) async {
    try {
      final updatedActivity = await _activityService.updateActivity(activity);
      final index = _activities.indexWhere((a) => a.id == updatedActivity.id);
      
      if (index != -1) {
        _activities[index] = updatedActivity;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  /// Deletes an activity via the service and removes it from the local list upon success.
  Future<void> deleteActivity(String activityId) async {
    try {
      await _activityService.deleteActivity(activityId);
      _activities.removeWhere((a) => a.id == activityId);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  /// Helper to toggle local loading flags smoothly.
  void _setLoading(bool value) {
    if (_isLoading != value) {
      _isLoading = value;
      notifyListeners();
    }
  }
}
