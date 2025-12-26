import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/enums.dart';
import '../../../../core/widgets/image_carousel.dart';
import '../../../../shared/utils/formatters.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/offers_provider.dart';
import '../../../wishlists/presentation/providers/wishlists_provider.dart';
import '../../../users/data/repositories/users_repository.dart';
import '../../../../shared/models/user_model.dart';
import '../../../chats/data/repositories/chat_repository.dart';
import '../../../chats/data/websocket/chat_socket_client.dart';

class OfferDetailScreen extends StatefulWidget {
  final String offerId;

  const OfferDetailScreen({super.key, required this.offerId});

  @override
  State<OfferDetailScreen> createState() => _OfferDetailScreenState();
}

class _OfferDetailScreenState extends State<OfferDetailScreen> {
  Future<UserModel?>? _sellerFuture;
  bool _isCreatingChat = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OffersProvider>().fetchOffers();
      final auth = context.read<AuthProvider>();
      if (auth.user != null) {
        context.read<WishlistsProvider>().fetchMyWishlists(auth.user!.id);
      }
      _sellerFuture = _loadSeller();
    });
  }

  Future<UserModel?> _loadSeller() async {
    final offersProvider = context.read<OffersProvider>();
    final offer = offersProvider.offers.firstWhere(
      (o) => o.id == widget.offerId,
      orElse: () => throw Exception('Oferta não encontrada'),
    );
    return context.read<UsersRepository>().getUserById(offer.sellerId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<OffersProvider>(
        builder: (context, provider, child) {
          final offer = provider.offers.firstWhere(
            (o) => o.id == widget.offerId,
            orElse: () => throw Exception('Oferta não encontrada'),
          );

          return CustomScrollView(
            slivers: [
              // App Bar with Image
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: offer.imageUrl.isNotEmpty
                      ? ImageCarousel(imageUrls: offer.imageUrl)
                      : Container(
                          color: Colors.grey[300],
                          child: const Icon(
                            Icons.image_not_supported,
                            size: 64,
                            color: Colors.grey,
                          ),
                        ),
                ),
              ),

              // Content
              SliverList(
                delegate: SliverChildListDelegate([
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title
                        Text(
                          offer.title,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),

                        // Price
                        Row(
                          children: [
                            if (offer.hasPromotion) ...[
                              Text(
                                Formatters.formatPrice(offer.price),
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(
                                      decoration: TextDecoration.lineThrough,
                                      color: Colors.grey,
                                    ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '-${offer.promotion!.toInt()}%',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        Text(
                          Formatters.formatPrice(offer.finalPrice),
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 16),

                        // Condition & Status
                        Row(
                          children: [
                            _buildInfoChip(
                              context,
                              Icons.info_outline,
                              offer.condition.displayName,
                            ),
                            const SizedBox(width: 8),
                            _buildInfoChip(
                              context,
                              Icons.circle,
                              _getStatusLabel(offer.status),
                              color: _getStatusColor(offer.status),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Description
                        Text(
                          'Descrição',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          offer.description,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 24),

                        // Specifications
                        if (offer.specifications.isNotEmpty) ...[
                          Text(
                            'Especificações',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          ...offer.specifications.map(
                            (spec) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      '${spec.key}:',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Expanded(flex: 3, child: Text(spec.value)),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],

                        // Seller Info
                        Text(
                          'Vendedor',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        FutureBuilder<UserModel?>(
                          future: _sellerFuture,
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Card(
                                child: ListTile(
                                  leading: CircularProgressIndicator(),
                                  title: Text('Carregando vendedor...'),
                                ),
                              );
                            }
                            if (snapshot.hasError) {
                              return Card(
                                child: ListTile(
                                  leading: const Icon(
                                    Icons.error_outline,
                                    color: Colors.red,
                                  ),
                                  title: const Text(
                                    'Erro ao carregar vendedor',
                                  ),
                                  subtitle: Text(snapshot.error.toString()),
                                ),
                              );
                            }
                            if (!snapshot.hasData || snapshot.data == null) {
                              return const Card(
                                child: ListTile(
                                  leading: Icon(Icons.person_off),
                                  title: Text('Vendedor não encontrado'),
                                ),
                              );
                            }

                            final seller = snapshot.data!;
                            return Card(
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Theme.of(
                                    context,
                                  ).colorScheme.primaryContainer,
                                  child: Text(
                                    (seller.displayName.isNotEmpty
                                            ? seller.displayName[0]
                                            : '?')
                                        .toUpperCase(),
                                    style: TextStyle(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onPrimaryContainer,
                                    ),
                                  ),
                                ),
                                title: Text(seller.displayName),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (seller.phone != null &&
                                        seller.phone!.isNotEmpty)
                                      Text('Telefone: ${seller.phone}'),
                                    Text('Localização: ${seller.location}'),
                                    Text(
                                      'Criado em ${Formatters.formatDate(offer.createdAt)}',
                                    ),
                                  ],
                                ),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () {
                                  context.push('/users/${offer.sellerId}');
                                },
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ]),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          return Consumer<OffersProvider>(
            builder: (context, offersProvider, child) {
              final offer = offersProvider.offers.firstWhere(
                (o) => o.id == widget.offerId,
                orElse: () => throw Exception('Oferta não encontrada'),
              );

              final isOwnOffer = authProvider.user?.id == offer.sellerId;

              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: isOwnOffer
                    ? ElevatedButton(
                        onPressed: () {
                          context.push('/offers/${offer.id}/edit');
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text('Editar Oferta'),
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _onAddToWishlist(offer.id),
                              icon: const Icon(Icons.favorite_border),
                              label: const Text('Wishlist'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _isCreatingChat
                                  ? null
                                  : () => _onStartConversation(
                                      sellerId: offer.sellerId,
                                    ),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                              ),
                              icon: const Icon(Icons.chat_bubble_outline),
                              label: const Text('Conversar'),
                            ),
                          ),
                        ],
                      ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _onStartConversation({required String sellerId}) async {
    final auth = context.read<AuthProvider>();
    if (auth.user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Faça login para conversar.')),
      );
      return;
    }

    setState(() => _isCreatingChat = true);

    try {
      final chatRepository = context.read<ChatRepository>();
      final socketClient = context.read<ChatSocketClient>();

      if (!socketClient.isConnected) {
        await socketClient.connect();
      }

      final chat = await chatRepository.findOrCreateDirectChat([
        auth.user!.id,
        sellerId,
      ]);

      if (!mounted) return;
      context.push('/chats/${chat.id}');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Erro ao iniciar conversa: $e')));
    } finally {
      if (mounted) {
        setState(() => _isCreatingChat = false);
      }
    }
  }

  Future<void> _onAddToWishlist(String offerId) async {
    final auth = context.read<AuthProvider>();
    if (auth.user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Faça login para salvar na wishlist.')),
      );
      return;
    }

    final wishlistsProvider = context.read<WishlistsProvider>();
    await wishlistsProvider.fetchMyWishlists(auth.user!.id);

    final isFavorite = wishlistsProvider.isWishlisted(offerId);

    final success = isFavorite
        ? await wishlistsProvider.removeOfferFromWishlist(
            userId: auth.user!.id,
            offerId: offerId,
          )
        : await wishlistsProvider.addOfferToWishlist(
            userId: auth.user!.id,
            offerId: offerId,
          );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? (isFavorite
                    ? 'Oferta removida dos favoritos.'
                    : 'Oferta adicionada aos favoritos.')
              : 'Erro ao atualizar favoritos.',
        ),
      ),
    );
  }

  Widget _buildInfoChip(
    BuildContext context,
    IconData icon,
    String label, {
    Color? color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: (color ?? Theme.of(context).colorScheme.primaryContainer)
            .withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: color ?? Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color ?? Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(OfferStatus status) {
    switch (status) {
      case OfferStatus.ACTIVE:
        return Colors.green;
      case OfferStatus.INACTIVE:
        return Colors.grey;
      case OfferStatus.SOLD:
        return Colors.blue;
      case OfferStatus.PENDING:
        return Colors.orange;
      case OfferStatus.CANCELED:
        return Colors.red;
      case OfferStatus.SOLD_OUT:
        return Colors.purple;
    }
  }

  String _getStatusLabel(OfferStatus status) {
    switch (status) {
      case OfferStatus.ACTIVE:
        return 'Ativo';
      case OfferStatus.INACTIVE:
        return 'Inativo';
      case OfferStatus.SOLD:
        return 'Vendido';
      case OfferStatus.PENDING:
        return 'Pendente';
      case OfferStatus.CANCELED:
        return 'Cancelado';
      case OfferStatus.SOLD_OUT:
        return 'Esgotado';
    }
  }
}
