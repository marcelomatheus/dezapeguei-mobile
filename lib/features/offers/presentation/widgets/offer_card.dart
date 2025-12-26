import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/enums.dart';
import '../../../../shared/utils/formatters.dart';
import '../../domain/models/offer_model.dart';

class OfferCard extends StatelessWidget {
  final OfferModel offer;
  final bool isFavorite;

  const OfferCard({super.key, required this.offer, this.isFavorite = false});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          context.push('/offers/${offer.id}');
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Stack(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: offer.imageUrl.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: offer.imageUrl.first,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: Colors.grey[300],
                              child: const Center(
                                child: CircularProgressIndicator(),
                              ),
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: Colors.grey[300],
                              child: const Icon(
                                Icons.error,
                                color: Colors.grey,
                              ),
                            ),
                          )
                        : Container(
                            color: Colors.grey[300],
                            child: const Icon(
                              Icons.image_not_supported,
                              size: 48,
                              color: Colors.grey,
                            ),
                          ),
                  ),
                  if (offer.hasPromotion)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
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
                    ),
                  if (isFavorite)
                    const Positioned(
                      top: 8,
                      left: 8,
                      child: Icon(Icons.favorite, color: Colors.red, size: 24),
                    ),
                  if (offer.status != OfferStatus.ACTIVE)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusColor(offer.status),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _getStatusLabel(offer.status),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      offer.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      offer.condition.displayName,
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 4),
                    if (offer.hasPromotion) ...[
                      Text(
                        Formatters.formatPrice(offer.price),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          decoration: TextDecoration.lineThrough,
                          color: Colors.grey,
                        ),
                      ),
                      Text(
                        Formatters.formatPrice(offer.finalPrice),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ] else
                      Text(
                        Formatters.formatPrice(offer.price),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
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
        return 'ATIVO';
      case OfferStatus.INACTIVE:
        return 'INATIVO';
      case OfferStatus.SOLD:
        return 'VENDIDO';
      case OfferStatus.PENDING:
        return 'PENDENTE';
      case OfferStatus.CANCELED:
        return 'CANCELADO';
      case OfferStatus.SOLD_OUT:
        return 'ESGOTADO';
    }
  }
}
