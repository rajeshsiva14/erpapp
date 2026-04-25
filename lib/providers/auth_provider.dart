import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import 'dart:async';

enum AuthStatus { unknown, loading, authenticated, unauthenticated }

/// Master admin accounts list. Always granted full access.
const List<String> kAdminEmails = [
  'admin@garments.com',
  'rajesh@garments.com',
  'rajeshsiva1404@gmail.com',
];

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email']);
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  AuthStatus _status = AuthStatus.unknown;
  UserModel? _currentUser;
  bool _isSyncing = false;

  AuthStatus get status => _status;
  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _status == AuthStatus.authenticated;
  bool get isSyncing => _isSyncing;

  /// Check if current user is an admin (Role or Master Email)
  bool get isAdmin {
    final email = _auth.currentUser?.email?.toLowerCase();
    if (email != null && kAdminEmails.contains(email)) return true;
    return _currentUser?.role == 'admin';
  }

  bool get isSupervisor => isAdmin || _currentUser?.role == 'supervisor';

  AuthProvider() {
    _auth.authStateChanges().listen((user) => _onAuthStateChanged(user));
  }

  Future<void> _onAuthStateChanged(User? firebaseUser) async {
    if (firebaseUser == null) {
      _status = AuthStatus.unauthenticated;
      _currentUser = null;
    } else {
      _status = AuthStatus.authenticated;
      _currentUser = await _fetchUser(firebaseUser);
    }
    notifyListeners();
  }

  /// AGGRESSIVE REPAIR: Force-create a record for an admin email
  Future<String?> repairAdminAccount(String email) async {
    final cleanedEmail = email.trim().toLowerCase();
    if (!kAdminEmails.contains(cleanedEmail)) return "Not a master admin email";
    
    try {
      final newUser = UserModel(
        id: "temp_${cleanedEmail.replaceAll('@', '_')}",
        name: cleanedEmail.split('@').first,
        email: cleanedEmail,
        role: 'admin',
        permittedPages: const [],
        permissions: const {'canView': true, 'canAdd': true, 'canDelete': true},
      );
      
      await _firestore.collection('users').doc(newUser.id).set({
        ...newUser.toMap(),
        'repairMode': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return null; // Return null for success
    } catch (e) {
      debugPrint('Repair Error: $e');
      return e.toString();
    }
  }

  /// Manually force a sync of the current user profile to Firestore
  Future<bool> syncProfileWithFirestore() async {
    final user = _auth.currentUser;
    if (user == null) return false;
    _isSyncing = true;
    notifyListeners();
    try {
      _currentUser = await _fetchUser(user);
      _isSyncing = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isSyncing = false;
      notifyListeners();
      return false;
    }
  }

  /// Synchronizes Firebase Auth User with Firestore Database
  Future<UserModel> _fetchUser(User firebaseUser) async {
    final email = firebaseUser.email?.toLowerCase() ?? '';
    final googleName = firebaseUser.displayName ?? (email.isNotEmpty ? email.split('@').first : 'User');
    
    try {
      // Step 1: Check by UID
      final docByUid = await _firestore.collection('users').doc(firebaseUser.uid).get();
      if (docByUid.exists) {
        final data = docByUid.data() as Map<String, dynamic>;
        
        // Auto-fix Unnamed
        if ((data['name'] as String? ?? '').isEmpty || (data['name'] as String).toLowerCase() == 'unnamed user') {
          await _firestore.collection('users').doc(firebaseUser.uid).update({'name': googleName});
          data['name'] = googleName;
        }
        return UserModel.fromMap({...data, 'id': firebaseUser.uid});
      }

      // Step 2: Search by Email
      if (email.isNotEmpty) {
        final queryByEmail = await _firestore.collection('users').where('email', isEqualTo: email).get();
        if (queryByEmail.docs.isNotEmpty) {
          final existingDoc = queryByEmail.docs.first;
          final existingData = existingDoc.data();
          
          final matchedUser = UserModel(
            id: firebaseUser.uid,
            name: existingData['name'] ?? googleName,
            email: email,
            role: existingData['role'] ?? (kAdminEmails.contains(email) ? 'admin' : 'worker'),
            permittedPages: List<String>.from(existingData['permittedPages'] ?? []),
            permissions: Map<String, bool>.from(existingData['permissions'] ?? {}),
          );
          
          await _firestore.collection('users').doc(firebaseUser.uid).set({
            ...matchedUser.toMap(),
            'linkedAt': FieldValue.serverTimestamp(),
          });
          await _firestore.collection('users').doc(existingDoc.id).delete();
          return matchedUser;
        }
      }
    } catch (e) {
      debugPrint('Sync Error: $e');
    }

    // Step 3: Create Fresh
    final isAdminEmail = kAdminEmails.contains(email);
    final newUser = UserModel(
      id: firebaseUser.uid,
      name: googleName,
      email: email,
      role: isAdminEmail ? 'admin' : 'worker',
      permittedPages: isAdminEmail ? <String>[] : ['/dashboard'],
      permissions: const {'canView': true, 'canAdd': false, 'canDelete': false},
    );
    await _firestore.collection('users').doc(firebaseUser.uid).set({
      ...newUser.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    return newUser;
  }

  Future<void> checkAuth() async {}

  Future<bool> login(String email, String password) async {
    try {
      _status = AuthStatus.loading;
      notifyListeners();
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return true;
    } catch (e) {
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  Future<bool> loginWithGoogle() async {
    try {
      _status = AuthStatus.loading;
      notifyListeners();
      final user = await _googleSignIn.signIn();
      if (user == null) {
        _status = AuthStatus.unauthenticated;
        notifyListeners();
        return false;
      }
      final auth = await user.authentication;
      final credential = GoogleAuthProvider.credential(accessToken: auth.accessToken, idToken: auth.idToken);
      await _auth.signInWithCredential(credential);
      return true;
    } catch (e) {
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  Stream<List<UserModel>> fetchAllUsers() {
    return _firestore.collection('users').snapshots().map((snap) => snap.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return UserModel.fromMap({...data, 'id': doc.id});
    }).toList());
  }

  Future<void> updateUserPermissions(String userId, Map<String, dynamic> updates) async {
    await _firestore.collection('users').doc(userId).update(updates);
  }

  Future<void> deleteUser(String userId) async {
    await _firestore.collection('users').doc(userId).delete();
  }
}
