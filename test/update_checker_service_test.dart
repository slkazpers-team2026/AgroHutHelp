import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:agro_hut_help/core/services/update_checker_service.dart';

// Dummy/mock implementation of Firestore so we can instantiate UpdateCheckerService
class MockFirestore extends Fake implements FirebaseFirestore {}

void main() {
  group('UpdateCheckerService - isVersionNewer', () {
    final service = UpdateCheckerService(firestore: MockFirestore());

    test('should return true if latest version is newer', () {
      expect(service.isVersionNewer('1.0.0', '1.0.1'), isTrue);
      expect(service.isVersionNewer('1.0.0', '1.1.0'), isTrue);
      expect(service.isVersionNewer('1.0.0', '2.0.0'), isTrue);
      expect(service.isVersionNewer('1.0.0', '1.0.0.1'), isTrue);
    });

    test('should return false if versions are the same', () {
      expect(service.isVersionNewer('1.0.0', '1.0.0'), isFalse);
      expect(service.isVersionNewer('1.0', '1.0.0'), isFalse);
    });

    test('should return false if current version is newer', () {
      expect(service.isVersionNewer('1.0.1', '1.0.0'), isFalse);
      expect(service.isVersionNewer('1.1.0', '1.0.0'), isFalse);
      expect(service.isVersionNewer('2.0.0', '1.0.0'), isFalse);
    });

    test('should handle v prefix, build numbers, and pre-releases', () {
      expect(service.isVersionNewer('v1.0.0', 'v1.0.1'), isTrue);
      expect(service.isVersionNewer('1.0.0+1', '1.0.1+5'), isTrue);
      expect(service.isVersionNewer('1.0.0-alpha', '1.0.1-beta'), isTrue);
      expect(service.isVersionNewer('1.0.0+1', '1.0.0+2'), isFalse); // build numbers ignored in version comparison
    });
  });
}
