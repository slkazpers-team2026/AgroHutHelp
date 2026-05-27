class ScheduleDayModel {
  final int dayNumber;
  final String title;
  final String applicationDetails;
  final String status; // "pending" | "completed" | "skipped"
  final DateTime updatedAt;

  ScheduleDayModel({
    required this.dayNumber,
    required this.title,
    required this.applicationDetails,
    this.status = 'pending',
    required this.updatedAt,
  });

  ScheduleDayModel copyWith({
    int? dayNumber,
    String? title,
    String? applicationDetails,
    String? status,
    DateTime? updatedAt,
  }) {
    return ScheduleDayModel(
      dayNumber: dayNumber ?? this.dayNumber,
      title: title ?? this.title,
      applicationDetails: applicationDetails ?? this.applicationDetails,
      status: status ?? this.status,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'day_number': dayNumber,
      'title': title,
      'application_details': applicationDetails,
      'status': status,
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory ScheduleDayModel.fromMap(Map<String, dynamic> map) {
    return ScheduleDayModel(
      dayNumber: map['day_number'] ?? 0,
      title: map['title'] ?? 'Day ${map['day_number'] ?? 0}',
      applicationDetails: map['application_details'] ?? '',
      status: map['status'] ?? 'pending',
      updatedAt: map['updated_at'] != null 
          ? DateTime.parse(map['updated_at']) 
          : DateTime.now(),
    );
  }
}
