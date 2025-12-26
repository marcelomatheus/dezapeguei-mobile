import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../../../core/database/hive_service.dart';
import '../../domain/models/message_model.dart';
import '../../../../core/constants/api_constants.dart';

class ChatSocketClient {
  IO.Socket? _socket;
  bool _isConnected = false;

  final List<void Function(MessageModel)> _messageListeners = [];
  final List<void Function(MessageModel, String?)> _messageSentListeners = [];
  final List<void Function(List<MessageModel>)> _missedMessagesListeners = [];
  final List<void Function()> _connectListeners = [];
  final List<void Function()> _disconnectListeners = [];
  final List<void Function(dynamic)> _errorListeners = [];

  bool get isConnected => _isConnected;

  Future<void> connect() async {
    if (_isConnected) return;

    final accessToken = HiveService.getAccessToken();
    if (accessToken == null) {
      throw Exception('No access token found');
    }

    final wsUrl = dotenv.env['WS_URL'] ?? ApiConstants.wsUrl;
    final lastMessage = HiveService.getLastMessageCreatedAt();

    _socket = IO.io(
      wsUrl,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .enableAutoConnect()
          .setAuth({'token': accessToken})
          .setQuery({
            if (lastMessage != null)
              'lastMessageCreatedAt': lastMessage.toIso8601String(),
          })
          .build(),
    );

    _socket!.onConnect((_) {
      _isConnected = true;
      _notifyVoid(_connectListeners);
    });

    _socket!.onDisconnect((_) {
      _isConnected = false;
      _notifyVoid(_disconnectListeners);
    });

    _socket!.onConnectError((data) {
      _notifyError(data);
    });

    _socket!.onError((data) {
      _notifyError(data);
    });

    _socket!.on('message', (data) {
      try {
        final message = MessageModel.fromJson(data as Map<String, dynamic>);
        _updateLastMessageTimestamp(message.createdAt);
        _notifyMessage(message);
      } catch (e) {
        _notifyError(e);
      }
    });

    _socket!.on('messageSent', (data) {
      try {
        final payload = data as Map<String, dynamic>;
        final message = MessageModel.fromJson(
          payload['message'] as Map<String, dynamic>,
        );
        _updateLastMessageTimestamp(message.createdAt);
        _notifyMessageSent(message, payload['clientRequestId'] as String?);
      } catch (e) {
        _notifyError(e);
      }
    });

    _socket!.on('missedMessages', (data) {
      try {
        final list = (data as List)
            .map((e) => MessageModel.fromJson(e as Map<String, dynamic>))
            .toList();
        if (list.isNotEmpty) {
          _updateLastMessageTimestamp(list.last.createdAt);
        }
        _notifyMissedMessages(list);
      } catch (e) {
        _notifyError(e);
      }
    });

    _socket!.on('syncComplete', (_) {
      // no-op hook for now
    });

    _socket!.connect();
  }

  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
    _isConnected = false;
  }

  void sendMessage({
    required String chatId,
    required String content,
    String? clientRequestId,
  }) {
    if (!_isConnected || _socket == null) {
      throw Exception('Socket not connected');
    }
    _socket!.emit('sendMessage', {
      'chatId': chatId,
      'content': content,
      if (clientRequestId != null) 'clientRequestId': clientRequestId,
    });
  }

  void markAsRead(String messageId) {
    if (!_isConnected || _socket == null) return;
    _socket!.emit('markAsRead', {'messageId': messageId});
  }

  void requestSync() {
    if (!_isConnected || _socket == null) return;
    final lastMessage = HiveService.getLastMessageCreatedAt();
    _socket!.emit('syncMessages', {
      if (lastMessage != null) 'since': lastMessage.toIso8601String(),
    });
  }

  // Listener registration
  void addMessageListener(void Function(MessageModel) listener) {
    _messageListeners.add(listener);
  }

  void removeMessageListener(void Function(MessageModel) listener) {
    _messageListeners.remove(listener);
  }

  void addMessageSentListener(void Function(MessageModel, String?) listener) {
    _messageSentListeners.add(listener);
  }

  void removeMessageSentListener(
    void Function(MessageModel, String?) listener,
  ) {
    _messageSentListeners.remove(listener);
  }

  void addMissedMessagesListener(void Function(List<MessageModel>) listener) {
    _missedMessagesListeners.add(listener);
  }

  void removeMissedMessagesListener(
    void Function(List<MessageModel>) listener,
  ) {
    _missedMessagesListeners.remove(listener);
  }

  void addConnectListener(void Function() listener) {
    _connectListeners.add(listener);
  }

  void removeConnectListener(void Function() listener) {
    _connectListeners.remove(listener);
  }

  void addDisconnectListener(void Function() listener) {
    _disconnectListeners.add(listener);
  }

  void removeDisconnectListener(void Function() listener) {
    _disconnectListeners.remove(listener);
  }

  void addErrorListener(void Function(dynamic) listener) {
    _errorListeners.add(listener);
  }

  void removeErrorListener(void Function(dynamic) listener) {
    _errorListeners.remove(listener);
  }

  void _notifyMessage(MessageModel message) {
    for (final listener in List.of(_messageListeners)) {
      listener(message);
    }
  }

  void _notifyMessageSent(MessageModel message, String? clientRequestId) {
    for (final listener in List.of(_messageSentListeners)) {
      listener(message, clientRequestId);
    }
  }

  void _notifyMissedMessages(List<MessageModel> messages) {
    for (final listener in List.of(_missedMessagesListeners)) {
      listener(messages);
    }
  }

  void _notifyVoid(List<void Function()> listeners) {
    for (final listener in List.of(listeners)) {
      listener();
    }
  }

  void _notifyError(dynamic error) {
    for (final listener in List.of(_errorListeners)) {
      listener(error);
    }
  }

  void _updateLastMessageTimestamp(DateTime? timestamp) {
    if (timestamp != null) {
      HiveService.saveLastMessageCreatedAt(timestamp);
    }
  }

  void dispose() {
    disconnect();
    _messageListeners.clear();
    _messageSentListeners.clear();
    _missedMessagesListeners.clear();
    _connectListeners.clear();
    _disconnectListeners.clear();
    _errorListeners.clear();
  }
}
