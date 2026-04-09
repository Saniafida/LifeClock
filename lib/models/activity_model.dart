class ActivityModel {
  final String id;
  final String title;
  final String category;
  final DateTime startTime;
  final DateTime? endTime;
  final Duration? duration;
  final String? note;
  final String userId;
  final DateTime createdAt;

  const ActivityModel({
    required this.id,
    required this.title,
    required this.category,
    required this.startTime,
    this.endTime,
    this.duration,
    this.note,
    required this.userId,
    required this.createdAt,
  });

  factory ActivityModel.fromJson(Map<String, dynamic> json) {
    return ActivityModel(
      id: json['id'] as String,
      title: json['title'] as String,
      category: json['category'] as String,
      startTime: DateTime.parse(json['start_time'] as String),
      endTime: json['end_time'] != null
          ? DateTime.parse(json['end_time'] as String)
          : null,
      // Assuming duration is stored in seconds in the database
      duration: json['duration'] != null
          ? Duration(seconds: json['duration'] as int)
          : null,
      note: json['note'] as String?,
      userId: json['user_id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'start_time': startTime.toIso8601String(),
      if (endTime != null) 'end_time': endTime!.toIso8601String(),
      if (duration != null) 'duration': duration!.inSeconds,
      if (note != null) 'note': note,
      'user_id': userId,
      'created_at': createdAt.toIso8601String(),
    };
  }

  ActivityModel copyWith({
    String? id,
    String? title,
    String? category,
    DateTime? startTime,
    DateTime? endTime,
    Duration? duration,
    String? note,
    String? userId,
    DateTime? createdAt,
  }) {
    return ActivityModel(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      duration: duration ?? this.duration,
      note: note ?? this.note,
      userId: userId ?? this.userId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
