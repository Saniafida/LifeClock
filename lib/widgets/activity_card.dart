import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/activity_model.dart';
import '../providers/activity_provider.dart';
import '../screens/add_activity_screen.dart';
import '../themes/app_colors.dart';

class ActivityCard extends StatelessWidget {
  final ActivityModel activity;

  const ActivityCard({super.key, required this.activity});

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    return hours > 0 ? '${hours}h ${minutes}m' : '${minutes}m';
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;
    final isOngoing = activity.endTime == null;
    
    final startTimeStr = TimeOfDay.fromDateTime(activity.startTime).format(context);
    final endTimeStr = isOngoing 
        ? 'Active Now'
        : TimeOfDay.fromDateTime(activity.endTime!).format(context);

    final durationText = activity.duration != null 
        ? _formatDuration(activity.duration!) 
        : (isOngoing ? 'Running...' : '-');

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isOngoing ? primaryColor.withOpacity(0.4) : AppColors.slate200.withOpacity(0.5),
          width: isOngoing ? 2 : 1.5,
        ),
        boxShadow: isOngoing ? [
          BoxShadow(
            color: primaryColor.withOpacity(0.15),
            blurRadius: 15,
            offset: const Offset(0, 8),
          )
        ] : [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddActivityScreen(existingActivity: activity),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                children: [
                  // Category Icon with premium soft background
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: isOngoing ? LinearGradient(
                        colors: [primaryColor.withOpacity(0.2), primaryColor.withOpacity(0.05)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ) : LinearGradient(
                        colors: [AppColors.slate100, AppColors.slate50],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      _getCategoryIcon(activity.category),
                      color: isOngoing ? primaryColor : AppColors.slate600,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 20),
                  
                  // Main Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          activity.title,
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 19,
                            letterSpacing: -0.8,
                            color: isOngoing ? primaryColor : null,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(Icons.access_time_rounded, size: 16, color: AppColors.slate400),
                            const SizedBox(width: 6),
                            Text(
                              '$startTimeStr - $endTimeStr',
                              style: TextStyle(
                                color: AppColors.slate500,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Duration Badge with high contrast
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: isOngoing ? primaryColor : AppColors.slate100,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: isOngoing ? [
                            BoxShadow(
                              color: primaryColor.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            )
                          ] : null,
                        ),
                        child: Text(
                          durationText,
                          style: TextStyle(
                            color: isOngoing ? Colors.white : AppColors.slate800,
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Action indicator
                      Icon(Icons.arrow_forward_ios_rounded, color: AppColors.slate300, size: 14),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    category = category.toLowerCase();
    if (category.contains('work')) return Icons.work_outline_rounded;
    if (category.contains('health') || category.contains('gym')) return Icons.fitness_center_rounded;
    if (category.contains('study') || category.contains('learn')) return Icons.menu_book_rounded;
    if (category.contains('social')) return Icons.people_outline_rounded;
    if (category.contains('rest') || category.contains('sleep')) return Icons.bedtime_outlined;
    return Icons.category_outlined;
  }
}
