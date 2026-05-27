import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/app_user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<AppUserModel?> fetchUserProfile(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists || doc.data() == null) return null;
    return AppUserModel.fromMap(doc.data()!..putIfAbsent('uid', () => uid));
  }

  Future<AppUserModel?> signIn(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
    return fetchUserProfile(credential.user!.uid);
  }

  Future<AppUserModel> signUpAndLink(String email, String password) async {
    final normalizedEmail = email.trim().toLowerCase();
    final credential = await _auth.createUserWithEmailAndPassword(email: normalizedEmail, password: password);
    final user = credential.user!;

    final match = await _findRoleProfile(normalizedEmail);
    if (match == null) {
      await user.delete();
      throw FirebaseAuthException(
        code: 'profile-not-found',
        message: 'No admin-created profile found for this email. Ask admin to add your profile first.',
      );
    }
    final appUser = AppUserModel(
      uid: user.uid,
      name: match.name,
      email: normalizedEmail,
      role: match.role,
      linkedId: match.linkedId,
      status: 'active',
      createdAt: DateTime.now(),
    );

    await _db.collection('users').doc(user.uid).set({
      'uid': user.uid,
      'name': appUser.name,
      'email': appUser.email,
      'role': appUser.role,
      'linkedId': appUser.linkedId,
      'status': 'active',
      'createdAt': FieldValue.serverTimestamp(),
    });

    await _db.collection('audit_logs').add({
      'action': 'self signup link',
      'module': 'users',
      'recordId': user.uid,
      'performedByUid': user.uid,
      'performedByName': appUser.name,
      'timestamp': FieldValue.serverTimestamp(),
    });
    return appUser;
  }

  Future<_RoleProfile?> _findRoleProfile(String email) async {
    final checks = <_RoleLookup>[
      const _RoleLookup(collection: 'students', idField: 'studentId', role: 'student', nameField: 'name'),
      const _RoleLookup(collection: 'employees', idField: 'employeeId', role: 'employee', nameField: 'name'),
      const _RoleLookup(collection: 'corporates', idField: 'corporateId', role: 'corporate', nameField: 'companyName'),
      const _RoleLookup(collection: 'mentors', idField: 'mentorId', role: 'mentor', nameField: 'name'),
    ];

    for (final lookup in checks) {
      final snap = await _db.collection(lookup.collection).where('email', isEqualTo: email).limit(1).get();
      if (snap.docs.isEmpty) continue;
      final data = snap.docs.first.data();
      final linkedId = (data[lookup.idField] ?? snap.docs.first.id).toString();
      final name = (data[lookup.nameField] ?? data['name'] ?? data['email'] ?? email).toString();
      final role = lookup.collection == 'employees' ? (data['role'] ?? lookup.role).toString() : lookup.role;
      final normalizedRole = ['admin', 'student', 'corporate', 'mentor', 'finance', 'employee'].contains(role) ? role : lookup.role;
      return _RoleProfile(name: name, role: normalizedRole, linkedId: linkedId);
    }
    return null;
  }

  Future<void> sendPasswordReset(String email) => _auth.sendPasswordResetEmail(email: email.trim());
  Future<void> signOut() => _auth.signOut();
}

class _RoleLookup {
  final String collection;
  final String idField;
  final String role;
  final String nameField;
  const _RoleLookup({required this.collection, required this.idField, required this.role, required this.nameField});
}

class _RoleProfile {
  final String name;
  final String role;
  final String linkedId;
  const _RoleProfile({required this.name, required this.role, required this.linkedId});
}

