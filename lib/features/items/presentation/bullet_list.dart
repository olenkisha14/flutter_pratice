import 'package:flutter/material.dart';

/// Componente genérico para renderizar una lista de textos con viñetas.
/// Útil para ingredientes, características, participantes, etc.
/// Si `items` viene vacío, no ocupa espacio en pantalla.
class BulletList extends StatelessWidget {
  final String title; // ⚠️ CAMBIA en cada uso (p. ej. "Ingredientes").
  final List<String> items;

  const new({super.key, required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(
          title,
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        for (final text in items)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 💡 Lista NUMERADA: reemplaza '–  ' por '${items.indexOf(text) + 1}. '.
              Text('–  ', style: textTheme.bodyLarge),
              Expanded(child: Text(text, style: textTheme.bodyLarge)),
            ],
          ),
      ],
    );
  }
}
