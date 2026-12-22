// ─── סרטים או סדרות ──────────────────────────────────────────────────────────
// הבחירה משותפת למסך הראשי ולמסך החיפוש.

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// זוכר את הסוג שנבחר. הערך נכנס כמו שהוא לכתובת של הבקשה למאגר.
class MediaTypeNotifier extends Notifier<String> {
  @override
  String build() => 'movie';

  void setMediaType(String mediaType) {
    state = mediaType;
  }

  void toggleMediaType() {
    state = state == 'movie' ? 'tv' : 'movie';
  }
}

final mediaTypeProvider = NotifierProvider<MediaTypeNotifier, String>(
  MediaTypeNotifier.new,
);
