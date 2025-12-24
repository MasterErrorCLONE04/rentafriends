import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../../../../config/app_colors.dart';
import '../../../providers/chat_provider.dart';
import '../../../providers/auth_provider.dart';
import 'chat_room_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _loadChats();
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    if (!mounted) return;
    try {
      final text = _searchController.text;
      setState(() {
        _searchQuery = text.isNotEmpty ? text.toLowerCase().trim() : '';
      });
    } catch (e) {
      // Ignorar errores silenciosamente
      setState(() {
        _searchQuery = '';
      });
    }
  }

  List<dynamic> _filterChats(List<dynamic> chats) {
    if (chats.isEmpty) {
      return [];
    }

    final searchQuery = _searchQuery;
    if (searchQuery.isEmpty || searchQuery == '') {
      return chats;
    }

    return chats.where((chat) {
      try {
        final name = (chat.hostName ?? '').toLowerCase();
        final lastMessageContent = chat.lastMessage?.content;
        final lastMessage = lastMessageContent != null && lastMessageContent is String
            ? lastMessageContent.toLowerCase() 
            : '';
        return name.contains(searchQuery) || lastMessage.contains(searchQuery);
      } catch (e) {
        return false;
      }
    }).toList();
  }

  void _loadChats() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final authProvider = context.read<AuthProvider>();
      if (authProvider.currentUser != null) {
        context.read<ChatProvider>().loadClientChats(
              authProvider.currentUser!.id,
            );
      }
    });
  }

  String _formatChatTimestamp(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDate = DateTime(date.year, date.month, date.day);
    final difference = today.difference(messageDate).inDays;

    if (difference == 0) {
      // Hoy: mostrar hora en formato 12 horas con AM/PM
      return DateFormat('h:mm a', 'es_ES').format(date);
    } else if (difference == 1) {
      // Ayer
      return 'Ayer';
    } else if (difference < 7) {
      // Esta semana: mostrar día abreviado
      return DateFormat('EEE', 'es_ES').format(date);
    } else {
      // Más antiguo: mostrar fecha
      return DateFormat('d MMM', 'es_ES').format(date);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final chatProvider = context.watch<ChatProvider>();
    
    // Asegurar que chats siempre sea una lista válida
    final chats = chatProvider.chats;
    final filteredChats = _filterChats(chats);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Chat',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune),
            onPressed: () {
              // TODO: Implementar filtros
            },
          ),
        ],
      ),
      body: chatProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : chatProvider.error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 64,
                        color: AppColors.error,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Error al cargar mensajes',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          if (authProvider.currentUser != null) {
                            context.read<ChatProvider>().loadClientChats(
                                  authProvider.currentUser!.id,
                                );
                          }
                        },
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                )
              : chatProvider.chats.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.chat_bubble_outline,
                            size: 80,
                            color: AppColors.textTertiary,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No tienes mensajes',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 48),
                            child: Text(
                              'Tus conversaciones con hosts aparecerán aquí',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      children: [
                        // Barra de búsqueda
                        Container(
                          padding: const EdgeInsets.all(16),
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: TextField(
                              controller: _searchController,
                              decoration: InputDecoration(
                                hintText: 'Buscar chats...',
                                prefixIcon: const Icon(
                                  Icons.search,
                                  color: AppColors.textSecondary,
                                ),
                                suffixIcon: (_searchQuery.isNotEmpty && _searchQuery != '')
                                    ? IconButton(
                                        icon: const Icon(Icons.clear),
                                        onPressed: () {
                                          _searchController.clear();
                                        },
                                      )
                                    : null,
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ),
                        ),
                        // Lista de chats
                        Expanded(
                          child: filteredChats.isEmpty && _searchQuery.isNotEmpty && _searchQuery != ''
                              ? Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.search_off,
                                        size: 64,
                                        color: AppColors.textTertiary,
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        'No se encontraron chats',
                                        style: Theme.of(context).textTheme.titleMedium,
                                      ),
                                    ],
                                  ),
                                )
                              : RefreshIndicator(
                                  onRefresh: () async {
                                    if (authProvider.currentUser != null) {
                                      await context.read<ChatProvider>().loadClientChats(
                                            authProvider.currentUser!.id,
                                          );
                                    }
                                  },
                                  child: ListView.builder(
                                    padding: const EdgeInsets.symmetric(horizontal: 16),
                                    itemCount: filteredChats.length,
                                    itemBuilder: (context, index) {
                                      final chat = filteredChats[index];
                                      return _ChatListItem(
                                        chat: chat,
                                        formatTimestamp: _formatChatTimestamp,
                                        currentUserId: authProvider.currentUser?.id,
                                      );
                                    },
                                  ),
                                ),
                        ),
                      ],
                    ),
    );
  }
}

class _ChatListItem extends StatelessWidget {
  final chat;
  final String Function(DateTime) formatTimestamp;
  final String? currentUserId;

  const _ChatListItem({
    required this.chat,
    required this.formatTimestamp,
    this.currentUserId,
  });

  Color _getTimestampColor() {
    final lastMessage = chat.lastMessage;
    if (lastMessage == null) return AppColors.textSecondary;
    
    final now = DateTime.now();
    final messageDate = DateTime(
      lastMessage.createdAt.year,
      lastMessage.createdAt.month,
      lastMessage.createdAt.day,
    );
    final today = DateTime(now.year, now.month, now.day);
    final difference = today.difference(messageDate).inDays;
    
    // Si es hoy o tiene mensajes no leídos, usar color rosa
    if (difference == 0 || chat.unreadCount > 0) {
      return AppColors.primary;
    }
    return AppColors.textSecondary;
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.read<AuthProvider>();
    final lastMessage = chat.lastMessage;
    final timestamp = lastMessage != null
        ? formatTimestamp(lastMessage.createdAt)
        : '';

    return InkWell(
      onTap: () async {
        if (authProvider.currentUser == null) return;

        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatRoomScreen(chat: chat),
          ),
        );
        
        if (context.mounted) {
          final authProvider = context.read<AuthProvider>();
          if (authProvider.currentUser != null) {
            context.read<ChatProvider>().loadClientChats(
                  authProvider.currentUser!.id,
                );
          }
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            // Avatar con indicador de online (opcional)
            Stack(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: AppColors.primary,
                  backgroundImage: chat.hostAvatarUrl != null
                      ? CachedNetworkImageProvider(chat.hostAvatarUrl!)
                      : null,
                  child: chat.hostAvatarUrl == null
                      ? Text(
                          chat.hostName?.substring(0, 1).toUpperCase() ?? 'H',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      : null,
                ),
                // Indicador de online (puedes agregar lógica para esto más adelante)
                // Positioned(
                //   right: 0,
                //   bottom: 0,
                //   child: Container(
                //     width: 14,
                //     height: 14,
                //     decoration: BoxDecoration(
                //       color: Colors.green,
                //       shape: BoxShape.circle,
                //       border: Border.all(color: Colors.white, width: 2),
                //     ),
                //   ),
                // ),
              ],
            ),
            const SizedBox(width: 16),
            // Contenido del chat
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          chat.hostName ?? 'Host',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      if (timestamp.isNotEmpty) ...[
                        Text(
                          timestamp,
                          style: TextStyle(
                            fontSize: 13,
                            color: _getTimestampColor(),
                            fontWeight: chat.unreadCount > 0
                                ? FontWeight.w500
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          lastMessage?.content ?? 'Sin mensajes',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      if (chat.unreadCount > 0) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${chat.unreadCount}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ] else if (lastMessage != null && 
                                 lastMessage.senderId == currentUserId) ...[
                        // Solo mostrar checkmarks si el último mensaje es del usuario actual
                        const SizedBox(width: 8),
                        Icon(
                          lastMessage.isRead ? Icons.done_all : Icons.done,
                          size: 16,
                          color: lastMessage.isRead 
                              ? AppColors.primary 
                              : AppColors.textTertiary,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
