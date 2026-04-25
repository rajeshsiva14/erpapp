import 'package:flutter/material.dart';
import '../../config/colors.dart';

/// Standalone search bar widget matching the architecture spec
class AppSearchBar extends StatelessWidget {
  final String hintText;
  final String hintTextTa;
  final ValueChanged<String> onChanged;
  final VoidCallback? onFilter;
  final bool hasActiveFilter;

  const AppSearchBar({
    super.key,
    required this.hintText,
    required this.hintTextTa,
    required this.onChanged,
    this.onFilter,
    this.hasActiveFilter = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            onChanged: onChanged,
            decoration: InputDecoration(
              hintText: '$hintText / $hintTextTa',
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.cardBorder)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.cardBorder)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
              filled: true, fillColor: AppColors.surface,
            ),
          ),
        ),
        if (onFilter != null) ...[
          const SizedBox(width: 10),
          GestureDetector(
            onTap: onFilter,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: hasActiveFilter ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: hasActiveFilter ? AppColors.primary : AppColors.cardBorder),
              ),
              child: Icon(Icons.filter_list_rounded, size: 20,
                  color: hasActiveFilter ? Colors.white : AppColors.grey600),
            ),
          ),
        ],
      ],
    );
  }
}
