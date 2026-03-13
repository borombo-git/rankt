import 'package:hive/hive.dart';
import 'package:lazx/lazx.dart';
import 'package:rankt/shared/models/ranking.dart';
import 'package:rankt/shared/utils/logger.dart';

class HistoryManager extends LazxManager {
  static const _boxName = 'rankings';

  final rankings = LazxData<List<Ranking>>([]);

  @override
  List<LazxDisposable> get props => [rankings];

  @override
  void init() {
    _loadRankings();
  }

  Future<void> _loadRankings() async {
    final box = await Hive.openBox<Ranking>(_boxName);
    final items = box.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    rankings.push(items);
    AppLogger.history.info('Loaded ${items.length} rankings from history');
  }

  Future<void> saveRanking(Ranking ranking) async {
    final box = await Hive.openBox<Ranking>(_boxName);
    await box.put(ranking.id, ranking);
    final items = box.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    rankings.push(items);
    AppLogger.history.info('Saved ranking: ${ranking.title}');
  }

  Future<void> deleteRanking(String id) async {
    final box = await Hive.openBox<Ranking>(_boxName);
    await box.delete(id);
    final items = box.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    rankings.push(items);
    AppLogger.history.info('Deleted ranking: $id');
  }

  Future<void> clearAll() async {
    final box = await Hive.openBox<Ranking>(_boxName);
    await box.clear();
    rankings.push([]);
    AppLogger.history.info('Cleared all history');
  }
}
