extension ClockText on Duration {
  /// Minutes and seconds, such as 1:05.
  String get clock => '$inMinutes:${'${inSeconds % 60}'.padLeft(2, '0')}';
}
