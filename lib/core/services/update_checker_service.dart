import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'update_checker_service.g.dart';

@riverpod
UpdateCheckerService updateCheckerService(Ref ref) {
  return UpdateCheckerService(firestore: FirebaseFirestore.instance);
}

class UpdateCheckerService {
  final FirebaseFirestore _firestore;

  UpdateCheckerService({required FirebaseFirestore firestore}) : _firestore = firestore;

  /// Fetches the update info from Firestore and compares with current version.
  /// Returns the `apk_url` if a newer version is available, otherwise null.
  Future<String?> checkForUpdate() async {
    try {
      final doc = await _firestore.doc('app_settings/update_info').get();
      if (!doc.exists || doc.data() == null) {
        return null;
      }

      final data = doc.data()!;
      final latestVersion = data['latest_version'] as String?;
      final apkUrl = data['apk_url'] as String?;

      if (latestVersion == null || apkUrl == null) {
        return null;
      }

      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;

      if (isVersionNewer(currentVersion, latestVersion)) {
        return apkUrl;
      }
    } catch (e) {
      debugPrint('Error checking for update: $e');
    }
    return null;
  }

  /// Compares current version and latest version.
  /// Returns true if latest version is greater than current version.
  @visibleForTesting
  bool isVersionNewer(String currentVersion, String latestVersion) {
    // Strip out build number (+1) and pre-release identifiers (-alpha) for comparison
    final currentClean = currentVersion.split('+')[0].split('-')[0].trim().replaceAll('v', '');
    final latestClean = latestVersion.split('+')[0].split('-')[0].trim().replaceAll('v', '');

    final currentParts = currentClean.split('.');
    final latestParts = latestClean.split('.');

    final maxLength = currentParts.length > latestParts.length 
        ? currentParts.length 
        : latestParts.length;

    for (int i = 0; i < maxLength; i++) {
      final currentVal = i < currentParts.length ? int.tryParse(currentParts[i]) ?? 0 : 0;
      final latestVal = i < latestParts.length ? int.tryParse(latestParts[i]) ?? 0 : 0;

      if (latestVal > currentVal) {
        return true;
      }
      if (currentVal > latestVal) {
        return false;
      }
    }
    return false;
  }
}
