import '../models/fabric_model.dart';
import '../models/yarn_model.dart';

/// Service layer for Stock (Fabric + Yarn).
class StockService {
  Future<List<FabricModel>> getFabrics() async => [];
  Future<void> addFabric(FabricModel f) async {}
  Future<void> updateFabric(FabricModel f) async {}

  Future<List<YarnModel>> getYarns() async => [];
  Future<void> addYarn(YarnModel y) async {}
  Future<void> updateYarn(YarnModel y) async {}
}
