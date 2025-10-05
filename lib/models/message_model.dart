class MessageModel {
  final String id;
  final String conversationId;
  final String senderId;
  final String senderType;
  final String? messageText;
  final String? imageUrl;
  final String? documentUrl;
  final String messageType;
  final DateTime createdAt;

  MessageModel({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.senderType,
    this.messageText,
    this.imageUrl,
    this.documentUrl,
    required this.messageType,
    required this.createdAt,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'] as String,
      conversationId: json['conversation_id'] as String,
      senderId: json['sender_id'] as String,
      senderType: json['sender_type'] as String,
      messageText: json['message_text'] as String?,
      imageUrl: json['image_url'] as String?,
      documentUrl: json['document_url'] as String?,
      messageType: json['message_type'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'conversation_id': conversationId,
      'sender_id': senderId,
      'sender_type': senderType,
      'message_text': messageText,
      'image_url': imageUrl,
      'document_url': documentUrl,
      'message_type': messageType,
      'created_at': createdAt.toIso8601String(),
    };
  }

  bool get isTextMessage => messageType == 'text';
  bool get isImageMessage => messageType == 'image';
  bool get isDocumentMessage => messageType == 'document';
  bool get isSentByBroker => senderType == 'broker';
}
