class FarmModel {
  final String farmId;
  final String farmerUid;
  final String consultantUid;
  final String location;
  final String tunnelSize;
  final String cropType;

  FarmModel({
    required this.farmId,
    required this.farmerUid,
    required this.consultantUid,
    required this.location,
    required this.tunnelSize,
    required this.cropType,
  });

  Map<String, dynamic> toMap() {
    return {
      'farm_id': farmId,
      'farmer_uid': farmerUid,
      'consultant_uid': consultantUid,
      'location': location,
      'tunnel_size': tunnelSize,
      'crop_type': cropType,
    };
  }

  factory FarmModel.fromMap(Map<String, dynamic> map, String documentId) {
    return FarmModel(
      farmId: documentId,
      farmerUid: map['farmer_uid'] ?? '',
      consultantUid: map['consultant_uid'] ?? '',
      location: map['location'] ?? '',
      tunnelSize: map['tunnel_size']?.toString() ?? '',
      cropType: map['crop_type'] ?? '',
    );
  }
}
