import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../calculators/domain/entities/calculator.dart';
import 'favorites_provider.dart';

class FavoriteButton extends ConsumerWidget {
  const FavoriteButton({
    required this.id,
    required this.name,
    this.color,
    super.key,
  });

  final CalculatorId id;
  final String name;
  final Color? color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFavorite = ref.watch(
      favoritesProvider.select((favorites) => favorites.contains(id)),
    );
    return IconButton(
      color: color,
      isSelected: isFavorite,
      icon: const Icon(Icons.star_outline_rounded),
      selectedIcon: Icon(Icons.star_rounded, color: color),
      tooltip: isFavorite
          ? 'Remove $name from favourites'
          : 'Add $name to favourites',
      onPressed: () => ref.read(favoritesProvider.notifier).toggle(id),
    );
  }
}
