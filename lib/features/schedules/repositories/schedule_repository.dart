import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../models/schedule_template_model.dart';
import '../models/schedule_day_model.dart';

part 'schedule_repository.g.dart';

@riverpod
ScheduleRepository scheduleRepository(Ref ref) {
  return ScheduleRepository(firestore: FirebaseFirestore.instance);
}

class ScheduleRepository {
  final FirebaseFirestore _firestore;

  ScheduleRepository({required FirebaseFirestore firestore}) : _firestore = firestore;

  // TEMPLATES
  Future<void> createTemplate(ScheduleTemplateModel template, List<ScheduleDayModel> days) async {
    final batch = _firestore.batch();
    
    final templateRef = _firestore.collection('schedule_templates').doc(template.templateId);
    batch.set(templateRef, template.toMap());

    for (final day in days) {
      final dayRef = templateRef.collection('days').doc('day_${day.dayNumber}');
      batch.set(dayRef, day.toMap());
    }

    await batch.commit();
  }

  Future<void> updateTemplate(ScheduleTemplateModel template, List<ScheduleDayModel> days) async {
    final batch = _firestore.batch();
    final templateRef = _firestore.collection('schedule_templates').doc(template.templateId);
    batch.update(templateRef, template.toMap());
    
    for (final day in days) {
      final dayRef = templateRef.collection('days').doc('day_${day.dayNumber}');
      batch.set(dayRef, day.toMap());
    }
    await batch.commit();
  }

  Stream<List<ScheduleTemplateModel>> getTemplates(String uid, String role) {
    if (role != 'consultant') {
      return Stream.value([]);
    }
    return _firestore
        .collection('schedule_templates')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => ScheduleTemplateModel.fromMap(doc.data(), doc.id)).toList();
    });
  }

  Future<List<ScheduleDayModel>> getTemplateDays(String templateId) async {
    try {
      final snapshot = await _firestore.collection('schedule_templates').doc(templateId).collection('days').get();
      return snapshot.docs.map((doc) => ScheduleDayModel.fromMap(doc.data())).toList();
    } catch (e) {
      try {
        final snapshot = await _firestore
            .collection('schedule_templates')
            .doc(templateId)
            .collection('days')
            .get(const GetOptions(source: Source.cache));
        return snapshot.docs.map((doc) => ScheduleDayModel.fromMap(doc.data())).toList();
      } catch (cacheError) {
        return [];
      }
    }
  }

  // FARM SCHEDULES
  Future<void> assignTemplateToFarm(String farmId, String templateId) async {
    final days = await getTemplateDays(templateId);
    final batch = _firestore.batch();

    final schedulesRef = _firestore.collection('farms').doc(farmId).collection('schedules');
    for (final day in days) {
      final docRef = schedulesRef.doc('day_${day.dayNumber}');
      batch.set(docRef, day.toMap());
    }

    await batch.commit();
  }

  Stream<List<ScheduleDayModel>> getFarmSchedule(String farmId) {
    return _firestore
        .collection('farms')
        .doc(farmId)
        .collection('schedules')
        .orderBy('day_number')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => ScheduleDayModel.fromMap(doc.data())).toList();
    });
  }

  Future<void> updateFarmScheduleDay(String farmId, int dayNumber, ScheduleDayModel updatedDay) async {
    await _firestore
        .collection('farms')
        .doc(farmId)
        .collection('schedules')
        .doc('day_$dayNumber')
        .set(updatedDay.toMap(), SetOptions(merge: true));
  }
}
