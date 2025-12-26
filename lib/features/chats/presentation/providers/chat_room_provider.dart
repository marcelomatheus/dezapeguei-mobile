import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/enums.dart';
import '../../../../core/database/hive_service.dart';
import '../../data/repositories/chat_repository.dart';
import '../../data/websocket/chat_socket_client.dart';
import '../../domain/models/message_model.dart';
import '../../../../shared/models/user_model.dart';

enum ChatRoomState { initial, loading, loaded, error }

class ChatRoomProvider with ChangeNotifier {
  final ChatRepository _repository;
  final ChatSocketClient _socketClient;
  final String chatId;
  final String currentUserId;

  UserModel? _currentUser;
  final Map<String, UserModel> _participantsById = {};

  void Function(MessageModel)? _messageListener;
  void Function(MessageModel, String?)? _messageSentListener;
  void Function(List<MessageModel>)? _missedMessagesListener;

  ChatRoomState _state = ChatRoomState.initial;
  List<MessageModel> _messages = [];
  String? _errorMessage;
  String? _typingUserId;
  Timer? _typingTimer;
  final Set<String> _pendingClientRequestIds = {};

  ChatRoomState get state => _state;
  List<MessageModel> get messages => _messages;
  String? get errorMessage => _errorMessage;
  bool get isOtherUserTyping =>
      _typingUserId != null && _typingUserId != currentUserId;

  ChatRoomProvider({
    required ChatRepository repository,
    required ChatSocketClient socketClient,
    required this.chatId,
    required this.currentUserId,
  }) : _repository = repository,
       _socketClient = socketClient {
    _init();
  }

  Future<void> _init() async {
    _loadCurrentUser();
    await _loadCachedMessages();
    await _loadParticipants();
    await _ensureSocketConnected();
    await loadMessages();
    _setupSocketListeners();
    _socketClient.requestSync();
  }

  void _loadCurrentUser() {
    try {
      final user = HiveService.getUser();
      if (user != null) {
        _currentUser = UserModel.fromJson(Map<String, dynamic>.from(user));
      }
    } catch (e) {
      print('Error loading current user: $e');
    }
  }

  Future<void> _loadParticipants() async {
    try {
      final chat = await _repository.getChatById(chatId);
      for (final participant in chat.participants) {
        if (participant.user != null) {
          _participantsById[participant.userId] = participant.user!;
        }
      }
    } catch (e) {
      print('Error loading participants: $e');
    }
  }

  Future<void> _loadCachedMessages() async {
    try {
      final cached = HiveService.getCachedMessages(chatId);
      if (cached != null && cached.isNotEmpty) {
        _messages =
            cached
                .map((json) => MessageModel.fromJson(json))
                .map(_attachSender)
                .toList()
              ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
        _state = ChatRoomState.loaded;
        notifyListeners();
      }
    } catch (e) {
      print('Error loading cached messages: $e');
    }
  }

  void _setupSocketListeners() {
    _messageListener = (message) {
      if (message.chatId == chatId) {
        _addMessage(_attachSender(message));
        _socketClient.markAsRead(message.id);
        _repository.markAsRead(message.id).catchError((e) {
          print('Error marking as read: $e');
        });
      }
    };
    _socketClient.addMessageListener(_messageListener!);

    _messageSentListener = (message, clientRequestId) {
      if (clientRequestId != null &&
          _pendingClientRequestIds.contains(clientRequestId)) {
        _removeMessage(clientRequestId);
        _pendingClientRequestIds.remove(clientRequestId);
      }
      if (message.chatId == chatId) {
        _addMessage(_attachSender(message));
      }
    };
    _socketClient.addMessageSentListener(_messageSentListener!);

    _missedMessagesListener = (messages) {
      final related = messages.where((m) => m.chatId == chatId);
      for (final message in related) {
        _addMessage(message);
      }
    };
    _socketClient.addMissedMessagesListener(_missedMessagesListener!);
  }

  Future<void> _ensureSocketConnected() async {
    try {
      if (!_socketClient.isConnected) {
        await _socketClient.connect();
      }
    } catch (e) {
      print('Error connecting socket: $e');
    }
  }

  Future<void> loadMessages() async {
    try {
      _state = ChatRoomState.loading;
      notifyListeners();

      final messages = await _repository.getMessages(chatId);
      if (messages.isNotEmpty) {
        await HiveService.saveLastMessageCreatedAt(messages.last.createdAt);
      }
      _messages = List<MessageModel>.from(messages.map(_attachSender))
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      await _cacheMessages();
      _state = ChatRoomState.loaded;
      _errorMessage = null;

      // Mark all unread messages as read
      for (final message in messages) {
        if (message.senderId != currentUserId && !message.isRead) {
          _socketClient.markAsRead(message.id);
          await _repository.markAsRead(message.id);
        }
      }

      notifyListeners();
    } catch (e) {
      _state = ChatRoomState.error;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> sendMessage(String content) async {
    if (content.trim().isEmpty) return;

    try {
      await _ensureSocketConnected();

      // Create optimistic message
      final tempId = const Uuid().v4();
      final optimisticMessage = MessageModel(
        id: tempId,
        chatId: chatId,
        senderId: currentUserId,
        content: content,
        type: MessageType.TEXT,
        status: MessageStatus.SENDING,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        sender: _currentUser,
      );

      _addMessage(optimisticMessage);
      _pendingClientRequestIds.add(tempId);

      // Send via WebSocket
      _socketClient.sendMessage(
        chatId: chatId,
        content: content,
        clientRequestId: tempId,
      );
    } catch (e) {
      print('Error sending message: $e');
      // Update optimistic message to failed status
      final index = _messages.indexWhere(
        (m) => m.status == MessageStatus.SENDING,
      );
      if (index != -1) {
        _messages[index] = _messages[index].copyWith(
          status: MessageStatus.FAILED,
        );
        unawaited(_cacheMessages());
        notifyListeners();
      }
    }
  }

  void startTyping() {}

  void stopTyping() {}

  void _addMessage(MessageModel message) {
    final index = _messages.indexWhere((m) => m.id == message.id);
    if (index != -1) {
      _messages[index] = message;
    } else {
      _messages.add(message);
    }
    _messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    unawaited(_cacheMessages());
    notifyListeners();
  }

  void _removeMessage(String messageId) {
    _messages.removeWhere((m) => m.id == messageId);
    unawaited(_cacheMessages());
    notifyListeners();
  }

  void _updateMessageStatus(MessageModel message) {
    final index = _messages.indexWhere((m) => m.id == message.id);
    if (index != -1) {
      _messages[index] = message;
      _messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      unawaited(_cacheMessages());
      notifyListeners();
    }
  }

  void _updateMessageStatusById(String messageId, MessageStatus status) {
    final index = _messages.indexWhere((m) => m.id == messageId);
    if (index != -1) {
      _messages[index] = _messages[index].copyWith(status: status);
      _messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      unawaited(_cacheMessages());
      notifyListeners();
    }
  }

  MessageModel _attachSender(MessageModel message) {
    if (message.sender != null) return message;
    final sender = _participantsById[message.senderId];
    if (sender != null) {
      return message.copyWith(sender: sender);
    }
    // If message belongs to the current user, ensure sender is populated
    if (message.senderId == currentUserId && _currentUser != null) {
      return message.copyWith(sender: _currentUser);
    }
    return message;
  }

  Future<void> _cacheMessages() async {
    try {
      await HiveService.cacheMessages(chatId, _messages);
    } catch (e) {
      print('Error caching messages: $e');
    }
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    if (_messageListener != null) {
      _socketClient.removeMessageListener(_messageListener!);
    }
    if (_messageSentListener != null) {
      _socketClient.removeMessageSentListener(_messageSentListener!);
    }
    if (_missedMessagesListener != null) {
      _socketClient.removeMissedMessagesListener(_missedMessagesListener!);
    }
    super.dispose();
  }
}
