import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' hide User;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'firebase_options.dart';
import 'models.dart';
import 'sync_scope.dart';

class FirebaseSyncService {
  FirebaseSyncService._();

  static final FirebaseSyncService instance = FirebaseSyncService._();

  bool _initialized = false;
  String? _initializationError;

  bool get isInitialized => _initialized;

  bool get isSignedIn => FirebaseAuth.instance.currentUser != null;

  Future<void> initialize() async {
    if (_initialized) return;

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }

      if (kDebugMode && const bool.fromEnvironment('USE_FIREBASE_EMULATORS')) {
        final host = kIsWeb || defaultTargetPlatform != TargetPlatform.android
            ? '127.0.0.1'
            : '10.0.2.2';
        await FirebaseAuth.instance.useAuthEmulator(host, 9099);
        FirebaseFirestore.instance.useFirestoreEmulator(host, 8080);
      }

      _initialized = true;
      _initializationError = null;
    } catch (error) {
      _initialized = false;
      _initializationError = error.toString();
      debugPrint('Firebase no disponible: $error');
    }
  }

  Future<User> signIn(String email, String password) async {
    if (!_initialized) await initialize();
    if (!_initialized) {
      throw StateError(_initializationError ?? 'Firebase no está disponible');
    }

    final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final firebaseUser = credential.user;
    if (firebaseUser == null) {
      throw StateError('Firebase Auth no devolvió un usuario');
    }

    final profile = await FirebaseFirestore.instance
        .collection('users')
        .doc(firebaseUser.uid)
        .get();
    final data = profile.data();
    if (!profile.exists || data == null) {
      await FirebaseAuth.instance.signOut();
      throw StateError(
        'La cuenta no tiene perfil GAALDADI. Contacta al administrador.',
      );
    }

    final localId = data['localId'];
    final name = data['name'];
    final role = data['role'];
    if (localId is! num || name is! String || role is! String) {
      await FirebaseAuth.instance.signOut();
      throw StateError('El perfil GAALDADI está incompleto en Firestore.');
    }

    return User(
      id: localId.toInt(),
      username: (data['username'] as String?) ?? firebaseUser.email ?? email,
      name: name,
      role: role,
      area: (data['area'] as String?) ?? '',
      consented: data['consented'] == true,
    );
  }

  Future<void> sendPasswordReset(String email) async {
    if (!_initialized) await initialize();
    if (!_initialized) {
      throw StateError(_initializationError ?? 'Firebase no está disponible');
    }
    await FirebaseAuth.instance.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> updateConsent() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      throw StateError('No hay una sesión de Firebase autenticada');
    }
    await FirebaseFirestore.instance.collection('users').doc(uid).update({
      'consented': true,
    });
  }

  /// Vuelve a dejar el consentimiento pendiente para repetir la demo.
  Future<void> resetConsent() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await FirebaseFirestore.instance.collection('users').doc(uid).update({
      'consented': false,
    });
  }

  Future<void> signOut() => FirebaseAuth.instance.signOut();

  /// Replica en Firestore las tablas de negocio que cambiaron.
  ///
  /// Cada fila se guarda como un documento con el id local, de modo que una
  /// segunda sincronización actualiza el mismo documento en lugar de duplicarlo.
  Future<void> pushSnapshot(
    Map<String, List<Map<String, dynamic>>> snapshot,
  ) async {
    final authUser = FirebaseAuth.instance.currentUser;
    if (authUser == null) {
      throw StateError('No hay una sesión de Firebase autenticada');
    }

    final firestore = FirebaseFirestore.instance;
    var batch = firestore.batch();
    var pending = 0;

    for (final entry in snapshot.entries) {
      final collection = firestore.collection(entry.key);
      for (final row in entry.value) {
        final id = row['id'] ?? row['name'];
        if (id == null) continue;
        batch.set(collection.doc('$id'), {
          ...row,
          'syncedAt': FieldValue.serverTimestamp(),
          'syncedBy': authUser.uid,
        }, SetOptions(merge: true));
        pending++;
        if (pending >= 400) {
          await batch.commit();
          batch = firestore.batch();
          pending = 0;
        }
      }
    }

    if (pending > 0) await batch.commit();
  }

  /// Descarga la réplica de las tablas de negocio desde Firestore.
  Future<Map<String, List<Map<String, dynamic>>>> pullSnapshot() async {
    final firestore = FirebaseFirestore.instance;
    final snapshot = <String, List<Map<String, dynamic>>>{};
    for (final name in syncedTables) {
      final docs = await firestore.collection(name).get();
      snapshot[name] = docs.docs
          .map((doc) => Map<String, dynamic>.from(doc.data()))
          .toList();
    }
    return snapshot;
  }

  /// Borra la réplica en la nube antes de restablecer los datos de demo.
  Future<void> clearBusinessData() async {
    final firestore = FirebaseFirestore.instance;
    for (final name in syncedTables) {
      try {
        while (true) {
          final snapshot = await firestore.collection(name).limit(400).get();
          if (snapshot.docs.isEmpty) break;
          final batch = firestore.batch();
          for (final doc in snapshot.docs) {
            batch.delete(doc.reference);
          }
          await batch.commit();
        }
      } catch (error) {
        debugPrint('No se pudo limpiar la colección $name: $error');
      }
    }
  }

  Future<void> syncPendingAttendance(
    int userId,
    List<Attendance> records, {
    required Future<void> Function(int attendanceId) onSynced,
  }) async {
    if (!_initialized) {
      throw StateError(_initializationError ?? 'Firebase no está disponible');
    }

    final authUser = FirebaseAuth.instance.currentUser;
    if (authUser == null) {
      throw StateError('No hay una sesión de Firebase autenticada');
    }

    final collection = FirebaseFirestore.instance.collection('attendance');

    for (final record in records) {
      await collection
          .doc('${authUser.uid}_${record.userId}_${record.date}')
          .set({
            'authUid': authUser.uid,
            'localId': record.id,
            'userId': record.userId,
            'date': record.date,
            'checkIn': record.checkIn,
            'checkOut': record.checkOut,
            'capturedOffline': record.offline,
            'offline': false,
            'syncedAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
      await onSynced(record.id);
    }
  }
}
