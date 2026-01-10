import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _db = FirebaseDatabase.instance.ref();

  // Get current user stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Get current user model
  Future<UserModel?> getCurrentUser() async {
    User? user = _auth.currentUser;
    if (user != null) {
      DataSnapshot snapshot = await _db.child('users/${user.uid}').get();
      if (snapshot.exists) {
        return UserModel.fromMap(snapshot.value as Map);
      }
    }
    return null;
  }

  // Sign Up
  Future<UserModel?> signUp({
    required String email,
    required String password,
    required String name,
    required String role,
    String? area,
  }) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = result.user;

      if (user != null) {
        // Create User Profile in RTDB
        UserModel newUser = UserModel(
          id: user.uid,
          email: email,
          name: name,
          role: role,
          area: area,
          rating: role == 'seller' ? 5.0 : null,
          reviews: role == 'seller' ? 0 : null,
          pricePerWash: role == 'seller' ? 10.0 : null,
        );

        await _db.child('users/${user.uid}').set(newUser.toMap());
        return newUser;
      }
    } catch (e) {
      throw e;
    }
    return null;
  }

  // Sign In
  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  // Google Sign In
  Future<UserCredential?> signInWithGoogle() async {
    // 1. Trigger Google Sign In flow
    final GoogleSignIn googleSignIn = GoogleSignIn();
    final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

    if (googleUser == null) return null; // Use cancelled

    // 2. Obtain details
    final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

    // 3. Create Credential
    final AuthCredential credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    // 4. Sign in
    return await _auth.signInWithCredential(credential);
  }

  // Sign Out
  Future<void> signOut() async {
    await GoogleSignIn().signOut(); // Ensure Google also signs out
    await _auth.signOut();
  }
}
