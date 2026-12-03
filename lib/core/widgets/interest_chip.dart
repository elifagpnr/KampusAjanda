import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// İlgi alanı / etiket çipi (ekran 4, 11). Seçiliyken lacivert ve ✓ işaretli,
/// böylece seçim renk görmeden de anlaşılır.
class InterestChip extends StatelessWidget {
  const InterestChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: true,
      checkmarkColor: Colors.white,
      selectedColor: AppColors.navy,
      backgroundColor: AppColors.card,
      labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: selected ? Colors.white : AppColors.navy,
          ),
      side: BorderSide(color: selected ? AppColors.navy : AppColors.border),
      shape: const StadiumBorder(),
      materialTapTargetSize: MaterialTapTargetSize.padded, // 48 px dokunma alanı
    );
  }
}
