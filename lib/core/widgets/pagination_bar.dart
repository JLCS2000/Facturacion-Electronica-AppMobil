import 'package:flutter/material.dart';

class PaginationBar extends StatelessWidget {
  const PaginationBar({
    required this.page,
    required this.totalPages,
    required this.onPrevious,
    required this.onNext,
    super.key,
  });

  final int page;
  final int totalPages;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: onPrevious,
          tooltip: 'Página anterior',
          icon: const Icon(Icons.chevron_left),
        ),
        Text(
          'Página $page de $totalPages',
          style: Theme.of(context).textTheme.labelLarge,
        ),
        IconButton(
          onPressed: onNext,
          tooltip: 'Página siguiente',
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    ),
  );
}
