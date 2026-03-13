import 'package:lazx/lazx.dart';
import 'package:rankt/shared/models/ranking.dart';
import 'package:rankt/shared/utils/logger.dart';

class RankingViewModel extends LazxViewModel {
  final Ranking ranking;

  RankingViewModel(this.ranking);

  @override
  List<LazxDisposable> get props => [];

  void onShare() {
    AppLogger.ranking.info('Share tapped: ${ranking.title}');
  }
}
