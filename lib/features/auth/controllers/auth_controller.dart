import 'package:firebase_auth/firebase_auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../repositories/auth_repository.dart';

part 'auth_controller.g.dart';

@riverpod
class AuthController extends _$AuthController {
  final LocalAuthentication _localAuth = LocalAuthentication();

  @override
  Stream<UserModel?> build() {
    final authState = ref.watch(authStateProvider);
    return authState.when(
      data: (user) {
        if (user != null) {
          return ref.watch(authRepositoryProvider).getUserDataStream(user.uid);
        }
        return Stream.value(null);
      },
      loading: () => Stream.value(null),
      error: (_, __) => Stream.value(null),
    ).asyncExpand((user) => Stream.value(user));
  }

  Future<bool> authenticateWithBiometrics() async {
    try {
      final canCheck = await _localAuth.canCheckBiometrics;
      final isSupported = await _localAuth.isDeviceSupported();
      
      if (!canCheck || !isSupported) return false;

      final didAuthenticate = await _localAuth.authenticate(
        localizedReason: 'Please authenticate to log in to Agro Hut Help',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );

      if (didAuthenticate) {
        final prefs = await SharedPreferences.getInstance();
        final phone = prefs.getString('saved_phone') ?? prefs.getString('saved_email');
        final password = prefs.getString('saved_password');

        if (phone != null && password != null) {
          await signIn(phone, password, saveCredentials: false);
          return true;
        }
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  String _formatPhoneToEmail(String phone) {
    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9]'), '');
    return '$cleanPhone@agrohut.com';
  }

  Future<String?> signIn(String phone, String password, {bool saveCredentials = true}) async {
    try {
      final email = _formatPhoneToEmail(phone);
      await ref.read(authRepositoryProvider).signInWithEmailPassword(email, password);
      
      if (saveCredentials) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('saved_phone', phone);
        await prefs.setString('saved_password', password);
        await prefs.setBool('biometrics_enabled', true);
      }
      return null;
    } catch (e) {
      return e.toString().replaceAll('Exception: ', '');
    }
  }

  Future<String?> signUp(String phone, String password, String role, String name) async {
    try {
      final email = _formatPhoneToEmail(phone);
      await ref.read(authRepositoryProvider).signUpWithEmailPassword(email, password, role, name, phone);
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('saved_phone', phone);
      await prefs.setString('saved_password', password);
      await prefs.setBool('biometrics_enabled', true);
      return null;
    } catch (e) {
      return e.toString().replaceAll('Exception: ', '');
    }
  }

  Future<void> signOut() async {
    final link = ref.keepAlive();
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await ref.read(authRepositoryProvider).signOut();
      return null;
    });
    link.close();
  }
}

@riverpod
Stream<User?> authState(Ref ref) {
  return ref.watch(authRepositoryProvider).authStateChange;
}

@riverpod
Stream<List<UserModel>> farmersStream(Ref ref) {
  return ref.watch(authRepositoryProvider).getFarmers();
}

final userStreamProvider = StreamProvider.family<UserModel?, String>((ref, uid) {
  return ref.watch(authRepositoryProvider).getUserDataStream(uid);
});
