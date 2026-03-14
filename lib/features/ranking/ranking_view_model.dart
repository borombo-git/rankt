import 'package:lazx/lazx.dart';
import 'package:rankt/app.dart';
import 'package:rankt/shared/models/ranking.dart';
import 'package:rankt/shared/services/image_resolver.dart';
import 'package:rankt/shared/utils/logger.dart';

class RankingViewModel extends LazxViewModel with LazxExecutor {
  final currentRanking = LazxData<Ranking?>(null);

  bool _anyImageResolved = false;

  RankingViewModel(Ranking ranking) {
    currentRanking.push(ranking);
  }

  @override
  List<LazxDisposable> get props => [currentRanking, ...executorProps];

  @override
  void init() {
    super.init();
    _resolveImages();
  }

  Future<void> _resolveImages() async {
    final ranking = currentRanking.value;
    if (ranking == null) return;

    AppLogger.image.info('Starting image resolution for "${ranking.title}"');

    await Future.wait(
      ranking.items.map((item) async {
        if (item.imageQuery == null || item.imageUrl != null) return;

        final url = await ImageResolver.instance.resolve(
          item.imageQuery!,
          ranking.category,
        );

        if (isDisposed) return;
        if (url == null) return;

        _anyImageResolved = true;
        final current = currentRanking.value;
        if (current == null) return;

        final updatedItems = current.items.map((i) {
          if (i.rank == item.rank) return i.copyWith(imageUrl: url);
          return i;
        }).toList();

        currentRanking.push(current.copyWith(items: updatedItems));
      }),
    );

    AppLogger.image.info('Image resolution complete');
  }

  @override
  void dispose() {
    if (_anyImageResolved && currentRanking.value != null) {
      historyManager.saveRanking(currentRanking.value!);
      AppLogger.image.info('Persisted resolved images to history');
    }
    super.dispose();
  }

  void onShare() {
    AppLogger.ranking.info('Share tapped: ${currentRanking.value?.title}');
  }
}
