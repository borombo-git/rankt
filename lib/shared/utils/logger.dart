import 'dart:developer' as dev;

class AppLogger {
  final String _tag;
  final String _emoji;

  const AppLogger(this._tag, this._emoji);

  void info(String message) => dev.log('$_emoji [$_tag] $message');
  void error(String message, [Object? error]) =>
      dev.log('❌ [$_tag] $message', error: error);

  // Pre-built loggers per feature
  static const home = AppLogger('HOME', '🏠');
  static const openai = AppLogger('OPENAI', '🔍');
  static const image = AppLogger('IMAGE', '🖼️');
  static const history = AppLogger('HISTORY', '💾');
  static const ranking = AppLogger('RANKING', '🏆');
  static const share = AppLogger('SHARE', '📤');
}
