import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/colors.dart';
import '../../providers/locale_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/app_drawer.dart';
import '../../widgets/common/app_card.dart';
import '../../widgets/common/ui_components.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.t('Settings', 'அமைப்புகள்'),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
      ),
      drawer: const AppDrawer(currentRoute: '/settings'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          // User profile card
          GradientCard(
            gradient: AppColors.gradientBlack,
            child: Row(children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: Colors.white.withValues(alpha: 0.15),
                child: Text(
                  user?.name.isNotEmpty == true ? user!.name[0].toUpperCase() : 'A',
                  style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(user?.name ?? 'Admin', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
                Text(user?.email ?? '', style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12)),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.accentLight.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    (user?.role ?? 'admin').toUpperCase(),
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.accentLight, letterSpacing: 1),
                  ),
                ),
              ])),
            ]),
          ),

          const SizedBox(height: 16),
          
          // NEW: Sync Profile Button to fix issues where user doesn't show in list
          AppCard(
            child: ListTile(
              leading: Icon(auth.isSyncing ? Icons.sync_rounded : Icons.cloud_sync_rounded, 
                  color: auth.isSyncing ? AppColors.accent : AppColors.primary),
              title: Text(loc.t('Sync Account Data', 'சுயவிவரத்தை ஒத்திசை'), 
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
              subtitle: Text(loc.t('Ensure your profile is visible to Admin', 'உங்கள் சுயவிவரம் நிர்வாகிக்குத் தெரிவதை உறுதிசெய்யுங்கள்'),
                  style: const TextStyle(fontSize: 10)),
              trailing: auth.isSyncing 
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.arrow_forward_ios_rounded, size: 14),
              onTap: auth.isSyncing ? null : () async {
                final success = await auth.syncProfileWithFirestore();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(success 
                      ? loc.t('Profile synced successfully!', 'சுயவிவரம் வெற்றிகரமாக ஒத்திசைக்கப்பட்டது!')
                      : loc.t('Sync failed. Check connection.', 'ஒத்திசைவு தோல்வியடைந்தது.')),
                    backgroundColor: success ? AppColors.statusCompleted : AppColors.statusError,
                  ));
                }
              },
            ),
          ),

          const SizedBox(height: 24),

          // Language settings
          SectionHeader(title: 'Language', titleTa: 'மொழி'),
          AppCard(
            child: Row(children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: AppColors.grey100, borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.language_rounded, size: 22, color: AppColors.grey700),
              ),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Language / மொழி', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                Text(loc.isTamil ? 'தமிழ் (Tamil mode on)' : 'English (ஆங்கிலம்)',
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ])),
              Switch.adaptive(
                value: loc.isTamil,
                onChanged: (_) => loc.toggle(),
              ),
            ]),
          ),

          const SizedBox(height: 20),

          // App info
          SectionHeader(title: 'App Information', titleTa: 'பயன்பாட்டு தகவல்'),
          AppCard(
            child: Column(children: [
              _infoRow('App Name', 'Garments ERP / ஆடை ERP'),
              const Divider(height: 20),
              _infoRow('Version', '1.0.0'),
              const Divider(height: 20),
              _infoRow('Platform', 'Flutter (Android / iOS)'),
              const Divider(height: 20),
              _infoRow('Modules', '15+ ERP Modules'),
              const Divider(height: 20),
              _infoRow('Database', 'Firebase Firestore'),
            ]),
          ),

          const SizedBox(height: 20),

          // Logout button
          ElevatedButton.icon(
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(loc.t('Logout', 'வெளியேறு')),
                  content: Text(loc.t('Are you sure you want to logout?', 'வெளியேற விரும்புகிறீர்களா?')),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(loc.t('Cancel', 'ரத்து'))),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.statusError),
                      child: Text(loc.t('Logout', 'வெளியேறு')),
                    ),
                  ],
                ),
              );
              if (confirm == true && context.mounted) {
                auth.logout();
              }
            },
            icon: const Icon(Icons.logout_rounded),
            label: Text(loc.t('Logout', 'வெளியேறு')),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.statusError,
              minimumSize: const Size(double.infinity, 52),
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) => Row(children: [
    Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
    const Spacer(),
    Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
  ]);
}
