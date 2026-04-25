import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../config/colors.dart';
import '../../config/constants.dart';
import '../../providers/locale_provider.dart';
import '../../providers/production_provider.dart';
import '../../models/worker_model.dart';
import '../../widgets/common/app_drawer.dart';
import '../../widgets/common/ui_components.dart';
import '../../widgets/common/app_card.dart';
import '../../models/process_model.dart';
import '../../providers/worker_provider.dart';
import '../../providers/auth_provider.dart';

// Employee types supported
const List<String> _employeeTypes = ['worker', 'employee', 'supervisor'];

class WorkersScreen extends StatelessWidget {
  const WorkersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final prod = context.watch<ProductionProvider>();
    final auth = context.watch<AuthProvider>();
    final canAdd = auth.isAdmin || (auth.currentUser?.permissions['canAdd'] ?? false);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            loc.t('Workers & Employees', 'தொழிலாளர்கள் & ஊழியர்கள்'),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  fontFamilyFallback: const ['Noto Sans Tamil', 'sans-serif'],
                ),
          ),
          actions: [
            if (canAdd)
              IconButton(
                icon: const Icon(Icons.person_add_rounded),
                tooltip: 'Add Worker / Employee',
                onPressed: () => _showWorkerForm(context),
              ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(
                icon: const Icon(Icons.badge_rounded, size: 18),
                text: loc.t('Workers', 'தொழிலாளர்கள்'),
              ),
              Tab(
                icon: const Icon(Icons.work_rounded, size: 18),
                text: loc.t('Employees', 'ஊழியர்கள்'),
              ),
            ],
          ),
        ),
        drawer: const AppDrawer(currentRoute: '/workers'),
        body: TabBarView(
          children: [
            // All workers (piece-rate + monthly who are "worker" type)
            _WorkerList(
              workers: prod.workers
                  .where((w) => (w.employeeType ?? 'worker') == 'worker')
                  .toList(),
              onAdd: () => _showWorkerForm(context, type: 'worker'),
              emptyMsg: loc.t('No workers added', 'தொழிலாளர் இல்லை'),
              emptyMsgTa: 'தொழிலாளர் இல்லை',
              addLabel: loc.t('Add Worker', 'தொழிலாளி சேர்'),
            ),
            // Employees (supervisors, office staff, etc.)
            _WorkerList(
              workers: prod.workers
                  .where((w) =>
                      (w.employeeType ?? 'worker') == 'employee' ||
                      (w.employeeType ?? 'worker') == 'supervisor')
                  .toList(),
              onAdd: () => _showWorkerForm(context, type: 'employee'),
              emptyMsg: loc.t('No employees added', 'ஊழியர்கள் இல்லை'),
              emptyMsgTa: 'ஊழியர்கள் இல்லை',
              addLabel: loc.t('Add Employee', 'ஊழியர் சேர்'),
            ),
          ],
        ),
        floatingActionButton: canAdd 
          ? FloatingActionButton.extended(
              onPressed: () => _showWorkerForm(context),
              icon: const Icon(Icons.person_add_rounded),
              label: Text(
                loc.t('Add New', 'புதியது சேர்'),
                style: const TextStyle(
                  fontFamilyFallback: ['Noto Sans Tamil', 'sans-serif'],
                ),
              ),
            )
          : null,
      ),
    );
  }

  void _showWorkerForm(BuildContext context,
      {WorkerModel? existing, String type = 'worker'}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) =>
          _WorkerFormSheet(existing: existing, defaultType: type),
    );
  }
}

class _WorkerList extends StatelessWidget {
  final List<WorkerModel> workers;
  final VoidCallback onAdd;
  final String emptyMsg;
  final String emptyMsgTa;
  final String addLabel;

  const _WorkerList({
    required this.workers,
    required this.onAdd,
    required this.emptyMsg,
    required this.emptyMsgTa,
    required this.addLabel,
  });

  @override
  Widget build(BuildContext context) {
    if (workers.isEmpty) {
      return EmptyState(
        message: emptyMsg,
        messageTa: emptyMsgTa,
        icon: Icons.badge_outlined,
        onAction: context.read<AuthProvider>().isAdmin || (context.read<AuthProvider>().currentUser?.permissions['canAdd'] ?? false) ? onAdd : null,
        actionLabel: addLabel,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: workers.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (ctx, i) => _WorkerCard(
        worker: workers[i],
        onEdit: () => showModalBottomSheet(
          context: ctx,
          isScrollControlled: true,
          shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
          builder: (_) => _WorkerFormSheet(existing: workers[i]),
        ),
      ),
    );
  }
}

class _WorkerCard extends StatelessWidget {
  final WorkerModel worker;
  final VoidCallback onEdit;
  const _WorkerCard({required this.worker, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final empType = worker.employeeType ?? 'worker';
    final auth = context.watch<AuthProvider>();
    final canAdd = auth.isAdmin || (auth.currentUser?.permissions['canAdd'] ?? false);
    final canDelete = auth.isAdmin || (auth.currentUser?.permissions['canDelete'] ?? false);

    return Consumer<WorkerProvider>(
      builder: (context, wp, _) {
        final skillNames = wp.processes
            .where((p) => worker.skillIds.contains(p.id))
            .map((p) => p.name)
            .toList();

        return AppCard(
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: empType == 'employee' ? AppColors.accent.withOpacity(0.15) : AppColors.grey900,
                child: Text(
                  worker.name.isNotEmpty ? worker.name[0].toUpperCase() : '?',
                  style: TextStyle(color: empType == 'employee' ? AppColors.accent : Colors.white, fontWeight: FontWeight.w900, fontSize: 18),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(worker.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.textPrimary))),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(color: empType == 'employee' ? AppColors.accent.withOpacity(0.1) : AppColors.grey100, borderRadius: BorderRadius.circular(6)),
                          child: Text(empType.toUpperCase(), style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: empType == 'employee' ? AppColors.accent : AppColors.grey500, letterSpacing: 0.5)),
                        ),
                      ],
                    ),
                    if (worker.phone != null) Text(worker.phone!, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    const SizedBox(height: 6),
                    
                    // Multi-skill chips
                    if (skillNames.isNotEmpty)
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: skillNames.map((name) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.grey50,
                            border: Border.all(color: AppColors.grey200),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(name, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                        )).toList(),
                      ),
                    
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: worker.salaryType == 'piece_rate' ? AppColors.accentMuted : AppColors.grey100, borderRadius: BorderRadius.circular(6)),
                      child: Text(
                        worker.salaryType == 'piece_rate' ? '₹${worker.pieceRate}/pc' : '₹${worker.monthlySalary}/mo',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: worker.salaryType == 'piece_rate' ? AppColors.accent : AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
              if (canAdd)
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.textMuted),
                  onPressed: onEdit,
                ),
              if (canDelete)
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Colors.redAccent),
                  onPressed: () async {
                    final confirmed = await DeleteConfirmDialog.show(
                      context,
                      title: 'Delete ${worker.name}?',
                      titleTa: '${worker.name} ஐ நீக்கவா?',
                    );
                    if (confirmed && context.mounted) {
                      context.read<ProductionProvider>().deleteWorker(worker.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${worker.name} deleted')),
                      );
                    }
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}

class _WorkerFormSheet extends StatefulWidget {
  final WorkerModel? existing;
  final String defaultType;
  const _WorkerFormSheet({this.existing, this.defaultType = 'worker'});
  @override
  State<_WorkerFormSheet> createState() => _WorkerFormSheetState();
}

class _WorkerFormSheetState extends State<_WorkerFormSheet> {
  final _uuid = const Uuid();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _designationCtrl = TextEditingController();
  String _salaryType = 'piece_rate';
  List<String> _selectedSkills = [];
  String _employeeType = 'worker';
  final _pieceRateCtrl = TextEditingController();
  final _monthlyCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      final w = widget.existing!;
      _nameCtrl.text = w.name;
      _phoneCtrl.text = w.phone ?? '';
      _salaryType = w.salaryType;
      _selectedSkills = List.from(w.skillIds);
      _pieceRateCtrl.text = w.pieceRate.toString();
      _monthlyCtrl.text = w.monthlySalary.toString();
      _employeeType = w.employeeType ?? 'worker';
      _designationCtrl.text = w.designation ?? '';
    } else {
      _employeeType = widget.defaultType;
      _salaryType = widget.defaultType == 'employee' ? 'monthly' : 'piece_rate';
    }
  }

  void _save() {
    if (_nameCtrl.text.isEmpty || _selectedSkills.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill name and select at least one process')),
      );
      return;
    }
    final worker = WorkerModel(
      id: widget.existing?.id ?? _uuid.v4(),
      name: _nameCtrl.text,
      phone: _phoneCtrl.text.isEmpty ? null : _phoneCtrl.text,
      assignedProcess: _selectedSkills.first,
      skillIds: _selectedSkills,
      salaryType: _salaryType,
      pieceRate: double.tryParse(_pieceRateCtrl.text) ?? 0,
      monthlySalary: double.tryParse(_monthlyCtrl.text) ?? 0,
      createdAt: widget.existing?.createdAt ?? DateTime.now(),
      employeeType: _employeeType,
      designation: _designationCtrl.text.isEmpty ? null : _designationCtrl.text,
    );
    if (widget.existing != null) {
      context.read<ProductionProvider>().updateWorker(worker);
    } else {
      context.read<ProductionProvider>().addWorker(worker);
    }
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(widget.existing != null
            ? 'Updated successfully!'
            : '${_employeeType == 'employee' ? 'Employee' : 'Worker'} added!'),
      ),
    );
  }

  void _showNewSkillDialog(WorkerProvider wp) {
    final nameCtrl = TextEditingController();
    final rateCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Process / செயல்முறை சேர்'),
        backgroundColor: Colors.white,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Process Name / செயல்முறை பெயர்')),
            const SizedBox(height: 12),
            TextField(controller: rateCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Unit Rate (₹) / பீஸ் விலை')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final rate = double.tryParse(rateCtrl.text) ?? 0;
              if (nameCtrl.text.isNotEmpty) {
                wp.addProcess(ProcessRateModel(id: '', name: nameCtrl.text, rate: rate));
                Navigator.pop(ctx);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isEdit
                  ? 'Edit / திருத்து'
                  : _employeeType == 'employee'
                      ? 'Add Employee / ஊழியர் சேர்'
                      : 'Add Worker / தொழிலாளி சேர்',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                fontFamilyFallback: ['Noto Sans Tamil', 'sans-serif'],
              ),
            ),
            const SizedBox(height: 12),

            // Type selector
            if (!isEdit) ...[
              const Text(
                'Type / வகை',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                  fontFamilyFallback: ['Noto Sans Tamil', 'sans-serif'],
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: _employeeTypes.map((t) {
                  final sel = _employeeType == t;
                  return ChoiceChip(
                    label: Text(
                      t.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: sel ? Colors.white : AppColors.textSecondary,
                      ),
                    ),
                    selected: sel,
                    selectedColor: AppColors.primary,
                    backgroundColor: AppColors.grey100,
                    onSelected: (_) => setState(() {
                      _employeeType = t;
                      if (t == 'employee' || t == 'supervisor') {
                        _salaryType = 'monthly';
                      } else {
                        _salaryType = 'piece_rate';
                      }
                    }),
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
            ],

            // Name + Phone
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _nameCtrl,
                    decoration: InputDecoration(
                      labelText: 'Name / பெயர்',
                      labelStyle: const TextStyle(
                        fontFamilyFallback: ['Noto Sans Tamil', 'sans-serif'],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                        labelText: 'Phone / தொலைபேசி'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Designation (for employees)
            if (_employeeType != 'worker') ...[
              TextField(
                controller: _designationCtrl,
                decoration: InputDecoration(
                  labelText: _employeeType == 'supervisor'
                      ? 'Supervisor Area / மேற்பார்வை பகுதி'
                      : 'Designation / பதவி',
                  prefixIcon:
                      const Icon(Icons.work_outline, size: 18),
                ),
              ),
              const SizedBox(height: 10),
            ],

            // Multi-skill selector
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Select Skills / திறன்கள்',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                ),
                TextButton.icon(
                  onPressed: () => _showNewSkillDialog(context.read<WorkerProvider>()),
                  icon: const Icon(Icons.add, size: 14),
                  label: const Text('Add New', style: TextStyle(fontSize: 11)),
                  style: TextButton.styleFrom(padding: EdgeInsets.zero),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Consumer<WorkerProvider>(
              builder: (context, wp, _) => Wrap(
                spacing: 8,
                runSpacing: 8,
                children: wp.processes.map((p) {
                  final sel = _selectedSkills.contains(p.id);
                  return FilterChip(
                    label: Text(p.name, style: TextStyle(fontSize: 11, color: sel ? Colors.white : AppColors.textPrimary)),
                    selected: sel,
                    selectedColor: Colors.black,
                    showCheckmark: true,
                    checkmarkColor: Colors.white,
                    onSelected: (val) {
                      setState(() {
                        if (val) _selectedSkills.add(p.id);
                        else _selectedSkills.remove(p.id);
                      });
                    },
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            // Salary type
            Row(
              children: [
                const Text(
                  'Salary Type:',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(width: 12),
                ChoiceChip(
                  label: Text('Piece Rate', style: TextStyle(color: _salaryType == 'piece_rate' ? Colors.white : AppColors.textPrimary)),
                  selected: _salaryType == 'piece_rate',
                  selectedColor: Colors.black,
                  onSelected: (_) =>
                      setState(() => _salaryType = 'piece_rate'),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text('Monthly', style: TextStyle(color: _salaryType == 'monthly' ? Colors.white : AppColors.textPrimary)),
                  selected: _salaryType == 'monthly',
                  selectedColor: Colors.black,
                  onSelected: (_) =>
                      setState(() => _salaryType = 'monthly'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (_salaryType == 'piece_rate')
              TextField(
                controller: _pieceRateCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Rate per Piece (₹) / பீஸ் விலை',
                  prefixIcon: Icon(Icons.currency_rupee, size: 18),
                ),
              )
            else
              TextField(
                controller: _monthlyCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Monthly Salary (₹) / மாத சம்பளம்',
                  prefixIcon: Icon(Icons.currency_rupee, size: 18),
                ),
              ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_rounded),
              label: Text(
                isEdit ? 'Update' : 'Save',
                style: const TextStyle(fontSize: 14),
              ),
              style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48)),
            ),
          ],
        ),
      ),
    );
  }
}
