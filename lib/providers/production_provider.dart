import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/fabric_model.dart';
import '../models/yarn_model.dart';
import '../models/cutting_model.dart';
import '../models/bundle_model.dart';
import '../models/stitching_log_model.dart';
import '../models/worker_model.dart';
import '../models/qc_model.dart';
import '../models/packing_model.dart';
import '../models/dispatch_model.dart';
import '../models/expense_model.dart';
import '../models/salary_model.dart';
import '../models/cut_panel_model.dart';
import '../models/order_model.dart';
import '../config/constants.dart';

class ProductionProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _uuid = const Uuid();

  // ── Fabric Stock ────────────────────────────────────────────────────────────
  List<FabricModel> _fabrics = [];
  List<FabricModel> get fabrics => List.unmodifiable(_fabrics);
  double get totalFabricMeter => _fabrics.fold(0, (s, f) => s + f.meter);
  double get availableFabricMeter =>
      _fabrics.fold(0, (s, f) => s + f.availableMeter);

  Future<void> loadFabrics() async {
    try {
      final snapshot = await _firestore.collection('fabrics').get();
      _fabrics = snapshot.docs
          .map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return FabricModel.fromMap(data);
          })
          .toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading fabrics: $e');
    }
  }

  Future<void> addFabric(FabricModel fabric) async {
    try {
      final docRef = await _firestore.collection('fabrics').add(fabric.toMap());
      fabric = FabricModel(
        id: docRef.id,
        fabricType: fabric.fabricType,
        rollNo: fabric.rollNo,
        meter: fabric.meter,
        weight: fabric.weight,
        availableMeter: fabric.availableMeter,
        reservedMeter: fabric.reservedMeter,
        usedMeter: fabric.usedMeter,
        orderId: fabric.orderId,
        createdAt: fabric.createdAt,
      );
      _fabrics.add(fabric);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding fabric: $e');
    }
  }

  Future<void> updateFabric(FabricModel updated) async {
    try {
      await _firestore
          .collection('fabrics')
          .doc(updated.id)
          .update(updated.toMap());
      final idx = _fabrics.indexWhere((f) => f.id == updated.id);
      if (idx != -1) {
        _fabrics[idx] = updated;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating fabric: $e');
    }
  }

  Future<void> deleteFabric(String id) async {
    try {
      await _firestore.collection('fabrics').doc(id).delete();
      _fabrics.removeWhere((f) => f.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting fabric: $e');
    }
  }

  // ── Yarn ────────────────────────────────────────────────────────────────────
  List<YarnModel> _yarns = [];
  List<YarnModel> get yarns => List.unmodifiable(_yarns);

  Future<void> loadYarns() async {
    try {
      final snapshot = await _firestore.collection('yarns').get();
      _yarns = snapshot.docs
          .map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return YarnModel.fromMap(data);
          })
          .toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading yarns: $e');
    }
  }

  Future<void> addYarn(YarnModel yarn) async {
    try {
      final docRef = await _firestore.collection('yarns').add(yarn.toMap());
      final newYarn = YarnModel(
        id: docRef.id,
        supplierName: yarn.supplierName,
        yarnName: yarn.yarnName,
        yarnNumber: yarn.yarnNumber,
        color: yarn.color,
        quantity: yarn.quantity,
        rate: yarn.rate,
        createdAt: yarn.createdAt,
      );
      _yarns.add(newYarn);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding yarn: $e');
    }
  }

  Future<void> updateYarn(YarnModel updated) async {
    try {
      await _firestore
          .collection('yarns')
          .doc(updated.id)
          .update(updated.toMap());
      final idx = _yarns.indexWhere((y) => y.id == updated.id);
      if (idx != -1) {
        _yarns[idx] = updated;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating yarn: $e');
    }
  }

  Future<void> deleteYarn(String id) async {
    try {
      await _firestore.collection('yarns').doc(id).delete();
      _yarns.removeWhere((y) => y.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting yarn: $e');
    }
  }

  // ── Cutting ─────────────────────────────────────────────────────────────────
  List<CuttingModel> _cuttings = [];
  List<CuttingModel> get cuttings => List.unmodifiable(_cuttings);

  Future<void> loadCuttings() async {
    try {
      final snapshot = await _firestore.collection('cuttings').get();
      _cuttings = snapshot.docs
          .map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return CuttingModel.fromMap(data);
          })
          .toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading cuttings: $e');
    }
  }

  Future<void> addCutting(CuttingModel cutting) async {
    try {
      final docRef = await _firestore
          .collection('cuttings')
          .add(cutting.toMap());
      cutting = CuttingModel(
        id: docRef.id,
        orderId: cutting.orderId,
        orderNo: cutting.orderNo,
        fabricMeter: cutting.fabricMeter,
        markerRatio: cutting.markerRatio,
        totalPieces: cutting.totalPieces,
        bundleCount: cutting.bundleCount,
        bundleSize: cutting.bundleSize,
        cuttingMaster: cutting.cuttingMaster,
        lossPercent: cutting.lossPercent,
        date: cutting.date,
      );
      _cuttings.add(cutting);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding cutting: $e');
    }
  }

  Future<void> updateCutting(CuttingModel updated) async {
    try {
      await _firestore
          .collection('cuttings')
          .doc(updated.id)
          .update(updated.toMap());
      final idx = _cuttings.indexWhere((c) => c.id == updated.id);
      if (idx != -1) {
        _cuttings[idx] = updated;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating cutting: $e');
    }
  }

  Future<void> deleteCutting(String id) async {
    try {
      await _firestore.collection('cuttings').doc(id).delete();
      _cuttings.removeWhere((c) => c.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting cutting: $e');
    }
  }

  // ── Cut Panel Stock (Front/Back/Cuff) ──────────────────────────────────────
  List<CutPanelModel> _cutPanels = [];
  List<CutPanelModel> get cutPanels => List.unmodifiable(_cutPanels);

  Future<void> loadCutPanels() async {
    try {
      final snapshot = await _firestore.collection('cut_panels').get();
      _cutPanels = snapshot.docs
          .map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return CutPanelModel.fromMap(data);
          })
          .toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading cut panels: $e');
    }
  }

  Future<void> addCutPanel(CutPanelModel panel) async {
    try {
      final docRef = await _firestore
          .collection('cut_panels')
          .add(panel.toMap());
      final newPanel = CutPanelModel(
        id: docRef.id,
        orderId: panel.orderId,
        styleName: panel.styleName,
        color: panel.color,
        frontQty: panel.frontQty,
        backQty: panel.backQty,
        cuffQty: panel.cuffQty,
        handCuffQty: panel.handCuffQty,
        gadaType: panel.gadaType,
        createdAt: panel.createdAt,
      );
      _cutPanels.add(newPanel);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding cut panel: $e');
    }
  }

  // Validation logic: Get accumulated panel counts for an order+color
  Map<String, int> getPanelStatus(
    String orderId,
    String styleName,
    String color,
  ) {
    int front = 0, back = 0, cuff = 0, handcuff = 0;
    for (var p in _cutPanels) {
      if (p.orderId == orderId &&
          p.styleName == styleName &&
          p.color == color) {
        front += p.frontQty;
        back += p.backQty;
        cuff += p.cuffQty;
        handcuff += p.handCuffQty;
      }
    }
    return {'front': front, 'back': back, 'cuff': cuff, 'handcuff': handcuff};
  }

  // ── Bundles ─────────────────────────────────────────────────────────────────
  List<BundleModel> _bundles = [];
  List<BundleModel> get bundles => List.unmodifiable(_bundles);

  List<BundleModel> getBundlesForOrder(String orderId) =>
      _bundles.where((b) => b.orderId == orderId).toList();

  Future<void> loadBundles() async {
    try {
      final snapshot = await _firestore.collection('bundles').get();
      _bundles = snapshot.docs
          .map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return BundleModel.fromMap(data);
          })
          .toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading bundles: $e');
    }
  }

  Future<void> addBundle(BundleModel bundle) async {
    try {
      final docRef = await _firestore.collection('bundles').add(bundle.toMap());
      bundle = BundleModel(
        id: docRef.id,
        bundleNo: bundle.bundleNo,
        orderId: bundle.orderId,
        orderNo: bundle.orderNo,
        cuttingId: bundle.cuttingId,
        size: bundle.size,
        quantity: bundle.quantity,
        currentStage: bundle.currentStage,
        createdAt: bundle.createdAt,
        updatedAt: bundle.updatedAt,
      );
      _bundles.add(bundle);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding bundle: $e');
    }
  }

  Future<void> updateBundle(BundleModel updated) async {
    try {
      await _firestore
          .collection('bundles')
          .doc(updated.id)
          .update(updated.toMap());
      final idx = _bundles.indexWhere((b) => b.id == updated.id);
      if (idx != -1) {
        _bundles[idx] = updated;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating bundle: $e');
    }
  }

  Future<void> deleteBundle(String id) async {
    try {
      await _firestore.collection('bundles').doc(id).delete();
      _bundles.removeWhere((b) => b.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting bundle: $e');
    }
  }

  // ── Workers ─────────────────────────────────────────────────────────────────
  List<WorkerModel> _workers = [];
  List<WorkerModel> get workers => List.unmodifiable(_workers);

  Future<void> loadWorkers() async {
    try {
      final snapshot = await _firestore.collection('workers').get();
      _workers = snapshot.docs
          .map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return WorkerModel.fromMap(data);
          })
          .toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading workers: $e');
    }
  }

  Future<void> addWorker(WorkerModel worker) async {
    try {
      await _firestore.collection('workers').doc(worker.id).set(worker.toMap());
      _workers.add(worker);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding worker: $e');
    }
  }

  Future<void> updateWorker(WorkerModel updated) async {
    try {
      await _firestore
          .collection('workers')
          .doc(updated.id)
          .set(updated.toMap());
      final idx = _workers.indexWhere((w) => w.id == updated.id);
      if (idx != -1) {
        _workers[idx] = updated;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating worker: $e');
    }
  }

  Future<void> deleteWorker(String id) async {
    try {
      await _firestore.collection('workers').doc(id).delete();
      _workers.removeWhere((w) => w.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting worker: $e');
    }
  }

  WorkerModel? getWorker(String id) =>
      _workers.where((w) => w.id == id).firstOrNull;

  // ── Stitching Logs ───────────────────────────────────────────────────────────
  List<StitchingLogModel> _stitchingLogs = [];
  List<StitchingLogModel> get stitchingLogs =>
      List.unmodifiable(_stitchingLogs);

  List<StitchingLogModel> getLogsForBundle(String bundleId) =>
      _stitchingLogs.where((l) => l.bundleId == bundleId).toList();

  Future<void> loadStitchingLogs() async {
    try {
      final snapshot = await _firestore.collection('stitching_logs').get();
      _stitchingLogs = snapshot.docs
          .map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return StitchingLogModel.fromMap(data);
          })
          .toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading stitching logs: $e');
    }
  }

  Future<void> addStitchingLog(StitchingLogModel log) async {
    try {
      final docRef = await _firestore
          .collection('stitching_logs')
          .add(log.toMap());
      log = StitchingLogModel(
        id: docRef.id,
        bundleId: log.bundleId,
        bundleNo: log.bundleNo,
        processName: log.processName,
        workerId: log.workerId,
        workerName: log.workerName,
        inQty: log.inQty,
        outQty: log.outQty,
        wastage: log.wastage,
        timeTakenMinutes: log.timeTakenMinutes,
        date: log.date,
      );
      _stitchingLogs.add(log);

      // Advance bundle stage
      final bundle = _bundles.where((b) => b.id == log.bundleId).firstOrNull;
      if (bundle != null) {
        final stages = AppConstants.stitchingProcesses;
        final currIdx = stages.indexOf(bundle.currentStage);
        if (currIdx < stages.length - 1) {
          await updateBundle(
            bundle.copyWith(currentStage: stages[currIdx + 1]),
          );
        }
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Error adding stitching log: $e');
    }
  }

  Future<void> updateStitchingLog(StitchingLogModel updated) async {
    try {
      await _firestore
          .collection('stitching_logs')
          .doc(updated.id)
          .update(updated.toMap());
      final idx = _stitchingLogs.indexWhere((l) => l.id == updated.id);
      if (idx != -1) {
        _stitchingLogs[idx] = updated;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating stitching log: $e');
    }
  }

  Future<void> deleteStitchingLog(String id) async {
    try {
      await _firestore.collection('stitching_logs').doc(id).delete();
      _stitchingLogs.removeWhere((l) => l.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting stitching log: $e');
    }
  }

  // ── QC ───────────────────────────────────────────────────────────────────────
  List<QcModel> _qcItems = [];
  List<QcModel> get qcItems => List.unmodifiable(_qcItems);

  Future<void> loadQcItems() async {
    try {
      final snapshot = await _firestore.collection('qc_items').get();
      _qcItems = snapshot.docs
          .map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return QcModel.fromMap(data);
          })
          .toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading QC items: $e');
    }
  }

  Future<void> addQc(QcModel qc) async {
    try {
      final docRef = await _firestore.collection('qc_items').add(qc.toMap());
      final newQc = QcModel(
        id: docRef.id,
        orderId: qc.orderId,
        orderNo: qc.orderNo,
        buyerName: qc.buyerName,
        type: qc.type,
        targetSizes: qc.targetSizes,
        passSizes: qc.passSizes,
        rejectSizes: qc.rejectSizes,
        rejectReasons: qc.rejectReasons,
        checkedBy: qc.checkedBy,
        date: qc.date,
      );
      _qcItems.insert(0, newQc);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding QC item: $e');
    }
  }

  Future<void> updateQc(QcModel updated) async {
    try {
      await _firestore
          .collection('qc_items')
          .doc(updated.id)
          .update(updated.toMap());
      final idx = _qcItems.indexWhere((q) => q.id == updated.id);
      if (idx != -1) {
        _qcItems[idx] = updated;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating QC item: $e');
    }
  }

  Future<void> deleteQc(String id) async {
    try {
      await _firestore.collection('qc_items').doc(id).delete();
      _qcItems.removeWhere((q) => q.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting QC item: $e');
    }
  }

  // ── Packing ───────────────────────────────────────────────────────────────────
  List<PackingModel> _packings = [];
  List<PackingModel> get packings => List.unmodifiable(_packings);

  Future<void> loadPackings() async {
    try {
      final snapshot = await _firestore.collection('packings').get();
      _packings = snapshot.docs
          .map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return PackingModel.fromMap(data);
          })
          .toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading packings: $e');
    }
  }

  Future<void> addPacking(PackingModel packing) async {
    try {
      final docRef = await _firestore
          .collection('packings')
          .add(packing.toMap());
      packing = PackingModel(
        id: docRef.id,
        orderId: packing.orderId,
        foldedQty: packing.foldedQty,
        ironedQty: packing.ironedQty,
        packedQty: packing.packedQty,
        cartonCount: packing.cartonCount,
        date: packing.date,
      );
      _packings.add(packing);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding packing: $e');
    }
  }

  Future<void> updatePacking(PackingModel updated) async {
    try {
      await _firestore
          .collection('packings')
          .doc(updated.id)
          .update(updated.toMap());
      final idx = _packings.indexWhere((p) => p.id == updated.id);
      if (idx != -1) {
        _packings[idx] = updated;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating packing: $e');
    }
  }

  Future<void> deletePacking(String id) async {
    try {
      await _firestore.collection('packings').doc(id).delete();
      _packings.removeWhere((p) => p.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting packing: $e');
    }
  }

  // ── Dispatch ─────────────────────────────────────────────────────────────────
  List<DispatchModel> _dispatches = [];
  List<DispatchModel> get dispatches => List.unmodifiable(_dispatches);

  Future<void> loadDispatches() async {
    try {
      final snapshot = await _firestore.collection('dispatches').get();
      _dispatches = snapshot.docs
          .map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return DispatchModel.fromMap(data);
          })
          .toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading dispatches: $e');
    }
  }

  Future<void> addDispatch(DispatchModel dispatch) async {
    try {
      final docRef = await _firestore
          .collection('dispatches')
          .add(dispatch.toMap());
      dispatch = DispatchModel(
        id: docRef.id,
        orderId: dispatch.orderId,
        orderNo: dispatch.orderNo,
        dispatchQty: dispatch.dispatchQty,
        balanceQty: dispatch.balanceQty,
        transportName: dispatch.transportName,
        lrNumber: dispatch.lrNumber,
        date: dispatch.date,
      );
      _dispatches.add(dispatch);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding dispatch: $e');
    }
  }

  Future<void> updateDispatch(DispatchModel updated) async {
    try {
      await _firestore
          .collection('dispatches')
          .doc(updated.id)
          .update(updated.toMap());
      final idx = _dispatches.indexWhere((d) => d.id == updated.id);
      if (idx != -1) {
        _dispatches[idx] = updated;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating dispatch: $e');
    }
  }

  Future<void> deleteDispatch(String id) async {
    try {
      await _firestore.collection('dispatches').doc(id).delete();
      _dispatches.removeWhere((d) => d.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting dispatch: $e');
    }
  }

  // ── Expenses ─────────────────────────────────────────────────────────────────
  List<ExpenseModel> _expenses = [];
  List<ExpenseModel> get expenses => List.unmodifiable(_expenses);
  double get totalExpenses => _expenses.fold(0, (s, e) => s + e.amount);

  Future<void> loadExpenses() async {
    try {
      final snapshot = await _firestore.collection('expenses').get();
      _expenses = snapshot.docs
          .map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return ExpenseModel.fromMap(data);
          })
          .toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading expenses: $e');
    }
  }

  Future<void> addExpense(ExpenseModel expense) async {
    try {
      final docRef = await _firestore
          .collection('expenses')
          .add(expense.toMap());
      expense = ExpenseModel(
        id: docRef.id,
        type: expense.type,
        amount: expense.amount,
        description: expense.description,
        date: expense.date,
      );
      _expenses.add(expense);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding expense: $e');
    }
  }

  Future<void> updateExpense(ExpenseModel updated) async {
    try {
      await _firestore
          .collection('expenses')
          .doc(updated.id)
          .update(updated.toMap());
      final idx = _expenses.indexWhere((e) => e.id == updated.id);
      if (idx != -1) {
        _expenses[idx] = updated;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating expense: $e');
    }
  }

  Future<void> deleteExpense(String id) async {
    try {
      await _firestore.collection('expenses').doc(id).delete();
      _expenses.removeWhere((e) => e.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting expense: $e');
    }
  }

  // ── Salary ────────────────────────────────────────────────────────────────────
  List<SalaryModel> _salaries = [];
  List<SalaryModel> get salaries => List.unmodifiable(_salaries);

  Future<void> loadSalaries() async {
    try {
      final snapshot = await _firestore.collection('salaries').get();
      _salaries = snapshot.docs
          .map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return SalaryModel.fromMap(data);
          })
          .toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading salaries: $e');
    }
  }

  Future<void> addSalary(SalaryModel salary) async {
    try {
      final docRef = await _firestore
          .collection('salaries')
          .add(salary.toMap());
      final newSalary = SalaryModel(
        id: docRef.id,
        workerId: salary.workerId,
        workerName: salary.workerName,
        month: salary.month,
        year: salary.year,
        weekNumber: salary.weekNumber,
        weekStartDate: salary.weekStartDate,
        weekEndDate: salary.weekEndDate,
        type: salary.type,
        workItems: salary.workItems,
        otHours: salary.otHours,
        otRate: salary.otRate,
        orderId: salary.orderId,
        totalSalary: salary.totalSalary,
        paidAmount: salary.paidAmount,
        createdAt: salary.createdAt,
      );
      _salaries.add(newSalary);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding salary: $e');
    }
  }

  Future<void> updateSalary(SalaryModel updated) async {
    try {
      await _firestore
          .collection('salaries')
          .doc(updated.id)
          .update(updated.toMap());
      final idx = _salaries.indexWhere((s) => s.id == updated.id);
      if (idx != -1) {
        _salaries[idx] = updated;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating salary: $e');
    }
  }

  Future<void> deleteSalary(String id) async {
    try {
      await _firestore.collection('salaries').doc(id).delete();
      _salaries.removeWhere((s) => s.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting salary: $e');
    }
  }

  // ─── CRUD Methods ────────────────────────────────────────────────────────────

  String newId() => _uuid.v4();

  // Load all data from Firestore
  Future<void> loadAllData() async {
    await Future.wait([
      loadFabrics(),
      loadYarns(),
      loadCuttings(),
      loadBundles(),
      loadWorkers(),
      loadStitchingLogs(),
      loadQcItems(),
      loadPackings(),
      loadDispatches(),
      loadExpenses(),
      loadSalaries(),
      loadCutPanels(),
    ]);
  }

  // Fabric
  Future<void> reduceFabric(String id, double usedMeter) async {
    final idx = _fabrics.indexWhere((f) => f.id == id);
    if (idx != -1) {
      final updated = _fabrics[idx].copyWith(
        availableMeter: _fabrics[idx].availableMeter - usedMeter,
        usedMeter: _fabrics[idx].usedMeter + usedMeter,
      );
      await updateFabric(updated);
    }
  }

  // Cutting + auto bundle creation
  Future<void> addCuttingWithBundles(CuttingModel cutting) async {
    await addCutting(cutting);
    // Auto-generate bundles
    int bundleNum = _bundles.length + 101;
    for (int i = 0; i < cutting.bundleCount; i++) {
      final bundle = BundleModel(
        id: _uuid.v4(),
        bundleNo: '${AppConstants.bundlePrefix}$bundleNum',
        orderId: cutting.orderId,
        orderNo: cutting.orderNo,
        cuttingId: cutting.id,
        size: 'M', // default — can be updated later
        quantity: cutting.bundleSize,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await addBundle(bundle);
      bundleNum++;
    }
  }

  // ─── Smart Insights ─────────────────────────────────────────────────────────
  WorkerModel? getBestWorker() {
    if (_stitchingLogs.isEmpty || _workers.isEmpty) return null;
    final Map<String, int> output = {};
    for (final log in _stitchingLogs) {
      output[log.workerId] = (output[log.workerId] ?? 0) + log.outQty;
    }
    final best = output.entries.reduce((a, b) => a.value > b.value ? a : b);
    return _workers.where((w) => w.id == best.key).firstOrNull;
  }

  String? getSlowProcess() {
    if (_stitchingLogs.isEmpty) return null;
    final Map<String, List<int>> times = {};
    for (final log in _stitchingLogs) {
      times[log.processName] = [
        ...(times[log.processName] ?? []),
        log.timeTakenMinutes,
      ];
    }
    String? slowProcess;
    double maxAvg = 0;
    times.forEach((proc, t) {
      final avg = t.reduce((a, b) => a + b) / t.length;
      if (avg > maxAvg) {
        maxAvg = avg;
        slowProcess = proc;
      }
    });
    return slowProcess;
  }

  double getOverallRejectionPercent() {
    if (_qcItems.isEmpty) return 0;
    final int target = _qcItems.fold<int>(0, (s, q) => s + q.totalTarget);
    final int rejected = _qcItems.fold<int>(0, (s, q) => s + q.totalReject);
    return target > 0 ? (rejected / target) * 100 : 0;
  }

  // WIP
  Map<String, int> get wipByStage {
    final Map<String, int> m = {};
    for (final b in _bundles) {
      m[b.currentStage] = (m[b.currentStage] ?? 0) + b.quantity;
    }
    return m;
  }

  // ── Weekly Salary Helper ───────────────────────────────────────────────────
  Future<Map<String, dynamic>> calculateWeeklySalaryForWorker(String workerId, DateTime start, DateTime end) async {
    // Filter stitching logs
    final logs = _stitchingLogs.where((l) {
      return l.workerId == workerId && 
             l.date.isAfter(start.subtract(const Duration(seconds: 1))) && 
             l.date.isBefore(end.add(const Duration(days: 1)));
    }).toList();

    Map<String, int> processQty = {};
    for (var l in logs) {
      processQty[l.processName] = (processQty[l.processName] ?? 0) + l.outQty;
    }

    return {
      'logs': logs,
      'processQty': processQty,
      'totalPieces': logs.fold(0, (s, l) => s + l.outQty),
    };
  }

  bool isSalaryDuplicate(String workerId, int weekNumber, int year) {
    return _salaries.any((s) => 
      s.workerId == workerId && 
      s.weekNumber == weekNumber && 
      s.year == year
    );
  }
}
