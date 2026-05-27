import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_repository.g.dart';

@riverpod
AuthRepository authRepository(Ref ref) {
  return AuthRepository(
    auth: FirebaseAuth.instance,
    firestore: FirebaseFirestore.instance,
  );
}

class AuthRepository {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AuthRepository({required FirebaseAuth auth, required FirebaseFirestore firestore})
      : _auth = auth,
        _firestore = firestore;

  Stream<User?> get authStateChange => _auth.authStateChanges();

  Future<UserModel?> getUserData(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      try {
        final doc = await _firestore.collection('users').doc(uid).get(const GetOptions(source: Source.cache));
        if (doc.exists && doc.data() != null) {
          return UserModel.fromMap(doc.data()!, doc.id);
        }
      } catch (_) {}
      return null;
    }
  }

  Stream<UserModel?> getUserDataStream(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists && doc.data() != null ? UserModel.fromMap(doc.data()!, doc.id) : null);
  }

  Stream<List<UserModel>> getFarmers() {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: 'farmer')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => UserModel.fromMap(doc.data(), doc.id)).toList());
  }

  Future<void> signInWithEmailPassword(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> signUpWithEmailPassword(String email, String password, String role, String name, String contactDetails) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      final uid = userCredential.user!.uid;
      
      final userModel = UserModel(
        uid: uid,
        role: role,
        name: name,
        contactDetails: contactDetails,
        isApproved: role != 'consultant',
      );
      
      await _firestore.collection('users').doc(uid).set(userModel.toMap());
    } on FirebaseAuthException catch (e) {
      if (e.code == 'configuration-not-found' || e.message?.contains('CONFIGURATION_NOT_FOUND') == true) {
        throw Exception('Firebase Auth configuration error: reCAPTCHA or Play Integrity is not correctly set up in the Firebase Console/Google Cloud Console. Please ensure the Play Integrity API is enabled.');
      }
      rethrow;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
