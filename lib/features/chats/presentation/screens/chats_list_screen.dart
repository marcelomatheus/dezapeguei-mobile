import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../../../../shared/utils/formatters.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/chat_list_provider.dart';
import '../../data/websocket/chat_socket_client.dart';

class ChatsListScreen extends StatefulWidget {
  const ChatsListScreen({super.key});

  @override
  State<ChatsListScreen> createState() => _ChatsListScreenState();
}

class _ChatsListScreenState extends State<ChatsListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _connectSocket();
    });
  }

  Future<void> _connectSocket() async {
    try {
      final socketClient = context.read<ChatSocketClient>();
      if (!socketClient.isConnected) {
        await socketClient.connect();
      }
    } catch (e) {
      print('Error connecting to socket: $e');
    }
  }

  Future<void> _refreshChats() async {
    await context.read<ChatListProvider>().fetchChats();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final currentUserId = authProvider.user?.id;

    if (currentUserId == null) {
      return const Scaffold(
        body: Center(child: Text('Você precisa estar logado')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Conversas'),
        actions: [
          Consumer<ChatSocketClient>(
            builder: (context, socket, child) {
              return Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Icon(
                  Icons.circle,
                  size: 12,
                  color: socket.isConnected ? Colors.green : Colors.red,
                ),
              );
            },
          ),
        ],
      ),
      body: Consumer<ChatListProvider>(
        builder: (context, provider, child) {
          if (provider.state == ChatListState.loading &&
              provider.chats.isEmpty) {
            return const LoadingWidget(message: 'Carregando conversas...');
          }

          if (provider.state == ChatListState.error) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    provider.errorMessage ?? 'Erro ao carregar conversas',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _refreshChats,
                    child: const Text('Tentar Novamente'),
                  ),
                ],
              ),
            );
          }

          if (provider.chats.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.chat_bubble_outline,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Nenhuma conversa ainda',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Comece conversando com vendedores',
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refreshChats,
            child: ListView.separated(
              itemCount: provider.chats.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final chat = provider.chats[index];
                final otherUserName = chat.getOtherParticipantName(
                  currentUserId,
                );
                final otherUserAvatar = chat.getOtherParticipantAvatar(
                  currentUserId,
                );

                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.primaryContainer,
                    backgroundImage: otherUserAvatar != null
                        ? CachedNetworkImageProvider(otherUserAvatar)
                        : null,
                    child: otherUserAvatar == null
                        ? Text(
                            otherUserName[0].toUpperCase(),
                            style: TextStyle(
                              color: Theme.of(
                                context,
                              ).colorScheme.onPrimaryContainer,
                            ),
                          )
                        : null,
                  ),
                  title: Text(
                    otherUserName,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    chat.lastMessageContent ?? 'Sem mensagens',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  trailing: chat.lastMessageAt != null
                      ? Text(
                          Formatters.formatRelativeTime(chat.lastMessageAt!),
                          style: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 12,
                          ),
                        )
                      : null,
                  onTap: () {
                    context.push('/chats/${chat.id}');
                  },
                );
              },
            ),
          );
        },
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 1),
    );
  }
}
