import 'package:flutter/material.dart';


class BulletList extends StatelessWidget {
  final String title; 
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
              Text('–  ', style: textTheme.bodyLarge),
              Expanded(child: Text(text, style: textTheme.bodyLarge)),
            ],
          ),
      ],
    );
  }
}