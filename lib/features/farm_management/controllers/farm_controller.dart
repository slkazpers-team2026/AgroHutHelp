import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../models/farm_model.dart';
import '../repositories/farm_repository.dart';
import 'package:uuid/uuid.dart';
import '../../auth/controllers/auth_controller.dart';

part 'farm_controller.g.dart';

@riverpod
Stream<List<FarmModel>> consultantFarmsStream(Ref ref) {
  final user = ref.watch(authControllerProvider).value;
  if (user == null) return const Stream.empty();
  return ref.watch(farmRepositoryProvider).getFarmsForConsultant();
}

@riverpod
Stream<List<FarmModel>> farmerFarmsStream(Ref ref) {
  final user = ref.watch(authControllerProvider).value;
  if (user == null) return const Stream.empty();
  return ref.watch(farmRepositoryProvider).getFarmsForFarmer(user.uid);
}

@riverpod
class FarmController extends _$FarmController {
  @override
  FutureOr<void> build() {}

  Future<void> createFarm({
    required String farmerUid,
    required String location,
    required String tunnelSize,
    required String cropType,
  }) async {
    final link = ref.keepAlive();
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final user = await ref.read(authControllerProvider.future);
      if (user == null) throw Exception('Not logged in');
      
      final farmId = const Uuid().v4();
      final farm = FarmModel(
        farmId: farmId,
        farmerUid: farmerUid,
        consultantUid: user.uid,
        location: location,
        tunnelSize: tunnelSize,
        cropType: cropType,
      );
      await ref.read(farmRepositoryProvider).createFarm(farm);
    });
    link.close();
  }

  Future<void> deleteFarm(String farmId) async {
    final link = ref.keepAlive();
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await ref.read(farmRepositoryProvider).deleteFarm(farmId);
    });
    link.close();
  }
}
