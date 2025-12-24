import 'package:flutter/foundation.dart';
import '../../data/repositories/chat_repository.dart';
import '../../data/models/chat_model.dart';
import '../../data/models/message_model.dart';

class ChatProvider with ChangeNotifier {
  final ChatRepository _chatRepository = ChatRepository();

  List<ChatModel> _chats = [];
  List<MessageModel> _messages = [];
  bool _isLoading = false;
  String? _error;
  ChatModel? _currentChat;

  List<ChatModel> get chats => _chats;
  List<MessageModel> get messages => _messages;
  bool get isLoading => _isLoading;
  String? get error => _error;
  ChatModel? get currentChat => _currentChat;

  // Cargar chats del cliente
  Future<void> loadClientChats(String clientId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _chats = await _chatRepository.getClientChats(clientId);
      _error = null;
    } catch (e) {
      _error = e.toString();
      _chats = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Cargar chats del host
  Future<void> loadHostChats(String hostId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _chats = await _chatRepository.getHostChats(hostId);
      _error = null;
    } catch (e) {
      _error = e.toString();
      _chats = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Cargar mensajes de un chat
  Future<void> loadChatMessages(String chatId, String currentUserId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _messages = await _chatRepository.getChatMessages(chatId, currentUserId);
      _currentChat = await _chatRepository.getChatById(chatId);
      _error = null;
    } catch (e) {
      _error = e.toString();
      _messages = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Enviar mensaje
  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String content,
  }) async {
    try {
      final message = await _chatRepository.sendMessage(
        chatId: chatId,
        senderId: senderId,
        content: content,
      );
      
      // Agregar el mensaje a la lista local
      _messages.add(message);
      
      // Recargar mensajes para asegurar que todo esté sincronizado
      _messages = await _chatRepository.getChatMessages(chatId, senderId);
      
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // Obtener chat por booking ID
  Future<ChatModel?> getChatByBookingId(String bookingId) async {
    try {
      return await _chatRepository.getChatByBookingId(bookingId);
    } catch (e) {
      return null;
    }
  }

  // Crear o obtener chat
  Future<ChatModel> createOrGetChat({
    required String clientId,
    required String hostId,
    String? bookingId,
  }) async {
    try {
      return await _chatRepository.createOrGetChat(
        clientId: clientId,
        hostId: hostId,
        bookingId: bookingId,
      );
    } catch (e) {
      rethrow;
    }
  }

  // Marcar mensajes como leídos
  Future<void> markAsRead(String chatId, String userId) async {
    try {
      await _chatRepository.markMessagesAsRead(chatId, userId);
      // Actualizar estado local
      for (var message in _messages) {
        if (message.chatId == chatId && !message.isMine) {
          message = message.copyWith(isRead: true);
        }
      }
      notifyListeners();
    } catch (e) {
      // Ignorar errores silenciosamente
    }
  }

  void clearMessages() {
    _messages = [];
    _currentChat = null;
    notifyListeners();
  }
}

