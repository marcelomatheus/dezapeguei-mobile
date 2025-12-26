import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/enums.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/offers_provider.dart';
import '../widgets/offer_card.dart';

class MyOffersScreen extends StatefulWidget {
  const MyOffersScreen({super.key});

  @override
  State<MyOffersScreen> createState() => _MyOffersScreenState();
}

class _MyOffersScreenState extends State<MyOffersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadMyOffers();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadMyOffers() async {
    final authProvider = context.read<AuthProvider>();
    if (authProvider.user != null) {
      await context.read<OffersProvider>().fetchOffers();
    }
  }

  Future<void> _refreshOffers() async {
    await _loadMyOffers();
  }

  void _showStatusMenu(
    BuildContext context,
    String offerId,
    OfferStatus currentStatus,
  ) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.check_circle, color: Colors.green),
            title: const Text('Ativar'),
            enabled: currentStatus != OfferStatus.ACTIVE,
            onTap: () {
              _updateOfferStatus(offerId, OfferStatus.ACTIVE);
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.pause_circle, color: Colors.grey),
            title: const Text('Desativar'),
            enabled: currentStatus != OfferStatus.INACTIVE,
            onTap: () {
              _updateOfferStatus(offerId, OfferStatus.INACTIVE);
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.sell, color: Colors.blue),
            title: const Text('Marcar como Vendido'),
            enabled: currentStatus != OfferStatus.SOLD,
            onTap: () {
              _updateOfferStatus(offerId, OfferStatus.SOLD);
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.cancel, color: Colors.red),
            title: const Text('Cancelar'),
            enabled: currentStatus != OfferStatus.CANCELED,
            onTap: () {
              _updateOfferStatus(offerId, OfferStatus.CANCELED);
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  Future<void> _updateOfferStatus(String offerId, OfferStatus newStatus) async {
    try {
      await context.read<OffersProvider>().updateOfferStatus(
        offerId,
        newStatus,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Status atualizado com sucesso')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Erro ao atualizar status: $e')));
    }
  }

  Future<void> _deleteOffer(String offerId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Exclusão'),
        content: const Text(
          'Tem certeza que deseja excluir esta oferta? Esta ação não pode ser desfeita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await context.read<OffersProvider>().deleteOffer(offerId);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Oferta excluída com sucesso')),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erro ao excluir oferta: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Minhas Ofertas'),

        bottom: TabBar(
          unselectedLabelColor: Theme.of(context).colorScheme.onPrimary,
          labelColor: Theme.of(context).colorScheme.onPrimary,
          indicatorColor: Theme.of(context).colorScheme.onPrimary,
          controller: _tabController,

          tabs: const [
            Tab(text: 'Ativas'),
            Tab(text: 'Inativas'),
            Tab(text: 'Vendidas'),
          ],
        ),
      ),
      body: Consumer2<AuthProvider, OffersProvider>(
        builder: (context, authProvider, offersProvider, child) {
          if (authProvider.user == null) {
            return const Center(child: Text('Você precisa estar logado'));
          }

          if (offersProvider.state == OffersState.loading &&
              offersProvider.offers.isEmpty) {
            return const LoadingWidget(message: 'Carregando suas ofertas...');
          }

          if (offersProvider.state == OffersState.error) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    offersProvider.errorMessage ?? 'Erro ao carregar ofertas',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _refreshOffers,
                    child: const Text('Tentar Novamente'),
                  ),
                ],
              ),
            );
          }

          final myOffers = offersProvider.offers
              .where((offer) => offer.sellerId == authProvider.user!.id)
              .toList();

          return TabBarView(
            controller: _tabController,

            children: [
              _buildOffersList(
                myOffers.where((o) => o.status == OfferStatus.ACTIVE).toList(),
                'Nenhuma oferta ativa',
              ),
              _buildOffersList(
                myOffers
                    .where((o) => o.status == OfferStatus.INACTIVE)
                    .toList(),
                'Nenhuma oferta inativa',
              ),
              _buildOffersList(
                myOffers.where((o) => o.status == OfferStatus.SOLD).toList(),
                'Nenhuma oferta vendida',
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.push('/offers/create');
        },
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        icon: const Icon(Icons.add),
        label: const Text('Desapegar'),
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 2),
    );
  }

  Widget _buildOffersList(List offers, String emptyMessage) {
    if (offers.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_bag_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(emptyMessage, style: Theme.of(context).textTheme.titleLarge),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshOffers,
      child: GridView.builder(
        padding: const EdgeInsets.all(8),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.65,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
        ),
        itemCount: offers.length,
        itemBuilder: (context, index) {
          final offer = offers[index];
          return Stack(
            children: [
              OfferCard(offer: offer),
              Positioned(
                top: 8,
                right: 8,
                child: PopupMenuButton(
                  icon: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.more_vert, size: 20),
                  ),
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit),
                          SizedBox(width: 8),
                          Text('Editar'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'status',
                      child: Row(
                        children: [
                          Icon(Icons.swap_horiz),
                          SizedBox(width: 8),
                          Text('Alterar Status'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Excluir', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                  onSelected: (value) {
                    switch (value) {
                      case 'edit':
                        context.push('/offers/${offer.id}/edit');
                        break;
                      case 'status':
                        _showStatusMenu(context, offer.id, offer.status);
                        break;
                      case 'delete':
                        _deleteOffer(offer.id);
                        break;
                    }
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
