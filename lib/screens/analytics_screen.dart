import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/activity_provider.dart';
import '../widgets/chart_widgets.dart';
import '../themes/app_colors.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Consumer<ActivityProvider>(
          builder: (context, provider, child) {
            if (provider.isLoading && provider.activities.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            if (provider.activities.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.query_stats_rounded, size: 80, color: AppColors.slate200),
                      const SizedBox(height: 16),
                      Text(
                        "No data for analytics yet",
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.slate800),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Start tracking activities to see your performance patterns.",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 14, color: AppColors.slate500),
                      ),
                    ],
                  ),
                ),
              );
            }

            // Analytics logic
            final categoryData = <String, Duration>{};
            final weeklyData = <int, Duration>{};
            final now = DateTime.now();
            final monday = now.subtract(Duration(days: now.weekday - 1));
            final startOfWeek = DateTime(monday.year, monday.month, monday.day);

            for (var activity in provider.activities) {
              final duration = activity.duration ?? (activity.endTime == null ? now.difference(activity.startTime) : Duration.zero);
              categoryData[activity.category] = (categoryData[activity.category] ?? Duration.zero) + duration;
              if (activity.startTime.isAfter(startOfWeek)) {
                weeklyData[activity.startTime.weekday] = (weeklyData[activity.startTime.weekday] ?? Duration.zero) + duration;
              }
            }

            return CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 100,
                  pinned: true,
                  flexibleSpace: FlexibleSpaceBar(
                    title: const Text(
                      'Analytics',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
                    ),
                    titlePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTopInsights(context, categoryData),
                        const SizedBox(height: 32),
                        const Text(
                          "Category Distribution",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16),
                        CategoryPieChart(categoryData: categoryData),
                        const SizedBox(height: 32),
                        const Text(
                          "Weekly Activity",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16),
                        WeeklyBarChart(weeklyData: weeklyData),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildTopInsights(BuildContext context, Map<String, Duration> categoryData) {
    String topCategory = "-";
    Duration maxDuration = Duration.zero;
    categoryData.forEach((key, value) {
      if (value > maxDuration) {
        maxDuration = value;
        topCategory = key;
      }
    });

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).primaryColor.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 32),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Most Active In",
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  topCategory,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
