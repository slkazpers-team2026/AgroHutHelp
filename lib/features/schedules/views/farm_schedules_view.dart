import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/schedule_day_model.dart';
import '../controllers/schedule_controller.dart';

class FarmSchedulesView extends ConsumerWidget {
  final String farmId;
  const FarmSchedulesView({super.key, required this.farmId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheduleStream = ref.watch(farmScheduleStreamProvider(farmId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Farm Schedule'),
      ),
      body: scheduleStream.when(
        data: (days) {
          if (days.isEmpty) {
            return Center(
              child: ElevatedButton(
                onPressed: () => _showAssignTemplateDialog(context, ref, farmId),
                child: const Text('Assign Template'),
              ),
            );
          }
          return ListView.builder(
            itemCount: days.length,
            itemBuilder: (context, index) {
              final day = days[index];
              return ListTile(
                title: Text(day.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(day.applicationDetails),
                trailing: Text(day.status.toUpperCase(), style: TextStyle(
                  color: day.status == 'completed' ? Colors.green : (day.status == 'skipped' ? Colors.red : Colors.orange)
                )),
                onTap: day.status == 'completed' || day.status == 'skipped'
                  ? null
                  : () => _showEditDialog(context, ref, farmId, day),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddExtraTaskDialog(context, ref, farmId),
        icon: const Icon(Icons.add_task),
        label: const Text('Add Task'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
    );
  }

  void _showAddExtraTaskDialog(BuildContext context, WidgetRef ref, String farmId) {
    final descCtrl = TextEditingController();
    bool isSubmitting = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Add Extra Task'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: descCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      hintText: 'e.g., Apply Fungicide',
                    ),
                    maxLines: 3,
                    enabled: !isSubmitting,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: isSubmitting ? null : () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: isSubmitting
                      ? null
                      : () async {
                          if (descCtrl.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Please enter a description')),
                            );
                            return;
                          }
                          
                          setState(() {
                            isSubmitting = true;
                          });

                          try {
                            final currentDays = ref.read(farmScheduleStreamProvider(farmId)).value ?? [];
                            final nextDayNumber = currentDays.length + 1;
                            final autoTitle = 'Day $nextDayNumber';

                            await ref.read(scheduleControllerProvider.notifier).addExtraTask(
                              farmId,
                              autoTitle,
                              descCtrl.text.trim(),
                            );
                            
                            if (context.mounted) {
                              Navigator.of(context).pop();
                            }
                          } catch (e) {
                            if (context.mounted) {
                              setState(() {
                                isSubmitting = false;
                              });
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Failed to add task: $e')),
                              );
                            }
                          }
                        },
                  child: isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                          ),
                        )
                      : const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showEditDialog(BuildContext context, WidgetRef ref, String farmId, ScheduleDayModel day) {
    final controller = TextEditingController(text: day.applicationDetails);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Edit Day ${day.dayNumber}'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(labelText: 'Application Details'),
            maxLines: 3,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final navigator = Navigator.of(context);
                final updatedDay = day.copyWith(
                  applicationDetails: controller.text,
                  updatedAt: DateTime.now(),
                );
                await ref.read(scheduleControllerProvider.notifier).updateFarmScheduleDay(farmId, day.dayNumber, updatedDay);
                navigator.pop();
              },
              child: const Text('Save'),
            )
          ],
        );
      },
    );
  }

  void _showAssignTemplateDialog(BuildContext context, WidgetRef ref, String farmId) {
    showDialog(
      context: context,
      builder: (context) {
        return Consumer(
          builder: (context, ref, child) {
            final templatesStream = ref.watch(templatesStreamProvider);
            return AlertDialog(
              title: const Text('Assign Template'),
              content: templatesStream.when(
                data: (templates) {
                  if (templates.isEmpty) return const Text('No templates available. Create one first.');
                  return SizedBox(
                    width: double.maxFinite,
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: templates.length,
                      itemBuilder: (context, index) {
                        return ListTile(
                          title: Text(templates[index].name),
                          onTap: () async {
                            final navigator = Navigator.of(context);
                            await ref.read(scheduleControllerProvider.notifier).assignTemplateToFarm(farmId, templates[index].templateId);
                            navigator.pop();
                          },
                        );
                      },
                    ),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, s) => Text('Error: $e'),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel'))
              ],
            );
          }
        );
      }
    );
  }
}
