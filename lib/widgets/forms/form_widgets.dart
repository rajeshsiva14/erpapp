import 'package:flutter/material.dart';
import '../../config/colors.dart';
import '../../config/constants.dart';

/// Compact search + filter bar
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
              filled: true,
              fillColor: AppColors.surface,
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

/// Size breakdown grid input
class SizeBreakdownInput extends StatelessWidget {
  final Map<String, TextEditingController> controllers;
  const SizeBreakdownInput({super.key, required this.controllers});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: AppConstants.sizes.map((size) => SizedBox(
        width: 68,
        child: TextField(
          controller: controllers[size],
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          decoration: InputDecoration(
            labelText: size,
            contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      )).toList(),
    );
  }
}

/// Process selector dropdown with bilingual labels
class ProcessSelector extends StatelessWidget {
  final String? value;
  final ValueChanged<String?> onChanged;
  final String labelText;

  const ProcessSelector({
    super.key,
    required this.value,
    required this.onChanged,
    this.labelText = 'Process / செயல்முறை',
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(labelText: labelText, prefixIcon: const Icon(Icons.precision_manufacturing_outlined, size: 20)),
      items: AppConstants.stitchingProcesses.map((p) => DropdownMenuItem(
        value: p,
        child: Text('${AppConstants.stitchingProcessNames[p]} / ${AppConstants.stitchingProcessNamesTamil[p]}',
            style: const TextStyle(fontSize: 13)),
      )).toList(),
      onChanged: onChanged,
    );
  }
}
