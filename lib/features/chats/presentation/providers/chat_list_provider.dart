import 'package:flutter/foundation.dart';
import '../../../../core/database/hive_service.dart';
import '../../data/repositories/chat_repository.dart';
import '../../data/websocket/chat_socket_client.dart';
import '../../domain/models/chat_model.dart';
import '../../domain/models/message_model.dart';

enum ChatListState { initial, loading, loaded, error }

class ChatListProvider with ChangeNotifier {
  final ChatRepository _repository;
  final ChatSocketClient _socketClient;
  String? _currentUserId;
  late final void Function(List<MessageModel>) _missedMessagesHandler;

  ChatListState _state = ChatListState.initial;
  List<ChatModel> _chats = [];
  String? _errorMessage;

  ChatListState get state => _state;
  List<ChatModel> get chats => _chats;
  String? get errorMessage => _errorMessage;

  ChatListProvider(this._repository, this._socketClient) {
    _init();
  }

  Future<void> _init() async {
    _loadCurrentUser();
    await _loadCachedChats();
    await _ensureSocketConnected();
    _setupSocketListeners();
    await fetchChats();
  }

  void _loadCurrentUser() {
    try {
      final user = HiveService.getUser();
      if (user != null && user['id'] is String) {
        _currentUserId = user['id'] as String;
      }
    } catch (e) {
      print('Error loading current user: $e');
    }
  }

  Future<void> _loadCachedChats() async {
    try {
      final cached = await HiveService.getCachedChats();
      if (cached != null && cached.isNotEmpty) {
        _chats = cached
            .map<ChatModel>((json) => ChatModel.fromJson(json))
            .toList();
        _state = ChatListState.loaded;
        notifyListeners();
      }
    } catch (e) {
      print('Error loading cached chats: $e');
    }
  }

  void _setupSocketListeners() {
    _missedMessagesHandler = (_) async {
      await fetchChats();
    };
    _socketClient.addMessageListener(_updateChatWithNewMessage);
    _socketClient.addMessageSentListener(_onMessageSent);
    _socketClient.addMissedMessagesListener(_missedMessagesHandler);
    _socketClient.addConnectListener(() {
      _socketClient.requestSync();
    });
  }

  void _onMessageSent(MessageModel message, String? _) {
    _updateChatWithNewMessage(message);
  }

  void _updateChatWithNewMessage(MessageModel message) {
    final chatIndex = _chats.indexWhere((c) => c.id == message.chatId);
    if (chatIndex != -1) {
      final updatedChat = ChatModel(
        id: _chats[chatIndex].id,
        participants: _chats[chatIndex].participants,
        lastMessageContent: message.content,
        lastMessageAt: message.createdAt,
        createdAt: _chats[chatIndex].createdAt,
        updatedAt: DateTime.now(),
      );
      _chats[chatIndex] = updatedChat;

      _chats.removeAt(chatIndex);
      _chats.insert(0, updatedChat);

      notifyListeners();
      _cacheChats();
    } else {
      fetchChats();
    }
  }

  Future<void> fetchChats({String? userId}) async {
    try {
      if (_chats.isEmpty) {
        _state = ChatListState.loading;
        notifyListeners();
      }

      final chats = await _repository.getChats(
        userId: userId ?? _currentUserId,
      );
      _chats = chats;
      _state = ChatListState.loaded;
      _errorMessage = null;

      await _cacheChats();
      notifyListeners();
    } catch (e) {
      _state = ChatListState.error;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> _ensureSocketConnected() async {
    try {
      if (!_socketClient.isConnected) {
        await _socketClient.connect();
        _socketClient.requestSync();
      }
    } catch (e) {
      print('Error ensuring socket connection: $e');
    }
  }

  Future<ChatModel> createOrGetChat(
    String currentUserId,
    String otherUserId,
  ) async {
    try {
      // Check if chat already exists
      final existingChat = await _repository.findChatByParticipants(
        currentUserId,
        otherUserId,
      );
      if (existingChat != null) {
        return existingChat;
      }

      // Create new chat
      final chat = await _repository.createChat([currentUserId, otherUserId]);
      _chats.insert(0, chat);
      await _cacheChats();
      notifyListeners();
      return chat;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> _cacheChats() async {
    try {
      await HiveService.cacheChats(_chats);
    } catch (e) {
      print('Error caching chats: $e');
    }
  }

  @override
  void dispose() {
    _socketClient.removeMessageListener(_updateChatWithNewMessage);
    _socketClient.removeMessageSentListener(_onMessageSent);
    _socketClient.removeMissedMessagesListener(_missedMessagesHandler);
    super.dispose();
  }
}
