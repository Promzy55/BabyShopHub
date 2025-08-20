import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:baby_shop_app/models/address.dart';
import 'package:baby_shop_app/models/user_model.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ----------------------------
  // AUTH FUNCTIONS
  // ----------------------------

  // Register with Email & Password
  Future<User?> registerWithEmail(
    String email,
    String password,
    String name,
  ) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = result.user;

      if (user != null) {
        AppUser appUser = AppUser(
          uid: user.uid,
          name: name,
          email: user.email!,
          phone: '', // Fixed: Added required phone parameter
        );
        await updateUserProfile(appUser);
      }
      return user;
    } catch (e) {
      throw Exception("Registration failed: $e");
    }
  }

  // Sign in with Email & Password
  Future<User?> signIn(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } catch (e) {
      throw Exception("Login failed: $e");
    }
  }

  // Google Sign-In
  Future<User?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      UserCredential result = await _auth.signInWithCredential(credential);
      User? user = result.user;

      if (user != null) {
        final doc = await _db.collection('users').doc(user.uid).get();
        if (!doc.exists) {
          AppUser appUser = AppUser(
            uid: user.uid,
            name: user.displayName ?? '',
            email: user.email!,
            phone: '', // Fixed: Added required phone parameter
          );
          await updateUserProfile(appUser);
        }
      }
      return user;
    } catch (e) {
      throw Exception("Google sign-in failed: $e");
    }
  }

  // Send Password Reset Email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      throw Exception("Password reset failed: $e");
    }
  }

  // ----------------------------
  // USER PROFILE FUNCTIONS
  // ----------------------------

  Future<AppUser?> getUserProfile() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    final doc = await _db.collection('users').doc(user.uid).get();
    if (!doc.exists) return null;

    return AppUser.fromMap(doc.data()!, user.uid);
  }

  Future<void> updateUserProfile(AppUser appUser) async {
    await _db
        .collection('users')
        .doc(appUser.uid)
        .set(appUser.toMap(), SetOptions(merge: true));
  }

  // ----------------------------
  // ADDRESS FUNCTIONS
  // ----------------------------

  Future<void> addAddress(Address address) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception("Not logged in");

    await _db
        .collection('users')
        .doc(user.uid)
        .collection('addresses')
        .doc(address.id)
        .set(address.toMap());
  }

  Future<List<Address>> getAddresses() async {
    final user = _auth.currentUser;
    if (user == null) return [];

    final snapshot = await _db
        .collection('users')
        .doc(user.uid)
        .collection('addresses')
        .get();

    return snapshot.docs
        .map((doc) => Address.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<void> deleteAddress(String addressId) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception("Not logged in");

    await _db
        .collection('users')
        .doc(user.uid)
        .collection('addresses')
        .doc(addressId)
        .delete();
  }
}
