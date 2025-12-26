import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/enums.dart';
import '../../../categories/presentation/providers/category_provider.dart';
import '../providers/offers_provider.dart';

class OfferFilterBottomSheet extends StatefulWidget {
  const OfferFilterBottomSheet({super.key});

  @override
  State<OfferFilterBottomSheet> createState() => _OfferFilterBottomSheetState();
}

class _OfferFilterBottomSheetState extends State<OfferFilterBottomSheet> {
  OfferStatus? _selectedStatus;
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    final provider = context.read<OffersProvider>();
    _selectedStatus = provider.statusFilter;
    _selectedCategory = provider.categoryFilter;
  }

  void _applyFilters() {
    context.read<OffersProvider>().applyFilters(
      status: _selectedStatus,
      categoryId: _selectedCategory,
    );
    Navigator.pop(context);
  }

  void _clearFilters() {
    setState(() {
      _selectedStatus = null;
      _selectedCategory = null;
    });
    context.read<OffersProvider>().clearFilters();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Filtros',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: _clearFilters,
                    child: const Text('Limpar Tudo'),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Status',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: OfferStatus.values.map((status) {
                          return FilterChip(
                            label: Text(
                              _getStatusLabel(status),
                              selectionColor: Theme.of(
                                context,
                              ).colorScheme.primary,
                            ),
                            selected: _selectedStatus == status,
                            onSelected: (selected) {
                              setState(() {
                                _selectedStatus = selected ? status : null;
                              });
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 24),

                      Text(
                        'Categoria',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Consumer<CategoryProvider>(
                        builder: (context, categoryProvider, child) {
                          if (categoryProvider.isLoading) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }

                          return Wrap(
                            spacing: 8,
                            children: categoryProvider.categories.map((
                              category,
                            ) {
                              return FilterChip(
                                label: Text(category.name),
                                selected: _selectedCategory == category.id,
                                onSelected: (selected) {
                                  setState(() {
                                    _selectedCategory = selected
                                        ? category.id
                                        : null;
                                  });
                                },
                              );
                            }).toList(),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _applyFilters,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Aplicar Filtros'),
                ),
              ),
            ],
          ),
        );
      },
    );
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
