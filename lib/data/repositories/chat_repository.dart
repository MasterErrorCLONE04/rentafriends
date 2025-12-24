import '../../core/supabase_config.dart';
import '../models/chat_model.dart';
import '../models/message_model.dart';

class ChatRepository {
  final _chats = SupabaseConfig.chats;
  final _messages = SupabaseConfig.messages;

  // Crear o obtener chat existente
  Future<ChatModel> createOrGetChat({
    required String clientId,
    required String hostId,
    String? bookingId,
  }) async {
    try {
      // Verificar si ya existe un chat entre estos usuarios
      final existingChat = await _chats
          .select()
          .eq('client_id', clientId)
          .eq('host_id', hostId)
          .maybeSingle();

      if (existingChat != null) {
        // Si existe y tiene booking_id, actualizarlo si es necesario
        if (bookingId != null && existingChat['booking_id'] == null) {
          await _chats.update({'booking_id': bookingId}).eq('id', existingChat['id']);
        }
        return ChatModel.fromJson(existingChat);
      }

      // Crear nuevo chat
      final chatData = {
        'client_id': clientId,
        'host_id': hostId,
        'booking_id': bookingId,
        'created_at': DateTime.now().toIso8601String(),
      };

      final response = await _chats.insert(chatData).select().single();
      return ChatModel.fromJson(response);
    } catch (e) {
      throw Exception('Error al crear/obtener chat: $e');
    }
  }

  // Obtener chats del cliente
  Future<List<ChatModel>> getClientChats(String clientId) async {
    try {
      final response = await _chats
          .select('*, hosts(name, avatar_url, user_id)')
          .eq('client_id', clientId)
          .order('created_at', ascending: false);

      final chats = <ChatModel>[];

      for (final chat in response as List) {
        final chatData = Map<String, dynamic>.from(chat);
        
        if (chat['hosts'] != null) {
          chatData['host_name'] = chat['hosts']['name'];
          chatData['host_avatar_url'] = chat['hosts']['avatar_url'];
        }

        // Obtener último mensaje con información de si es del usuario actual
        final lastMessage = await _getLastMessage(chat['id'] as String, currentUserId: clientId);
        if (lastMessage != null) {
          chatData['last_message'] = lastMessage.toJson();
        }

        // Obtener conteo de mensajes no leídos
        final unreadCount = await _getUnreadCount(chat['id'] as String, clientId);
        chatData['unread_count'] = unreadCount;

        chats.add(ChatModel.fromJson(chatData));
      }

      return chats;
    } catch (e) {
      throw Exception('Error al obtener chats del cliente: $e');
    }
  }

  // Obtener chats del host
  Future<List<ChatModel>> getHostChats(String hostId) async {
    try {
      final response = await _chats
          .select('*, users!chats_client_id_fkey(name, avatar_url)')
          .eq('host_id', hostId)
          .order('created_at', ascending: false);

      final chats = <ChatModel>[];

      for (final chat in response as List) {
        final chatData = Map<String, dynamic>.from(chat);
        
        if (chat['users'] != null) {
          chatData['client_name'] = chat['users']['name'];
          chatData['client_avatar_url'] = chat['users']['avatar_url'];
        }

        // Obtener conteo de mensajes no leídos primero para obtener hostUserId
        final hostUserId = await _getHostUserId(hostId);
        
        // Obtener último mensaje con información de si es del usuario actual
        final lastMessage = await _getLastMessage(
          chat['id'] as String, 
          currentUserId: hostUserId,
        );
        if (lastMessage != null) {
          chatData['last_message'] = lastMessage.toJson();
        }

        // Obtener conteo de mensajes no leídos
        final unreadCount = hostUserId != null 
            ? await _getUnreadCount(chat['id'] as String, hostUserId)
            : 0;
        chatData['unread_count'] = unreadCount;

        chats.add(ChatModel.fromJson(chatData));
      }

      return chats;
    } catch (e) {
      throw Exception('Error al obtener chats del host: $e');
    }
  }

  // Obtener chat por ID
  Future<ChatModel?> getChatById(String chatId) async {
    try {
      final response = await _chats
          .select('*, hosts(name, avatar_url), users!chats_client_id_fkey(name, avatar_url)')
          .eq('id', chatId)
          .single();

      final chatData = Map<String, dynamic>.from(response);
      
      if (response['hosts'] != null) {
        chatData['host_name'] = response['hosts']['name'];
        chatData['host_avatar_url'] = response['hosts']['avatar_url'];
      }
      if (response['users'] != null) {
        chatData['client_name'] = response['users']['name'];
        chatData['client_avatar_url'] = response['users']['avatar_url'];
      }

      return ChatModel.fromJson(chatData);
    } catch (e) {
      return null;
    }
  }

  // Obtener chat por booking ID
  Future<ChatModel?> getChatByBookingId(String bookingId) async {
    try {
      final response = await _chats
          .select('*, hosts(name, avatar_url), users!chats_client_id_fkey(name, avatar_url)')
          .eq('booking_id', bookingId)
          .maybeSingle();

      if (response == null) return null;

      final chatData = Map<String, dynamic>.from(response);
      
      if (response['hosts'] != null) {
        chatData['host_name'] = response['hosts']['name'];
        chatData['host_avatar_url'] = response['hosts']['avatar_url'];
      }
      if (response['users'] != null) {
        chatData['client_name'] = response['users']['name'];
        chatData['client_avatar_url'] = response['users']['avatar_url'];
      }

      return ChatModel.fromJson(chatData);
    } catch (e) {
      return null;
    }
  }

  // Obtener mensajes de un chat
  Future<List<MessageModel>> getChatMessages(String chatId, String currentUserId) async {
    try {
      final response = await _messages
          .select('*, users!messages_sender_id_fkey(name, avatar_url)')
          .eq('chat_id', chatId)
          .order('created_at', ascending: true);

      return (response as List).map((message) {
        final messageData = Map<String, dynamic>.from(message);
        messageData['is_mine'] = message['sender_id'] == currentUserId;
        
        if (message['users'] != null) {
          messageData['sender_name'] = message['users']['name'];
          messageData['sender_avatar'] = message['users']['avatar_url'];
        }

        return MessageModel.fromJson(messageData);
      }).toList();
    } catch (e) {
      throw Exception('Error al obtener mensajes: $e');
    }
  }

  // Enviar mensaje
  Future<MessageModel> sendMessage({
    required String chatId,
    required String senderId,
    required String content,
  }) async {
    try {
      final messageData = {
        'chat_id': chatId,
        'sender_id': senderId,
        'content': content,
        'is_read': false,
        'created_at': DateTime.now().toIso8601String(),
      };

      final response = await _messages.insert(messageData).select().single();
      final messageJson = Map<String, dynamic>.from(response);
      messageJson['is_mine'] = true;

      return MessageModel.fromJson(messageJson);
    } catch (e) {
      throw Exception('Error al enviar mensaje: $e');
    }
  }

  // Marcar mensajes como leídos
  Future<void> markMessagesAsRead(String chatId, String userId) async {
    try {
      await _messages
          .update({'is_read': true})
          .eq('chat_id', chatId)
          .neq('sender_id', userId)
          .eq('is_read', false);
    } catch (e) {
      // Ignorar errores silenciosamente
    }
  }

  // Métodos auxiliares privados
  Future<MessageModel?> _getLastMessage(String chatId, {String? currentUserId}) async {
    try {
      final response = await _messages
          .select('*, users!messages_sender_id_fkey(name, avatar_url)')
          .eq('chat_id', chatId)
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();

      if (response == null) return null;

      final messageData = Map<String, dynamic>.from(response);
      if (response['users'] != null) {
        messageData['sender_name'] = response['users']['name'];
        messageData['sender_avatar'] = response['users']['avatar_url'];
      }
      
      // Establecer is_mine si se proporciona currentUserId
      if (currentUserId != null) {
        messageData['is_mine'] = response['sender_id'] == currentUserId;
      }

      return MessageModel.fromJson(messageData);
    } catch (e) {
      return null;
    }
  }

  Future<int> _getUnreadCount(String chatId, String userId) async {
    try {
      final response = await _messages
          .select()
          .eq('chat_id', chatId)
          .neq('sender_id', userId)
          .eq('is_read', false);

      return (response as List).length;
    } catch (e) {
      return 0;
    }
  }

  Future<String?> _getHostUserId(String hostId) async {
    try {
      final response = await SupabaseConfig.hosts
          .select('user_id')
          .eq('id', hostId)
          .single();

      return response['user_id'] as String?;
    } catch (e) {
      return null;
    }
  }
}

