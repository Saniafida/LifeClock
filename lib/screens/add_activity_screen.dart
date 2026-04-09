import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../providers/auth_provider.dart';
import '../models/activity_model.dart';
import '../providers/activity_provider.dart';
import '../services/notification_service.dart';
import '../themes/app_colors.dart';

class AddActivityScreen extends StatefulWidget {
  final ActivityModel? existingActivity;
  const AddActivityScreen({super.key, this.existingActivity});

  @override
  State<AddActivityScreen> createState() => _AddActivityScreenState();
}

class _AddActivityScreenState extends State<AddActivityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _categoryController = TextEditingController();
  final _noteController = TextEditingController();

  DateTime _startTime = DateTime.now();
  DateTime? _endTime;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.existingActivity != null) {
      final act = widget.existingActivity!;
      _titleController.text = act.title;
      _categoryController.text = act.category;
      if (act.note != null) _noteController.text = act.note!;
      _startTime = act.startTime;
      _endTime = act.endTime;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _categoryController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickTime(BuildContext context, {required bool isStart}) async {
    final initialTime = isStart 
        ? TimeOfDay.fromDateTime(_startTime) 
        : (_endTime != null ? TimeOfDay.fromDateTime(_endTime!) : TimeOfDay.now());

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Theme.of(context).primaryColor,
              onPrimary: Colors.white,
              onSurface: AppColors.slate900,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedTime != null) {
      final now = DateTime.now();
      setState(() {
        final newDateTime = DateTime(
          now.year,
          now.month,
          now.day,
          pickedTime.hour,
          pickedTime.minute,
        );

        if (isStart) {
          _startTime = newDateTime;
          if (_endTime != null && _endTime!.isBefore(_startTime)) {
            _endTime = _startTime.add(const Duration(hours: 1));
          }
        } else {
          _endTime = newDateTime;
        }
      });
    }
  }

  Future<void> _saveActivity() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (_endTime != null && _endTime!.isBefore(_startTime)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('End time cannot be earlier than start time.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final provider = context.read<ActivityProvider>();
      final authProvider = context.read<AuthProvider>();
      final userId = authProvider.user?.id ?? '00000000-0000-0000-0000-000000000000'; 
      
      final activity = ActivityModel(
        id: widget.existingActivity?.id ?? const Uuid().v4(),
        title: _titleController.text.trim(),
        category: _categoryController.text.trim(),
        startTime: _startTime,
        endTime: _endTime,
        duration: _endTime?.difference(_startTime),
        note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
        userId: userId,
        createdAt: widget.existingActivity?.createdAt ?? DateTime.now(),
      );

      if (widget.existingActivity != null) {
        await provider.updateActivity(activity);
      } else {
        await provider.addActivity(activity);
      }
      
      if (activity.startTime.isAfter(DateTime.now())) {
        await NotificationService.scheduleActivityNotification(
          id: activity.id.hashCode,
          title: 'Activity: ${activity.title}',
          body: 'It\'s time to start your ${activity.category} activity!',
          scheduledTime: activity.startTime,
        );
      }
      
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.existingActivity != null ? 'Activity updated!' : 'Activity saved!'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              leading: IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.pop(context),
              ),
              title: Text(widget.existingActivity != null ? 'Edit Log' : 'New Activity'),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(24),
              sliver: SliverToBoxAdapter(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Details",
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.slate500),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          labelText: 'What are you doing?',
                          prefixIcon: Icon(Icons.edit_note_rounded),
                        ),
                        textCapitalization: TextCapitalization.sentences,
                        validator: (val) => (val == null || val.isEmpty) ? 'Enter a title' : null,
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _categoryController,
                        decoration: const InputDecoration(
                          labelText: 'Category',
                          prefixIcon: Icon(Icons.grid_view_rounded),
                        ),
                        textCapitalization: TextCapitalization.words,
                        validator: (val) => (val == null || val.isEmpty) ? 'Enter a category' : null,
                      ),
                      
                      const SizedBox(height: 32),
                      const Text(
                        "Timing",
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.slate500),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTimePicker(
                              label: 'From',
                              icon: Icons.play_arrow_rounded,
                              time: _startTime,
                              onTap: () => _pickTime(context, isStart: true),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildTimePicker(
                              label: 'To',
                              icon: Icons.stop_rounded,
                              time: _endTime,
                              onTap: () => _pickTime(context, isStart: false),
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 32),
                      const Text(
                        "Additional",
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.slate500),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _noteController,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'Notes or thoughts...',
                          alignLabelWithHint: true,
                        ),
                      ),
                      
                      const SizedBox(height: 48),
                      _isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : ElevatedButton(
                              onPressed: _saveActivity,
                              child: Text(widget.existingActivity != null ? 'Update Log' : 'Start Logging'),
                            ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimePicker({required String label, required IconData icon, required DateTime? time, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Theme.of(context).dividerColor.withOpacity(0.1), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: Theme.of(context).primaryColor, size: 20),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.toUpperCase(), 
                  style: const TextStyle(
                    fontSize: 10, 
                    color: AppColors.slate400, 
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
                Text(
                  time == null ? 'Now' : TimeOfDay.fromDateTime(time).format(context),
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
