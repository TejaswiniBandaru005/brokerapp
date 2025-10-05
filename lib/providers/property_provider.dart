import 'package:flutter/foundation.dart';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/property_model.dart';
import '../services/cloudflare_storage_service.dart';

class PropertyProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<PropertyModel> _properties = [];
  PropertyModel? _selectedProperty;
  bool _isLoading = false;
  String? _errorMessage;

  List<PropertyModel> get properties => _properties;
  PropertyModel? get selectedProperty => _selectedProperty;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadBrokerProperties(String brokerId) async {
    try {
      _isLoading = true;
      notifyListeners();

      final snap = await _firestore
          .collection('properties')
          .where('broker_id', isEqualTo: brokerId)
          .orderBy('created_at', descending: true)
          .get();
      _properties = snap.docs.map((d) => PropertyModel.fromJson(d.data())).toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addProperty({
    required String brokerId,
    required String title,
    required String description,
    required String propertyType,
    required String address,
    required String city,
    required String state,
    required double latitude,
    required double longitude,
    double? rentPrice,
    double? salePrice,
    required double areaSqft,
    required String ownershipStatus,
    required String availabilityStatus,
    List<String>? images,
    List<String>? amenities,
    Map<String, dynamic>? nearbyFacilities,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestore.collection('properties').add({
        'broker_id': brokerId,
        'title': title,
        'description': description,
        'property_type': propertyType,
        'address': address,
        'city': city,
        'state': state,
        'latitude': latitude,
        'longitude': longitude,
        'rent_price': rentPrice,
        'sale_price': salePrice,
        'area_sqft': areaSqft,
        'ownership_status': ownershipStatus,
        'availability_status': availabilityStatus,
        'images': images ?? [],
        'amenities': amenities ?? [],
        'nearby_facilities': nearbyFacilities ?? {},
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });

      await loadBrokerProperties(brokerId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProperty({
    required String propertyId,
    required String brokerId,
    String? title,
    String? description,
    String? availabilityStatus,
    double? rentPrice,
    double? salePrice,
    List<String>? images,
    List<String>? amenities,
    Map<String, dynamic>? nearbyFacilities,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      final updates = <String, dynamic>{
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (title != null) updates['title'] = title;
      if (description != null) updates['description'] = description;
      if (availabilityStatus != null) updates['availability_status'] = availabilityStatus;
      if (rentPrice != null) updates['rent_price'] = rentPrice;
      if (salePrice != null) updates['sale_price'] = salePrice;
      if (images != null) updates['images'] = images;
      if (amenities != null) updates['amenities'] = amenities;
      if (nearbyFacilities != null) updates['nearby_facilities'] = nearbyFacilities;

      final q = await _firestore.collection('properties').where('id', isEqualTo: propertyId).limit(1).get();
      if (q.docs.isNotEmpty) {
        await _firestore.collection('properties').doc(q.docs.first.id).update(updates);
      }

      await loadBrokerProperties(brokerId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteProperty(String propertyId, String brokerId) async {
    try {
      // Soft delete by archiving
      final q = await _firestore.collection('properties').where('id', isEqualTo: propertyId).limit(1).get();
      if (q.docs.isNotEmpty) {
        await _firestore.collection('properties').doc(q.docs.first.id).update({
          'availability_status': 'archived',
          'updated_at': DateTime.now().toIso8601String(),
        });
      }

      await loadBrokerProperties(brokerId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> restoreProperty(String propertyId, String brokerId, String previousStatus) async {
    try {
      final q = await _firestore.collection('properties').where('id', isEqualTo: propertyId).limit(1).get();
      if (q.docs.isNotEmpty) {
        await _firestore.collection('properties').doc(q.docs.first.id).update({
          'availability_status': previousStatus,
          'updated_at': DateTime.now().toIso8601String(),
        });
      }

      await loadBrokerProperties(brokerId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<String?> uploadPropertyImage(String brokerId, String filePath) async {
    try {
      final file = File(filePath);
      final ext = filePath.split('.').last;
      final filename = '${brokerId}_${DateTime.now().millisecondsSinceEpoch}.$ext';
      
      // Use Cloudflare R2 instead of Firebase Storage
      final url = await CloudflareR2StorageService.uploadFile(
        file: file,
        fileName: filename,
        folder: 'properties/$brokerId',
      );
      
      if (url == null) {
        _errorMessage = 'Failed to upload image to Cloudflare R2';
        notifyListeners();
      }
      
      return url;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  void selectProperty(PropertyModel property) {
    _selectedProperty = property;
    notifyListeners();
  }

  void clearSelectedProperty() {
    _selectedProperty = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
