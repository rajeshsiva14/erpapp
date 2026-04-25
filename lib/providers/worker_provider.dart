import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/worker_model.dart';
import '../models/process_model.dart';
import '../models/stitching_log_model.dart';

class WorkerProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ── Processes ─────────────────────────────────────────────────────────────
  List<ProcessRateModel> _processes = [];
  List<ProcessRateModel> get processes => List.unmodifiable(_processes);

  Future<void> loadProcesses() async {
    try {
      final snapshot = await _firestore.collection('process_rates').get();
      _processes = snapshot.docs
          .map((doc) => ProcessRateModel.fromMap({'id': doc.id, ...doc.data()}))
          .toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading processes: $e');
    }
  }

  Future<void> addProcess(ProcessRateModel p) async {
    try {
      final docRef = await _firestore.collection('process_rates').add(p.toMap());
      _processes.add(p.copyWith(id: docRef.id));
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding process: $e');
    }
  }

  Future<void> updateProcess(ProcessRateModel p) async {
    try {
      await _firestore.collection('process_rates').doc(p.id).update(p.toMap());
      final i = _processes.indexWhere((x) => x.id == p.id);
      if (i != -1) {
        _processes[i] = p;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating process: $e');
    }
  }

  ProcessRateModel? getProcess(String id) =>
      _processes.where((p) => p.id == id).firstOrNull;


  // ── Workers ───────────────────────────────────────────────────────────────
  final List<WorkerModel> _workers = [
    WorkerModel(id: 'w1', name: 'Murugan', assignedProcess: 'p1', skillIds: ['p1', 'p2'], createdAt: DateTime.now()),
    WorkerModel(id: 'w2', name: 'Selvi', assignedProcess: 'p3', skillIds: ['p3'], createdAt: DateTime.now()),
  ];

  List<WorkerModel> get workers => List.unmodifiable(_workers);

  WorkerModel? getWorker(String id) =>
      _workers.where((w) => w.id == id).firstOrNull;

  void addWorker(WorkerModel w) { _workers.add(w); notifyListeners(); }
  void updateWorker(WorkerModel updated) {
    final i = _workers.indexWhere((w) => w.id == updated.id);
    if (i != -1) { _workers[i] = updated; notifyListeners(); }
  }

  void deleteWorker(String id) {
    _workers.removeWhere((w) => w.id == id);
    notifyListeners();
  }

  // Earnings
  double calculatePieceRatePay(String workerId, String processId, int qty) {
    final process = getProcess(processId);
    return (process?.rate ?? 0) * qty;
  }
}
