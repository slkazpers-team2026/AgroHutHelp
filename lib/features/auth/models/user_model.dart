class UserModel {
  final String uid;
  final String role; // "farmer" or "consultant"
  final String name;
  final String contactDetails;
  final bool isApproved;

  UserModel({
    required this.uid,
    required this.role,
    required this.name,
    required this.contactDetails,
    this.isApproved = true,
  });

  UserModel copyWith({
    String? uid,
    String? role,
    String? name,
    String? contactDetails,
    bool? isApproved,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      role: role ?? this.role,
      name: name ?? this.name,
      contactDetails: contactDetails ?? this.contactDetails,
      isApproved: isApproved ?? this.isApproved,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'role': role,
      'name': name,
      'contact_details': contactDetails,
      'is_approved': isApproved,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map, String documentId) {
    return UserModel(
      uid: documentId,
      role: map['role'] ?? 'farmer',
      name: map['name'] ?? '',
      contactDetails: map['contact_details'] ?? '',
      isApproved: map['is_approved'] ?? true,
    );
  }
}
