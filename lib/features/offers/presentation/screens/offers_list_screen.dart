import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../providers/offers_provider.dart';
import '../widgets/offer_card.dart';
import '../widgets/offer_filter_bottom_sheet.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../wishlists/presentation/providers/wishlists_provider.dart';

class OffersListScreen extends StatefulWidget {
  const OffersListScreen({super.key});

  @override
  State<OffersListScreen> createState() => _OffersListScreenState();
}

class _OffersListScreenState extends State<OffersListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => const OfferFilterBottomSheet(),
    );
  }

  Future<void> _refreshOffers() async {
    await context.read<OffersProvider>().fetchOffers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ofertas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterSheet,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar por título ou palavras-chave...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          context.read<OffersProvider>().applyFilters(
                            search: '',
                          );
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              onChanged: (value) {
                context.read<OffersProvider>().applyFilters(search: value);
              },
            ),
          ),
        ),
      ),
      body: Consumer<OffersProvider>(
        builder: (context, provider, child) {
          if (provider.state == OffersState.loading &&
              provider.offers.isEmpty) {
            return const LoadingWidget(message: 'Carregando ofertas...');
          }

          if (provider.state == OffersState.error) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    provider.errorMessage ?? 'Erro ao carregar ofertas',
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

          final offers = provider.filteredOffers;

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
                  Text(
                    'Nenhuma oferta encontrada',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tente ajustar os filtros ou crie uma nova oferta',
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return Consumer<WishlistsProvider>(
            builder: (context, wishlistsProvider, _) {
              return RefreshIndicator(
                onRefresh: () async {
                  await _refreshOffers();
                  final auth = context.read<AuthProvider>();
                  if (auth.user != null) {
                    await wishlistsProvider.fetchMyWishlists(auth.user!.id);
                  }
                },
                child: GridView.builder(
                  padding: const EdgeInsets.all(8),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.7,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: offers.length,
                  itemBuilder: (context, index) {
                    final offer = offers[index];
                    final isFavorite = wishlistsProvider.isWishlisted(offer.id);
                    return OfferCard(offer: offer, isFavorite: isFavorite);
                  },
                ),
              );
            },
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
      bottomNavigationBar: const AppBottomNav(currentIndex: 0),
    );
  }
}
