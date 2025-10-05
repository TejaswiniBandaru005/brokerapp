import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/deal_request_model.dart';
import '../models/message_model.dart';

class ChatProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<DealRequestModel> _dealRequests = [];
  List<MessageModel> _messages = [];
  DealRequestModel? _activeConversation;
  bool _isLoading = false;
  String? _errorMessage;

  List<DealRequestModel> get dealRequests => _dealRequests;
  List<MessageModel> get messages => _messages;
  DealRequestModel? get activeConversation => _activeConversation;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Load all deal requests for a broker
  Future<void> loadDealRequests(String brokerId) async {
    try {
      _isLoading = true;
      notifyListeners();

      final querySnapshot = await _firestore
          .collection('deal_requests')
          .where('broker_id', isEqualTo: brokerId)
          .orderBy('created_at', descending: true)
          .get();

      _dealRequests = querySnapshot.docs.map((doc) {
        final data = doc.data();

        // Firestore doesn't do joins -> fetch customer + property manually
        final customer = data['customer'] ?? {}; // Ensure customer field exists
        final property = data['property'] ?? {};

        return DealRequestModel.fromJson({
          'id': doc.id,
          ...data,
          'customer_name': customer['full_name'],
          'customer_phone': customer['phone'],
          'customer_business_type': customer['business_type'],
          'property_title': property['title'],
          'property_address': property['address'],
        });
      }).toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load all messages for a conversation
  Future<void> loadMessages(String conversationId) async {
    try {
      final querySnapshot = await _firestore
          .collection('messages')
          .where('conversation_id', isEqualTo: conversationId)
          .orderBy('created_at', descending: true)
          .get();

      _messages = querySnapshot.docs
          .map((doc) => MessageModel.fromJson({
        'id': doc.id,
        ...doc.data(),
      }))
          .toList();

      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Send a new message
  Future<bool> sendMessage({
    required String conversationId,
    required String senderId,
    required String senderType,
    String? messageText,
    String? imageUrl,
    String? documentUrl,
  }) async {
    try {
      String messageType = 'text';
      if (imageUrl != null) messageType = 'image';
      if (documentUrl != null) messageType = 'document';

      await _firestore.collection('messages').add({
        'conversation_id': conversationId,
        'sender_id': senderId,
        'sender_type': senderType,
        'message_text': messageText,
        'image_url': imageUrl,
        'document_url': documentUrl,
        'message_type': messageType,
        'created_at': FieldValue.serverTimestamp(),
      });

      await loadMessages(conversationId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Update status of a deal
  Future<bool> updateDealStatus(String dealRequestId, String status, {double? dealAmount}) async {
    try {
      final updates = <String, dynamic>{
        'status': status,
        'updated_at': FieldValue.serverTimestamp(),
      };

      if (dealAmount != null) {
        updates['deal_amount'] = dealAmount;
      }

      await _firestore.collection('deal_requests').doc(dealRequestId).update(updates);

      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Active conversation helpers
  void setActiveConversation(DealRequestModel dealRequest) {
    _activeConversation = dealRequest;
    notifyListeners();
  }

  void clearActiveConversation() {
    _activeConversation = null;
    _messages = [];
    notifyListeners();
  }

  /// Error handling
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
