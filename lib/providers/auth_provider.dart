import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

import '../models/user_model.dart';
import '../core/constants/firebase_collections.dart';
import '../services/notification_service.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  UserModel? _userModel;
  bool _isCheckingAuth = true; // For initial auth state check
  bool _isLoading = false; // For login/signup button loading
  String? _lastError;

  UserModel? get user => _userModel;
  bool get isCheckingAuth => _isCheckingAuth;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _auth.currentUser != null;
  String? get lastError => _lastError;

  /// =============================
  /// CONSTRUCTOR (AUTO INIT)
  /// =============================
  AuthProvider() {
    _init();
  }

  /// =============================
  /// Auto Login Listener
  /// =============================
  void _init() {
    _auth.authStateChanges().listen((firebaseUser) async {
      if (firebaseUser != null) {
        // If a manual login/signup is running, let it handle user data.
        if (!_isLoading) {
          try {
            // Protect against long-running Firestore reads by applying a timeout.
            await _fetchUserData(firebaseUser.uid).timeout(const Duration(seconds: 10));
          } on TimeoutException {
            _lastError = 'Fetching user data timed out';
            _userModel = null;
          } catch (e) {
            _lastError = e.toString();
            _userModel = null;
          }
        }
      } else {
        _userModel = null;
      }

      Future.delayed(const Duration(milliseconds: 200), () {
        _isCheckingAuth = false;
        notifyListeners();
      });
    });
  }

  /// =============================
  /// SIGN UP
  /// =============================
  Future<bool> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      _setLoading(true);

      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      ).timeout(const Duration(seconds: 15), onTimeout: () {
        throw FirebaseAuthException(
          code: 'timeout',
          message: 'Network timeout. Check your emulator internet connection.',
        );
      });

      final uid = credential.user!.uid;

      final newUser = UserModel(
        uid: uid,
        email: email,
        name: name,
        role: "buyer",
      );

      try {
        await _firestore
            .collection(FirebaseCollections.users)
            .doc(uid)
            .set(newUser.toMap());
      } catch (e) {
        // If Firestore denies the write (for example App Check or rules not
        // allowing writes yet), still allow the auth account creation to
        // succeed locally. Record the error so the UI can inform the user.
        _lastError = 'Could not save user profile to Firestore: $e';
        // ignore: avoid_print
        print('Firestore write during signup failed: $e');
      }

      // Proceed with the local user model even if Firestore write failed.
      _userModel = newUser;

      // Save FCM token if available (with short timeout so signup doesn't hang)
      try {
        final token = await NotificationService().getToken().timeout(const Duration(seconds: 5));
        if (token != null && token.isNotEmpty) {
          await _firestore.collection(FirebaseCollections.users).doc(uid).set({'fcmToken': token, 'lastTokenUpdated': FieldValue.serverTimestamp()}, SetOptions(merge: true));
        }
      } on TimeoutException {
        // ignore token save timeout
      } catch (_) {}

      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      // Map some common Firebase error codes to friendlier messages.
      if (e.code == 'email-already-in-use') {
        _lastError = 'This email is already registered. Please login instead.';
      } else if (e.code == 'invalid-email') {
        _lastError = 'The email address is not valid.';
      } else if (e.code == 'weak-password') {
        _lastError = 'The password is too weak. Choose a stronger password.';
      } else {
        _lastError = e.message ?? 'Signup failed: ${e.code}';
      }
      // ignore: avoid_print
      print('FirebaseAuthException during signup: code=${e.code}, message=${e.message}');
      _setLoading(false);
      return false;
    } catch (e, st) {
      _lastError = e.toString();
      // ignore: avoid_print
      print('Unexpected error during signup: $e\n$st');
      _setLoading(false);
      return false;
    }
  }

  /// =============================
  /// LOGIN
  /// =============================
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      _setLoading(true);

      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      ).timeout(const Duration(seconds: 15), onTimeout: () {
        throw FirebaseAuthException(
          code: 'timeout',
          message: 'Network timeout. Check your emulator internet connection.',
        );
      });


      await _fetchUserData(credential.user!.uid);

      // Save FCM token after login (with short timeout so login doesn't hang)
      try {
        final token = await NotificationService().getToken().timeout(const Duration(seconds: 5));
        if (token != null && token.isNotEmpty) {
          await _firestore.collection(FirebaseCollections.users).doc(credential.user!.uid).set({'fcmToken': token, 'lastTokenUpdated': FieldValue.serverTimestamp()}, SetOptions(merge: true));
        }
      } on TimeoutException {
        // ignore token save timeout
      } catch (_) {}

      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      // Provide more helpful logging for auth failures
      _lastError = e.message ?? 'Authentication failed: ${e.code}';
      // ignore: avoid_print
      print('FirebaseAuthException during login: code=${e.code}, message=${e.message}');
      _setLoading(false);
      return false;
    } catch (e, st) {
      // Log unexpected errors
      _lastError = e.toString();
      // ignore: avoid_print
      print('Unexpected error during login: $e\n$st');
      _setLoading(false);
      return false;
    }
  }

  /// =============================
  /// FETCH USER DATA
  /// =============================
  Future<void> _fetchUserData(String uid) async {
    try {
      final doc = await _firestore
          .collection(FirebaseCollections.users)
          .doc(uid)
          .get()
          .timeout(const Duration(seconds: 8));

      if (doc.exists) {
        _userModel = UserModel.fromMap(doc.data()!, doc.id);
      } else {
        _userModel = null;
      }
    } on TimeoutException {
      _lastError = 'Fetching user data timed out';
      _userModel = null;
    } catch (e) {
      _lastError = e.toString();
      _userModel = null;
    }

    notifyListeners();
  }

  /// =============================
  /// LOGOUT
  /// =============================
  Future<void> logout() async {
    await _auth.signOut();
    _userModel = null;
    notifyListeners();
  }

  /// =============================
  /// UPLOAD PROFILE PICTURE
  /// =============================
  Future<bool> uploadProfilePicture(File imageFile) async {
    if (_userModel == null) return false;
    try {
      _setLoading(true);
      
      // Upload to Firebase Storage
      final ref = FirebaseStorage.instance
          .ref()
          .child('profile_images')
          .child('${_userModel!.uid}_${DateTime.now().millisecondsSinceEpoch}.jpg');
          
      await ref.putFile(imageFile);
      final downloadUrl = await ref.getDownloadURL();
      
      // Update Firestore document
      await _firestore
          .collection(FirebaseCollections.users)
          .doc(_userModel!.uid)
          .update({'imageUrl': downloadUrl});
          
      // Update local model
      _userModel = UserModel(
        uid: _userModel!.uid,
        email: _userModel!.email,
        name: _userModel!.name,
        role: _userModel!.role,
        imageUrl: downloadUrl,
        createdAt: _userModel!.createdAt,
      );
      
      _setLoading(false);
      return true;
    } catch (e) {
      _lastError = 'Upload failed: $e';
      _setLoading(false);
      return false;
    }
  }

  /// =============================
  /// Loading Handler
  /// =============================
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
