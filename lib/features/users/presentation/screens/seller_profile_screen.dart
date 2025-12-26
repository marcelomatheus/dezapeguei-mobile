import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../../shared/models/user_model.dart';
import '../../data/repositories/users_repository.dart';

class SellerProfileScreen extends StatefulWidget {
  final String userId;

  const SellerProfileScreen({super.key, required this.userId});

  @override
  State<SellerProfileScreen> createState() => _SellerProfileScreenState();
}

class _SellerProfileScreenState extends State<SellerProfileScreen> {
  late Future<UserModel> _future;

  @override
  void initState() {
    super.initState();
    _future = context.read<UsersRepository>().getUserById(widget.userId);
  }

  @override
  Widget build(BuildContext context) {
    final isSelf = context.read<AuthProvider>().user?.id == widget.userId;

    return Scaffold(
      appBar: AppBar(title: Text(isSelf ? 'Seu perfil' : 'Perfil do vendedor')),
      body: FutureBuilder<UserModel>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erro: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: Text('Vendedor não encontrado.'));
          }

          final user = snapshot.data!;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: Theme.of(
                        context,
                      ).colorScheme.primaryContainer,
                      child: Text(
                        (user.displayName.isNotEmpty
                                ? user.displayName[0]
                                : '?')
                            .toUpperCase(),
                        style: TextStyle(
                          color: Theme.of(
                            context,
                          ).colorScheme.onPrimaryContainer,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.displayName,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(user.email),
                          if (user.phone != null && user.phone!.isNotEmpty)
                            Text('Telefone: ${user.phone}'),
                          Text('Localização: ${user.location}'),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _statChip('Avaliação', user.rating.toStringAsFixed(1)),
                    _statChip('Vendas', user.salesCount.toString()),
                    _statChip('Compras', user.purchasesCount.toString()),
                    _statChip('Plano', user.plan.name.toUpperCase()),
                  ],
                ),
                const SizedBox(height: 24),
                if (user.bio != null && user.bio!.isNotEmpty) ...[
                  Text(
                    'Sobre',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(user.bio!),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _statChip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
