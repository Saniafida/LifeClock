import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/activity_provider.dart';
import '../widgets/activity_card.dart';
import '../themes/app_colors.dart';

class ActivityHistoryScreen extends StatefulWidget {
  const ActivityHistoryScreen({super.key});

  @override
  State<ActivityHistoryScreen> createState() => _ActivityHistoryScreenState();
}

class _ActivityHistoryScreenState extends State<ActivityHistoryScreen> {
  DateTime? _selectedDate;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (pickedDate != null) {
      setState(() => _selectedDate = pickedDate);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
              child: Row(
                children: [
                  const Text(
                    'Activity Logs',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: _pickDate,
                    icon: Icon(
                      _selectedDate == null ? Icons.calendar_month_rounded : Icons.event_available_rounded,
                      color: _selectedDate == null ? AppColors.slate600 : Theme.of(context).primaryColor,
                    ),
                  ),
                  if (_selectedDate != null)
                    IconButton(
                      onPressed: () => setState(() => _selectedDate = null),
                      icon: const Icon(Icons.close_rounded, color: AppColors.error),
                    ),
                ],
              ),
            ),

            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search logs...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: AppColors.slate100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
              ),
            ),

            if (_selectedDate != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Date: ${_selectedDate!.year}-${_selectedDate!.month}-${_selectedDate!.day}',
                        style: TextStyle(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // List
            Expanded(
              child: Consumer<ActivityProvider>(
                builder: (context, provider, child) {
                  final filtered = provider.activities.where((a) {
                    final matchesSearch = a.title.toLowerCase().contains(_searchQuery) ||
                                         a.category.toLowerCase().contains(_searchQuery);
                    final matchesDate = _selectedDate == null ||
                                       (a.startTime.year == _selectedDate!.year &&
                                        a.startTime.month == _selectedDate!.month &&
                                        a.startTime.day == _selectedDate!.day);
                    return matchesSearch && matchesDate;
                  }).toList();

                  if (filtered.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off_rounded, size: 64, color: AppColors.slate200),
                          const SizedBox(height: 16),
                          Text(
                            'No matching records found',
                            style: TextStyle(color: AppColors.slate500),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.only(top: 10, bottom: 20, left: 10, right: 10),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) => ActivityCard(activity: filtered[index]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
