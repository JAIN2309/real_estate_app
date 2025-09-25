import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/chat_model.dart';
import '../core/services/firebase_service.dart';
import 'auth_controller.dart';

class ChatController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseService.firestore;
  final AuthController _authController = Get.find<AuthController>();

  final RxList<ChatModel> _chats = <ChatModel>[].obs;
  final RxList<MessageModel> _messages = <MessageModel>[].obs;
  final RxBool _isLoading = false.obs;
  final RxString _currentChatId = ''.obs;

  List<ChatModel> get chats => _chats;
  RxList<MessageModel> get messages => _messages;
  bool get isLoading => _isLoading.value;
  String get currentChatId => _currentChatId.value;

  @override
  void onInit() {
    super.onInit();
    loadChats();
  }

  Future<void> loadChats() async {
    if (_authController.userModel == null) return;

    try {
      _isLoading.value = true;
      
      _firestore
          .collection('chats')
          .where('participants', arrayContains: _authController.userModel!.id)
          .orderBy('lastMessageTime', descending: true)
          .snapshots()
          .listen((snapshot) {
        _chats.value = snapshot.docs
            .map((doc) => ChatModel.fromFirestore(doc))
            .toList();
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to load chats: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  Future<String> createOrGetChat(String otherUserId, {String? propertyId, String? propertyTitle}) async {
    if (_authController.userModel == null) return '';

    try {
      final currentUserId = _authController.userModel!.id;
      
      // Check if chat already exists
      final existingChatQuery = await _firestore
          .collection('chats')
          .where('participants', arrayContains: currentUserId)
          .get();

      for (var doc in existingChatQuery.docs) {
        final chat = ChatModel.fromFirestore(doc);
        if (chat.participants.contains(otherUserId)) {
          return doc.id;
        }
      }

      // Create new chat
      final chatData = {
        'participants': [currentUserId, otherUserId],
        'propertyId': propertyId,
        'propertyTitle': propertyTitle,
        'lastMessage': '',
        'lastMessageSenderId': '',
        'lastMessageTime': FieldValue.serverTimestamp(),
        'unreadCounts': {
          currentUserId: 0,
          otherUserId: 0,
        },
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      final docRef = await _firestore.collection('chats').add(chatData);
      return docRef.id;
    } catch (e) {
      Get.snackbar('Error', 'Failed to create chat: $e');
      return '';
    }
  }

  void loadMessages(String chatId) {
    _currentChatId.value = chatId;
    
    _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .limit(50)
        .snapshots()
        .listen((snapshot) {
      _messages.value = snapshot.docs
          .map((doc) => MessageModel.fromFirestore(doc))
          .toList();
    });

    // Mark messages as read
    _markMessagesAsRead(chatId);
  }

  Future<void> sendMessage(String chatId, String content, {String type = 'text'}) async {
    if (_authController.userModel == null || content.trim().isEmpty) return;

    try {
      final user = _authController.userModel!;
      final message = MessageModel(
        id: '',
        chatId: chatId,
        senderId: user.id,
        senderName: user.name,
        content: content.trim(),
        type: type,
        timestamp: DateTime.now(),
      );

      // Add message to subcollection
      await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .add(message.toFirestore());

      // Update chat's last message
      await _firestore.collection('chats').doc(chatId).update({
        'lastMessage': content.trim(),
        'lastMessageSenderId': user.id,
        'lastMessageTime': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Update unread count for other participants
      final chatDoc = await _firestore.collection('chats').doc(chatId).get();
      if (chatDoc.exists) {
        final chat = ChatModel.fromFirestore(chatDoc);
        final otherParticipants = chat.participants.where((id) => id != user.id);
        
        Map<String, int> unreadCounts = Map.from(chat.unreadCounts);
        for (String participantId in otherParticipants) {
          unreadCounts[participantId] = (unreadCounts[participantId] ?? 0) + 1;
        }
        
        await _firestore.collection('chats').doc(chatId).update({
          'unreadCounts': unreadCounts,
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to send message: $e');
    }
  }

  Future<void> _markMessagesAsRead(String chatId) async {
    if (_authController.userModel == null) return;

    try {
      final userId = _authController.userModel!.id;
      
      // Reset unread count for current user
      await _firestore.collection('chats').doc(chatId).update({
        'unreadCounts.$userId': 0,
      });
    } catch (e) {
      // Silently fail for read receipts
    }
  }

  int getUnreadCount(String chatId) {
    if (_authController.userModel == null) return 0;
    
    try {
      final chat = _chats.firstWhere((chat) => chat.id == chatId);
      return chat.unreadCounts[_authController.userModel!.id] ?? 0;
    } catch (e) {
      return 0;
    }
  }

  int get totalUnreadCount {
    if (_authController.userModel == null) return 0;
    
    int total = 0;
    for (var chat in _chats) {
      total += chat.unreadCounts[_authController.userModel!.id] ?? 0;
    }
    return total;
  }

  String getOtherParticipantName(ChatModel chat) {
    // This would typically fetch the other user's name from Firestore
    // For now, return a placeholder
    return 'User';
  }

  void clearCurrentChat() {
    _currentChatId.value = '';
    _messages.clear();
  }
}
