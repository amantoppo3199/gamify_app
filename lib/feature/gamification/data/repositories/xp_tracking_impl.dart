import 'package:gamify_app/feature/gamification/data/data_sources/local/xp_local_data_source.dart';
import 'package:gamify_app/feature/gamification/domain/gamification_rules.dart';

abstract class XpTrackingRepository {
  Future<void> updateXp(XpRules rule, String sourceId);
  Future<bool> hasEarnedXp(String taskName, String sourceId);
  Future<int> getTotalXp();
}

class XpTrackingImpl implements XpTrackingRepository {
  final XpLocalDataSource xpLocalDataSource;

  XpTrackingImpl({required this.xpLocalDataSource});

  @override
  Future<bool> hasEarnedXp(String taskName, String sourceId) async {
    return await xpLocalDataSource.hasEarnedXp(taskName, sourceId);
  }

  @override
  Future<void> updateXp(XpRules rule, String sourceId) async {
    await xpLocalDataSource.updateXp(rule, sourceId);
  }

  @override
  Future<int> getTotalXp() async {
    return await xpLocalDataSource.getTotalXp();
  }
}
