import 'package:flutter/material.dart';
import '../../config/colors.dart';

/// Tamil-compatible text style helper
TextStyle _tStyle(TextStyle base) =>
    base.copyWith(fontFamilyFallback: const ['Noto Sans Tamil', 'sans-serif']);

class StatusBadge extends StatelessWidget {
  final String status;
  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, _, color, bg) = _getStyle(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            margin: const EdgeInsets.only(right: 5),
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          Text(
            label,
            style: _tStyle(TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
              letterSpacing: 0.3,
            )),
          ),
        ],
      ),
    );
  }

  static (String, String, Color, Color) _getStyle(String status) {
    return switch (status) {
      'planned' => (
          'Planned',
          'திட்டமிட்டது',
          AppColors.statusPlanned,
          AppColors.statusPlannedBg
        ),
      'in_production' => (
          'In Production',
          'உற்பத்தியில்',
          AppColors.statusProduction,
          AppColors.statusProductionBg
        ),
      'completed' => (
          'Completed',
          'முடிந்தது',
          AppColors.statusCompleted,
          AppColors.statusCompletedBg
        ),
      'dispatched' => (
          'Dispatched',
          'அனுப்பியது',
          AppColors.statusDispatched,
          AppColors.statusDispatchedBg
        ),
      'inline' => (
          'Inline QC',
          'நடுவழி QC',
          AppColors.statusProduction,
          AppColors.statusProductionBg
        ),
      'final' => (
          'Final QC',
          'இறுதி QC',
          AppColors.statusCompleted,
          AppColors.statusCompletedBg
        ),
      _ => (status, status, AppColors.grey500, AppColors.grey100),
    };
  }
}

class StatTile extends StatelessWidget {
  final String label;
  final String labelTa;
  final String value;
  final IconData icon;
  final List<Color> gradient;
  final String? subtitle;

  const StatTile({
    super.key,
    required this.label,
    required this.labelTa,
    required this.value,
    required this.icon,
    this.gradient = AppColors.gradientBlack,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: gradient.last.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: Colors.white70, size: 22),
              Text(
                value,
                style: _tStyle(const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                )),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: _tStyle(const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.white70,
            )),
          ),
          Text(
            labelTa,
            style: _tStyle(const TextStyle(fontSize: 10, color: Colors.white54)),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: _tStyle(
                  const TextStyle(fontSize: 11, color: Colors.white60)),
            ),
          ],
        ],
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String titleTa;
  final Widget? trailing;

  const SectionHeader({
    super.key,
    required this.title,
    required this.titleTa,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 18,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: _tStyle(
                    Theme.of(context).textTheme.titleLarge ??
                        const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                  ),
                ),
                Text(
                  titleTa,
                  style: _tStyle(
                    Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textMuted,
                            ) ??
                        const TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final String message;
  final String messageTa;
  final IconData icon;
  final VoidCallback? onAction;
  final String? actionLabel;

  const EmptyState({
    super.key,
    required this.message,
    required this.messageTa,
    this.icon = Icons.inbox_outlined,
    this.onAction,
    this.actionLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                  color: AppColors.grey100, shape: BoxShape.circle),
              child: Icon(icon, size: 48, color: AppColors.grey400),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: _tStyle(
                Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ) ??
                    const TextStyle(
                        fontSize: 14, color: AppColors.textSecondary),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              messageTa,
              style: _tStyle(
                  Theme.of(context).textTheme.bodySmall ??
                      const TextStyle(fontSize: 12)),
              textAlign: TextAlign.center,
            ),
            if (onAction != null) ...[
              const SizedBox(height: 20),
              ElevatedButton(
                  onPressed: onAction,
                  child: Text(actionLabel ?? 'Add')),
            ],
          ],
        ),
      ),
    );
  }
}

class DeleteConfirmDialog {
  static Future<bool> show(BuildContext context, {String title = 'Delete Item?', String titleTa = 'உருப்படியை நீக்கவா?'}) async {
    return await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        content: Text(titleTa, style: const TextStyle(fontSize: 14)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('Delete'),
          ),
        ],
      ),
    ) ?? false;
  }
}
