import '../models/worker_model.dart';

class WorkerService {
  Future<List<WorkerModel>> getWorkers() async => [];
  Future<void> addWorker(WorkerModel w) async {}
  Future<void> updateWorker(WorkerModel w) async {}
  Future<void> deleteWorker(String id) async {}
  Future<WorkerModel?> getWorkerById(String id) async => null;
}
