import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/colors.dart';
import '../../config/strings.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locale_provider.dart';

class AppDrawer extends StatelessWidget {
  final String currentRoute;
  const AppDrawer({super.key, required this.currentRoute});

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final auth = context.watch<AuthProvider>(); // watch so role updates refresh the drawer
    final user = auth.currentUser;

    return Drawer(
      child: Column(
        children: [
          // ── Header ──────────────────────────────────────────────────
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: AppColors.gradientBlack,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 20,
              left: 20,
              right: 20,
              bottom: 24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))
                    ]
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset('assets/images/logo.png', fit: BoxFit.contain, errorBuilder: (_, __, ___) => const Icon(Icons.factory_rounded, color: AppColors.primary)),
                  )
                ),
                const SizedBox(height: 12),
                Text(
                  loc.t(AppStrings.appName, AppStrings.appNameTa),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    fontFamilyFallback: ['Noto Sans Tamil', 'sans-serif'],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user?.name ?? 'User',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 13,
                    fontFamilyFallback: const ['Noto Sans Tamil', 'sans-serif'],
                  ),
                ),
                const SizedBox(height: 2),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    (user?.role ?? 'worker').toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.accentLight,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Language toggle ──────────────────────────────────────────
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.grey100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.language_rounded,
                    size: 18, color: AppColors.grey600),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'EN | தமிழ்',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: AppColors.textPrimary,
                        ),
                  ),
                ),
                Switch.adaptive(
                  value: loc.isTamil,
                  onChanged: (_) => loc.toggle(),
                  activeColor: AppColors.primary,
                ),
              ],
            ),
          ),

          const Divider(height: 8),

          // ── Menu Items ───────────────────────────────────────────────
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              children: [
                _buildItem(context, loc, auth, Icons.dashboard_rounded,
                    AppStrings.dashboard, AppStrings.dashboardTa, '/dashboard'),
                
                _buildSpacer(loc.t('ORDERS', 'ஆர்டர்')),
                _buildItem(context, loc, auth, Icons.assignment_rounded,
                    AppStrings.orders, AppStrings.ordersTa, '/orders'),
                _buildItem(context, loc, auth, Icons.people_alt_rounded,
                    AppStrings.buyers, AppStrings.buyersTa, '/buyers'),
                
                _buildSpacer(loc.t('PRODUCTION', 'உற்பத்தி')),
                _buildItem(context, loc, auth, Icons.inventory_2_rounded,
                    AppStrings.stock, AppStrings.stockTa, '/stock'),
                _buildItem(context, loc, auth, Icons.view_quilt_rounded,
                    'Cut Panels', 'துணி துண்டுகள்', '/stock/panels'),
                _buildItem(context, loc, auth, Icons.content_cut_rounded,
                    AppStrings.cutting, AppStrings.cuttingTa, '/cutting'),
                _buildItem(context, loc, auth, Icons.design_services_rounded,
                    AppStrings.planning, AppStrings.planningTa, '/planning'),
                _buildItem(context, loc, auth, Icons.card_travel_rounded,
                    AppStrings.bundles, AppStrings.bundlesTa, '/bundles'),
                _buildItem(
                    context,
                    loc,
                    auth,
                    Icons.precision_manufacturing_rounded,
                    AppStrings.stitching,
                    AppStrings.stitchingTa,
                    '/stitching'),
                _buildItem(
                    context,
                    loc,
                    auth,
                    Icons.bar_chart_rounded,
                    loc.t('Daily Production', 'தினசரி உற்பத்தி'),
                    '',
                    '/production'),
                
                _buildSpacer(loc.t('QUALITY', 'தரம்')),
                _buildItem(context, loc, auth, Icons.verified_rounded,
                    AppStrings.qualityCheck, AppStrings.qualityCheckTa, '/qc'),
                _buildItem(context, loc, auth, Icons.inventory_rounded,
                    AppStrings.packing, AppStrings.packingTa, '/packing'),
                _buildItem(context, loc, auth, Icons.local_shipping_rounded,
                    AppStrings.dispatch, AppStrings.dispatchTa, '/dispatch'),
                
                _buildSpacer(loc.t('HR & FINANCE', 'HR & நிதி')),
                _buildItem(context, loc, auth, Icons.badge_rounded,
                    AppStrings.workers, AppStrings.workersTa, '/workers'),
                _buildItem(context, loc, auth, Icons.payments_rounded,
                    AppStrings.salary, AppStrings.salaryTa, '/salary'),
                _buildItem(context, loc, auth, Icons.receipt_long_rounded,
                    'Billing', 'பில்லிங் / விலைப்பட்டியல்', '/billing'),
                _buildItem(context, loc, auth, Icons.receipt_long_rounded,
                    AppStrings.expenses, AppStrings.expensesTa, '/expenses'),
                _buildItem(context, loc, auth, Icons.bar_chart_rounded,
                    AppStrings.reports, AppStrings.reportsTa, '/reports'),
                _buildItem(context, loc, auth, Icons.summarize_rounded,
                    'Weekly Salary Report', 'வாராந்திர சம்பள அறிக்கை', '/salary/weekly'),
                
                _buildSpacer(loc.t('SYSTEM', 'அமைப்பு')),
                _buildItem(context, loc, auth, Icons.settings_rounded,
                    AppStrings.settings, AppStrings.settingsTa, '/settings'),
                
                // Admin-only panel
                if (auth.isAdmin)
                   _buildItem(
                    context,
                    loc,
                    auth,
                    Icons.admin_panel_settings_rounded,
                    loc.t('Admin Panel', 'நிர்வாக பலகை'),
                    '',
                    '/admin',
                    badgeColor: AppColors.accent,
                    bypass: true,
                  ),
              ],
            ),
          ),

          // ── Logout ───────────────────────────────────────────────────
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.logout_rounded,
                color: AppColors.statusError, size: 22),
            title: Text(
              loc.t(AppStrings.logout, AppStrings.logoutTa),
              style: const TextStyle(
                color: AppColors.statusError,
                fontWeight: FontWeight.w600,
                fontFamilyFallback: ['Noto Sans Tamil', 'sans-serif'],
              ),
            ),
            onTap: () async {
              await auth.logout();
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildItem(
    BuildContext context,
    LocaleProvider loc,
    AuthProvider auth,
    IconData icon,
    String en,
    String ta,
    String route, {
    Color? badgeColor,
    bool bypass = false,
  }) {
    // Permission Guard
    final user = auth.currentUser;
    final isAllowed = bypass || auth.isAdmin || (user?.permittedPages.contains(route) ?? false);
    
    if (!isAllowed) return const SizedBox.shrink();

    final isActive = currentRoute == route;
    final label = ta.isEmpty ? en : loc.t(en, ta);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 1),
      decoration: BoxDecoration(
        color: isActive ? AppColors.primary.withOpacity(0.08) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        dense: true,
        leading: Icon(icon,
            size: 20,
            color: isActive ? AppColors.primary : AppColors.grey500),
        title: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  color: isActive ? AppColors.primary : AppColors.textPrimary,
                  fontFamilyFallback: const ['Noto Sans Tamil', 'sans-serif'],
                ),
              ),
            ),
            if (badgeColor != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'ADMIN',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: badgeColor,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
          ],
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        onTap: () {
          Navigator.pop(context);
          if (currentRoute != route) {
            Navigator.pushReplacementNamed(context, route);
          }
        },
      ),
    );
  }

  Widget _buildSpacer(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 12, top: 12, bottom: 4),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: AppColors.textMuted,
          letterSpacing: 1,
          fontFamilyFallback: ['Noto Sans Tamil', 'sans-serif'],
        ),
      ),
    );
  }
}
