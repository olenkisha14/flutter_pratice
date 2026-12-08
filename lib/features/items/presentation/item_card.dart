import 'package:flutter/material.dart';
import 'package:flutter_practice/features/items/domain/item.dart';

/// Tarjeta reutilizable para mostrar un ítem en Home, Búsqueda y Favoritos.
/// ⚠️ CAMBIA: ajusta los campos mostrados según lo que pida el enunciado para la lista.
class ItemCard extends StatelessWidget {
  final Item item;
  final VoidCallback onTap;

  /// Widget opcional alineado a la derecha (por ejemplo acciones de favorito o eliminar).
  final Widget? trailing;

  const new({
    super.key,
    required this.item,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  item.image,
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 80,
                    height: 80,
                    color: colorScheme.surfaceContainerHighest,
                    child: const Icon(Icons.image_not_supported_outlined),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      item.title,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (item.subtitle.isNotEmpty)
                      Text(
                        item.subtitle,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    Row(
                      spacing: 8,
                      children: [
                        Text(
                          'S/ ${item.price.toStringAsFixed(2)}',
                          style: textTheme.titleSmall?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (item.rating > 0)
                          Row(
                            spacing: 2,
                            children: [
                              Icon(
                                Icons.star_rounded,
                                size: 16,
                                color: colorScheme.tertiary,
                              ),
                              Text(
                                item.rating.toStringAsFixed(1),
                                style: textTheme.labelMedium,
                              ),
                            ],
                          ),
                      ],
                    ),
                    // Muestra una etiqueta visual por cada tag cuando la lista no está vacía.
                    if (item.tags.isNotEmpty)
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: [for (final tag in item.tags) _BadgeTag(tag)],
                      ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}

/// Etiqueta ligera usada dentro de listas para no sobrecargar la tarjeta con Chips completos.
class _BadgeTag extends StatelessWidget {
  final String text;

  const _BadgeTag(this.text);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: colorScheme.onSecondaryContainer,
        ),
      ),
    );
  }
}
