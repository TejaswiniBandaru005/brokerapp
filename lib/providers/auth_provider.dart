import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/broker_model.dart';

class AuthProvider with ChangeNotifier {
  final fb_auth.FirebaseAuth _auth = fb_auth.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  fb_auth.User? _currentUser;
  BrokerModel? _currentBroker;
  bool _isLoading = false;
  String? _errorMessage;

  fb_auth.User? get currentUser => _currentUser;
  BrokerModel? get currentBroker => _currentBroker;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _currentUser != null;

  AuthProvider() {
    _initializeAuth();
  }

  void _initializeAuth() {
    _currentUser = _auth.currentUser;
    if (_currentUser != null) _loadBrokerProfile();
    _auth.authStateChanges().listen((user) {
      _currentUser = user;
      if (user != null) {
        _loadBrokerProfile();
      } else {
        _currentBroker = null;
        notifyListeners();
      }
    });
  }

  Future<void> _loadBrokerProfile() async {
    try {
      final doc = await _firestore
          .collection('brokers')
          .where('user_id', isEqualTo: _currentUser!.uid)
          .limit(1)
          .get();
      if (doc.docs.isNotEmpty) {
        _currentBroker = BrokerModel.fromJson(doc.docs.first.data());
      } else {
        _currentBroker = null;
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading broker profile: $e');
    }
  }

  Future<bool> signIn(String email, String password) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
      _currentUser = cred.user;
      await _loadBrokerProfile();
      _isLoading = false;
      notifyListeners();
      return true;

    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      _currentUser = cred.user;
      await _firestore.collection('brokers').add({
        'user_id': cred.user!.uid,
        'full_name': fullName,
        'email': email,
        'phone': phone,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });

      await _loadBrokerProfile();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
      _currentUser = null;
      _currentBroker = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<bool> updateProfile({
    String? fullName,
    String? phone,
    String? bio,
    String? profileImage,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      final updates = <String, dynamic>{
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (fullName != null) updates['full_name'] = fullName;
      if (phone != null) updates['phone'] = phone;
      if (bio != null) updates['bio'] = bio;
      if (profileImage != null) updates['profile_image'] = profileImage;

      final doc = await _firestore
          .collection('brokers')
          .where('user_id', isEqualTo: _currentUser!.uid)
          .limit(1)
          .get();
      if (doc.docs.isNotEmpty) {
        await _firestore.collection('brokers').doc(doc.docs.first.id).update(updates);
      }

      await _loadBrokerProfile();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
