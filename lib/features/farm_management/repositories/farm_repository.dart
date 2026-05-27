import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../models/farm_model.dart';

part 'farm_repository.g.dart';

@riverpod
FarmRepository farmRepository(Ref ref) {
  return FarmRepository(firestore: FirebaseFirestore.instance);
}

class FarmRepository {
  final FirebaseFirestore _firestore;
  FarmRepository({required FirebaseFirestore firestore}) : _firestore = firestore;

  Future<void> createFarm(FarmModel farm) async {
    await _firestore.collection('farms').doc(farm.farmId).set(farm.toMap());
  }

  Future<void> deleteFarm(String farmId) async {
    await _firestore.collection('farms').doc(farmId).delete();
  }

  Stream<List<FarmModel>> getFarmsForConsultant() {
    return _firestore
        .collection('farms')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => FarmModel.fromMap(doc.data(), doc.id)).toList());
  }

  Stream<List<FarmModel>> getFarmsForFarmer(String farmerUid) {
    return _firestore
        .collection('farms')
        .where('farmer_uid', isEqualTo: farmerUid)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => FarmModel.fromMap(doc.data(), doc.id)).toList());
  }
}
