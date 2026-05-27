import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../models/schedule_template_model.dart';
import '../models/schedule_day_model.dart';
import '../repositories/schedule_repository.dart';
import '../../auth/controllers/auth_controller.dart';

part 'schedule_controller.g.dart';

@riverpod
Stream<List<ScheduleTemplateModel>> templatesStream(Ref ref) {
  final user = ref.watch(authControllerProvider).value;
  if (user == null || user.role != 'consultant') return const Stream.empty();
  return ref.watch(scheduleRepositoryProvider).getTemplates(user.uid, user.role);
}

@riverpod
Stream<List<ScheduleDayModel>> farmScheduleStream(Ref ref, String farmId) {
  return ref.watch(scheduleRepositoryProvider).getFarmSchedule(farmId);
}

@riverpod
class ScheduleController extends _$ScheduleController {
  @override
  FutureOr<void> build() {}

  Future<void> createTemplate(ScheduleTemplateModel template, List<ScheduleDayModel> days) async {
    final link = ref.keepAlive();
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await ref.read(scheduleRepositoryProvider).createTemplate(template, days);
    });
    link.close();
  }

  Future<void> updateTemplate(ScheduleTemplateModel template, List<ScheduleDayModel> days) async {
    final link = ref.keepAlive();
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await ref.read(scheduleRepositoryProvider).updateTemplate(template, days);
    });
    link.close();
  }

  Future<void> assignTemplateToFarm(String farmId, String templateId) async {
    final link = ref.keepAlive();
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await ref.read(scheduleRepositoryProvider).assignTemplateToFarm(farmId, templateId);
    });
    link.close();
  }

  Future<void> updateFarmScheduleDay(String farmId, int dayNumber, ScheduleDayModel updatedDay) async {
    final link = ref.keepAlive();
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await ref.read(scheduleRepositoryProvider).updateFarmScheduleDay(farmId, dayNumber, updatedDay);
    });
    link.close();
  }

  Future<void> addExtraTask(String farmId, String title, String description) async {
    final link = ref.keepAlive();
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final currentSchedule = await ref.read(scheduleRepositoryProvider).getFarmSchedule(farmId).first;
      final nextDayNumber = currentSchedule.isEmpty ? 1 : currentSchedule.map((e) => e.dayNumber).reduce((a, b) => a > b ? a : b) + 1;
      
      final extraTask = ScheduleDayModel(
        dayNumber: nextDayNumber,
        title: title,
        applicationDetails: description,
        status: 'pending',
        updatedAt: DateTime.now(),
      );
      
      await ref.read(scheduleRepositoryProvider).updateFarmScheduleDay(farmId, nextDayNumber, extraTask);
    });
    link.close();
  }
}
