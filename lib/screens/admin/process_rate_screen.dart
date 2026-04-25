import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../providers/worker_provider.dart';
import '../../models/process_model.dart';
import '../../widgets/common/app_card.dart';
import '../../widgets/common/ui_components.dart';

class ProcessRateScreen extends StatelessWidget {
  const ProcessRateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final wp = context.watch<WorkerProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Process Rates / தையல் கூலி', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [IconButton(icon: const Icon(Icons.add_circle_outline_rounded), onPressed: () => _showForm(context))],
      ),
      body: wp.processes.isEmpty
          ? const EmptyState(message: 'No processes added', messageTa: 'செயல்முறைகள் எதுவும் இல்லை', icon: Icons.settings_applications)
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: wp.processes.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final p = wp.processes[i];
                return AppCard(
                  onTap: () => _showForm(context, p),
                  child: Row(children: [
                    CircleAvatar(backgroundColor: Colors.black, child: Text('${i + 1}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(p.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      if (p.nameTa != null) Text(p.nameTa!, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    ])),
                    Text('₹${p.rate.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.black)),
                    const SizedBox(width: 8),
                    const Icon(Icons.edit_outlined, size: 18, color: Colors.grey),
                  ]),
                );
              },
            ),
    );
  }

  void _showForm(BuildContext context, [ProcessRateModel? existing]) {
    final nameCtrl = TextEditingController(text: existing?.name);
    final rateCtrl = TextEditingController(text: existing?.rate.toString());
    final uuid = const Uuid();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom + 16, left: 20, right: 20, top: 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(existing == null ? 'Add New Process / புதிய பணி' : 'Edit Process / பணி மாற்றம்', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Process Name / செயல்முறை பெயர்')),
          const SizedBox(height: 12),
          TextField(controller: rateCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Rate per Piece / பீஸ் விலை', prefixText: '₹ ')),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.isEmpty) return;
              final wp = context.read<WorkerProvider>();
              final p = ProcessRateModel(
                id: existing?.id ?? uuid.v4(),
                name: nameCtrl.text,
                rate: double.tryParse(rateCtrl.text) ?? 0,
              );
              if (existing == null) {
                wp.addProcess(p);
              } else {
                wp.updateProcess(p);
              }
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
            child: Text(existing == null ? 'Save Process' : 'Update Process'),
          ),
        ]),
      ),
    );
  }
}
