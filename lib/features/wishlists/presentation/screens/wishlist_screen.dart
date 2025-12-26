import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/wishlists_provider.dart';

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final auth = context.read<AuthProvider>();
      if (auth.user != null) {
        await context.read<WishlistsProvider>().fetchMyWishlists(auth.user!.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favoritos')),
      body: Consumer2<AuthProvider, WishlistsProvider>(
        builder: (context, auth, wishlists, _) {
          if (auth.user == null) {
            return const Center(
              child: Text('Faça login para ver seus favoritos.'),
            );
          }

          final entries = wishlists.wishlists;

          if (wishlists.state == WishlistsState.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (entries.isEmpty) {
            return const Center(child: Text('Nenhum item nos favoritos.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: entries.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (context, index) {
              final item = entries[index];
              return ListTile(
                leading: const Icon(Icons.favorite, color: Colors.red),
                title: Text(item.offer?.title ?? 'Oferta ${item.offerId}'),
                subtitle: Text(
                  'Adicionado em ${item.createdAt.toLocal().toString()}',
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    await wishlists.removeOfferFromWishlist(
                      userId: auth.user!.id,
                      offerId: item.offerId,
                    );
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Item removido.')),
                    );
                  },
                ),
                onTap: () {
                  context.push('/offers/${item.offerId}');
                },
              );
            },
          );
        },
      ),
    );
  }
}
