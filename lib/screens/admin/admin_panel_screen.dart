import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../config/colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locale_provider.dart';
import '../../widgets/common/app_card.dart';
import '../../widgets/common/app_drawer.dart';
import '../../widgets/common/ui_components.dart';
import 'process_rate_screen.dart';

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});
  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> with SingleTickerProviderStateMixin {
  late TabController _tabs;
  final _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final loc = context.watch<LocaleProvider>();

    if (!auth.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: Text(loc.t('Access Denied', 'அணுகல் மறுக்கப்பட்டது'))),
        body: Center(child: Text('Admin Access Only')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(loc.t('Admin Panel', 'நிர்வாக பலகை'), style: const TextStyle(fontWeight: FontWeight.w800)),
        bottom: TabBar(
          controller: _tabs,
          tabs: [
            Tab(icon: const Icon(Icons.people_rounded), text: loc.t('Users', 'பயனர்கள்')),
            Tab(icon: const Icon(Icons.bar_chart_rounded), text: loc.t('Overview', 'கண்ணோட்டம்')),
            Tab(icon: const Icon(Icons.settings_rounded), text: loc.t('Settings', 'அமைப்பு')),
          ],
        ),
      ),
      drawer: const AppDrawer(currentRoute: '/admin'),
      body: TabBarView(
        controller: _tabs,
        children: [
          _UsersTab(firestore: _firestore),
          _OverviewTab(firestore: _firestore),
          _AdminSettingsTab(),
        ],
      ),
    );
  }
}

class _UsersTab extends StatelessWidget {
  final FirebaseFirestore firestore;
  const _UsersTab({required this.firestore});

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final auth = context.watch<AuthProvider>();

    return StreamBuilder<QuerySnapshot>(
      stream: firestore.collection('users').snapshots(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        
        final docs = snap.data?.docs ?? [];

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _showAddUserDialog(context),
                      icon: const Icon(Icons.person_add_rounded),
                      label: Text(loc.t('Add New User', 'புதிய பயனர் சேர்')),
                      style: ElevatedButton.styleFrom(minimumSize: const Size(0, 48)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // EMERGENCY REPAIR BUTTON
                  IconButton.filledTonal(
                    color: AppColors.accent,
                    onPressed: () => _showDiagnosticOptions(context),
                    icon: const Icon(Icons.health_and_safety_rounded),
                    tooltip: 'Force Sync / Diagnostic',
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: docs.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (_, i) {
                  final data = docs[i].data() as Map<String, dynamic>;
                  return _UserCard(docId: docs[i].id, data: data, firestore: firestore);
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              color: AppColors.grey50,
              width: double.infinity,
              alignment: Alignment.center,
              child: Text('${docs.length} Users in Database', style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
            ),
          ],
        );
      },
    );
  }

  void _showAddUserDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddUserSheet(firestore: firestore),
    );
  }

  void _showDiagnosticOptions(BuildContext context) {
    final auth = context.read<AuthProvider>();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Diagnostic: Missing User Fix'),
        content: const Text('Click "Force Sync Rajesh" to manually inject Rajesh Siva into the list if he is missing from the app screen but present in Firebase Console.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final error = await auth.repairAdminAccount('rajeshsiva1404@gmail.com');
              if (ctx.mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(error ?? 'Success! Rajesh Siva record created. Check the list.'),
                  backgroundColor: error == null ? AppColors.statusCompleted : AppColors.statusError,
                ));
              }
            },
            child: const Text('Force Sync Rajesh'),
          ),
        ],
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  final String docId;
  final Map<String, dynamic> data;
  final FirebaseFirestore firestore;
  const _UserCard({required this.docId, required this.data, required this.firestore});

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final email = data['email'] ?? '';
    final name = (data['name'] as String? ?? '').isNotEmpty ? data['name'] : email.split('@').first;
    final role = data['role'] ?? 'worker';
    final auth = context.read<AuthProvider>();
    final isMe = auth.currentUser?.id == docId || auth.currentUser?.email == email;

    return AppCard(
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.primary.withOpacity(0.1),
            child: Text(name[0].toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w900)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                    if (isMe) Container(margin: const EdgeInsets.only(left: 6), padding: const EdgeInsets.symmetric(horizontal: 4), decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(4)), child: const Text('YOU', style: TextStyle(color: Colors.white, fontSize: 8))),
                  ],
                ),
                Text(email, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'delete') {
                 showDialog(context: context, builder: (ctx) => AlertDialog(
                   title: Text('Delete User?'),
                   content: Text('Remove $name from Database?'),
                   actions: [
                     TextButton(onPressed: () => Navigator.pop(ctx), child: Text('No')),
                     ElevatedButton(onPressed: () { firestore.collection('users').doc(docId).delete(); Navigator.pop(ctx); }, child: Text('Yes, Delete')),
                   ],
                 ));
              }
            },
            itemBuilder: (_) => [ const PopupMenuItem(value: 'delete', child: Text('Delete User', style: TextStyle(color: AppColors.statusError))) ],
          ),
        ],
      ),
    );
  }
}

class _AddUserSheet extends StatefulWidget {
  final FirebaseFirestore firestore;
  const _AddUserSheet({required this.firestore});
  @override
  State<_AddUserSheet> createState() => _AddUserSheetState();
}

class _AddUserSheetState extends State<_AddUserSheet> {
  final _emailCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  String _role = 'worker';
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 16, left: 24, right: 24, top: 24),
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Full Name')),
          TextField(controller: _emailCtrl, decoration: const InputDecoration(labelText: 'Email')),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () async {
               setState(() => _saving = true);
               try {
                 await widget.firestore.collection('users').doc(_emailCtrl.text.trim().toLowerCase()).set({
                   'name': _nameCtrl.text.trim(),
                   'email': _emailCtrl.text.trim().toLowerCase(),
                   'role': _role,
                   'permissions': {'canView': true, 'canAdd': false, 'canDelete': false},
                   'permittedPages': ['/dashboard'],
                 });
                 if (mounted) Navigator.pop(context);
               } catch (e) {
                 if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
               }
               setState(() => _saving = false);
            },
            child: _saving ? const CircularProgressIndicator() : const Text('Create User'),
          ),
        ],
      ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  final FirebaseFirestore firestore;
  const _OverviewTab({required this.firestore});
  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Overview Stats Ready'));
  }
}

class _AdminSettingsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Settings Ready'));
  }
}
