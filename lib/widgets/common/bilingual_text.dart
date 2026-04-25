import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/colors.dart';
import '../../providers/locale_provider.dart';

/// Shows English + Tamil text in a single widget
class BilingualText extends StatelessWidget {
  final String en;
  final String ta;
  final TextStyle? style;
  final TextStyle? taStyle;
  final bool showBoth;
  final TextAlign textAlign;

  const BilingualText({
    super.key,
    required this.en,
    required this.ta,
    this.style,
    this.taStyle,
    this.showBoth = false,
    this.textAlign = TextAlign.start,
  });

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    if (showBoth) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(en, style: style, textAlign: textAlign),
          Text(ta, style: (taStyle ?? style)?.copyWith(
            fontSize: ((taStyle ?? style)?.fontSize ?? 14) - 2,
            color: AppColors.textMuted,
          ), textAlign: textAlign),
        ],
      );
    }
    return Text(loc.t(en, ta), style: style, textAlign: textAlign);
  }
}
