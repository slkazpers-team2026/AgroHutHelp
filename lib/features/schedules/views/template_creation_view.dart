import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/schedule_template_model.dart';
import '../models/schedule_day_model.dart';
import '../controllers/schedule_controller.dart';
import '../../auth/controllers/auth_controller.dart';

class TemplateCreationView extends ConsumerStatefulWidget {
  const TemplateCreationView({super.key});

  @override
  ConsumerState<TemplateCreationView> createState() => _TemplateCreationViewState();
}

class _TemplateCreationViewState extends ConsumerState<TemplateCreationView> {
  final _nameController = TextEditingController();
  final List<ScheduleDayModel> _days = [];

  void _addDay() {
    setState(() {
      _days.add(ScheduleDayModel(
        dayNumber: _days.length + 1,
        title: 'Day ${_days.length + 1}',
        applicationDetails: '',
        updatedAt: DateTime.now(),
      ));
    });
  }

  void _saveTemplate() async {
    final user = await ref.read(authControllerProvider.future);
    if (user == null || _nameController.text.isEmpty || _days.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please provide a name and at least one day')),
      );
      return;
    }

    final template = ScheduleTemplateModel(
      templateId: const Uuid().v4(),
      name: _nameController.text,
      createdBy: user.uid,
    );

    await ref.read(scheduleControllerProvider.notifier).createTemplate(template, _days);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Template created successfully')),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheduleState = ref.watch(scheduleControllerProvider);
    
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Create Template'),
        actions: [
          if (scheduleState.isLoading)
            const Center(child: Padding(padding: EdgeInsets.all(16.0), child: CircularProgressIndicator()))
          else
            TextButton(
              onPressed: _saveTemplate,
              child: const Text('SAVE', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24.0),
            color: Colors.white,
            child: TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Template Name',
                hintText: 'e.g., Tomato Growth Cycle',
                prefixIcon: Icon(Icons.label_outline),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Schedule Days', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                Text('${_days.length} Days', style: TextStyle(color: Colors.grey[600])),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _days.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.calendar_today_outlined, size: 48, color: Colors.grey[300]),
                        const SizedBox(height: 16),
                        const Text('No days added yet.', style: TextStyle(color: Colors.grey)),
                        const Text('Tap + to start building your schedule.', style: TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _days.length,
                    padding: const EdgeInsets.only(bottom: 80),
                    itemBuilder: (context, index) {
                      final day = _days[index];
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.blue[50],
                              child: Text('${day.dayNumber}', style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                            ),
                            title: TextFormField(
                              initialValue: day.applicationDetails,
                              decoration: const InputDecoration(
                                hintText: 'What needs to be done on this day?',
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                filled: false,
                              ),
                              maxLines: null,
                              onChanged: (val) {
                                _days[index] = day.copyWith(applicationDetails: val, updatedAt: DateTime.now());
                              },
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.red),
                              onPressed: () {
                                setState(() {
                                  _days.removeAt(index);
                                  for (int i = 0; i < _days.length; i++) {
                                    _days[i] = _days[i].copyWith(
                                      dayNumber: i + 1,
                                      title: 'Day ${i + 1}',
                                    );
                                  }
                                });
                              },
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addDay,
        icon: const Icon(Icons.add),
        label: const Text('Add Day'),
      ),
    );
  }
}
