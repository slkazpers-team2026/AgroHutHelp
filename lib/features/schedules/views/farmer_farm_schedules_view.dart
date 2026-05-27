import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/schedule_day_model.dart';
import '../controllers/schedule_controller.dart';

class FarmerFarmSchedulesView extends ConsumerWidget {
  final String farmId;
  const FarmerFarmSchedulesView({super.key, required this.farmId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheduleStream = ref.watch(farmScheduleStreamProvider(farmId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Farm Schedule'),
      ),
      body: scheduleStream.when(
        data: (days) {
          if (days.isEmpty) {
            return const Center(child: Text('No schedule assigned yet.'));
          }

          final completedDays = days.where((d) => d.status == 'completed').length;
          final progress = completedDays / days.length;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Overall Progress', style: TextStyle(fontWeight: FontWeight.bold)),
                        Text('${(progress * 100).toStringAsFixed(0)}%'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: progress,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    const SizedBox(height: 8),
                    Text('$completedDays of ${days.length} days completed', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                  ],
                ),
              ),
              const Divider(),
              Expanded(
                child: ListView.builder(
                  itemCount: days.length,
                  itemBuilder: (context, index) {
                    final day = days[index];
                    return Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: Colors.grey[200]!),
                      ),
                      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: day.status == 'completed' ? Colors.green : (day.status == 'skipped' ? Colors.red : Colors.orange[100]),
                          child: Text('${day.dayNumber}', style: TextStyle(color: day.status == 'completed' || day.status == 'skipped' ? Colors.white : Colors.orange[900])),
                        ),
                        title: Text(day.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(day.applicationDetails),
                        trailing: _buildStatusBadge(day.status),
                        onTap: day.status == 'completed' || day.status == 'skipped' 
                          ? null 
                          : () => _showStatusUpdateDialog(context, ref, farmId, day),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    switch (status) {
      case 'completed':
        color = Colors.green;
        break;
      case 'skipped':
        color = Colors.red;
        break;
      default:
        color = Colors.orange;
    }
    return Chip(
      label: Text(status.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 10)),
      backgroundColor: color,
    );
  }

  void _showStatusUpdateDialog(BuildContext context, WidgetRef ref, String farmId, ScheduleDayModel day) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Update Day ${day.dayNumber} Status'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                final navigator = Navigator.of(context);
                final updatedDay = day.copyWith(status: 'skipped', updatedAt: DateTime.now());
                await ref.read(scheduleControllerProvider.notifier).updateFarmScheduleDay(farmId, day.dayNumber, updatedDay);
                navigator.pop();
              },
              child: const Text('Mark Skipped'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              onPressed: () async {
                final navigator = Navigator.of(context);
                final updatedDay = day.copyWith(status: 'completed', updatedAt: DateTime.now());
                await ref.read(scheduleControllerProvider.notifier).updateFarmScheduleDay(farmId, day.dayNumber, updatedDay);
                navigator.pop();
              },
              child: const Text('Mark Completed'),
            ),
          ],
        );
      },
    );
  }
}
