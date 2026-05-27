
class ScheduleTemplateModel {
  final String templateId;
  final String name;
  final String createdBy;

  ScheduleTemplateModel({
    required this.templateId,
    required this.name,
    required this.createdBy,
  });

  ScheduleTemplateModel copyWith({
    String? templateId,
    String? name,
    String? createdBy,
  }) {
    return ScheduleTemplateModel(
      templateId: templateId ?? this.templateId,
      name: name ?? this.name,
      createdBy: createdBy ?? this.createdBy,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'template_id': templateId,
      'name': name,
      'created_by': createdBy,
    };
  }

  factory ScheduleTemplateModel.fromMap(Map<String, dynamic> map, String documentId) {
    return ScheduleTemplateModel(
      templateId: documentId,
      name: map['name'] ?? '',
      createdBy: map['created_by'] ?? '',
    );
  }
}
