import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BrokerProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<Map<String, dynamic>> _locations = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Map<String, dynamic>> get locations => _locations;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadBrokerLocations(String brokerId) async {
    try {
      _isLoading = true;
      notifyListeners();

      final querySnapshot = await _firestore
          .collection('broker_locations')
          .where('broker_id', isEqualTo: brokerId)
          .orderBy('created_at', descending: true)
          .get();

      _locations = querySnapshot.docs
          .map((doc) => {
        'id': doc.id,
        ...doc.data(),
      })
          .toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addLocation({
    required String brokerId,
    required String locationName,
    required double latitude,
    required double longitude,
    required String city,
    required String state,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestore.collection('broker_locations').add({
        'broker_id': brokerId,
        'location_name': locationName,
        'latitude': latitude,
        'longitude': longitude,
        'city': city,
        'state': state,
        'created_at': FieldValue.serverTimestamp(),
      });

      await loadBrokerLocations(brokerId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> removeLocation(String locationId, String brokerId) async {
    try {
      await _firestore.collection('broker_locations').doc(locationId).delete();
      await loadBrokerLocations(brokerId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> verifyIdentity(String brokerId, Map<String, dynamic> verificationData) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestore.collection('brokers').doc(brokerId).update({
        'identity_verified': true,
        ...verificationData, // optional if you want to store extra verification info
      });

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
