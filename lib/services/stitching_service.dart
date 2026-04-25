import '../models/stitching_log_model.dart';

class StitchingService {
  Future<List<StitchingLogModel>> getLogs() async => [];
  Future<void> addLog(StitchingLogModel l) async {}
  Future<List<StitchingLogModel>> getLogsForBundle(String bundleId) async => [];
  Future<List<StitchingLogModel>> getLogsForWorker(String workerId) async => [];
}
