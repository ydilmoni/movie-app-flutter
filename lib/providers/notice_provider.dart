// ─── ההודעה האחרונה למשתמש ───────────────────────────────────────────────────
// ספקי הרשימות רושמים כאן מה קרה, והקפסולה שעל המסך מאזינה ומציגה.
// כך הקוד ששומר נתונים לא צריך להכיר את המסך.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' show ClientException;
import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthRetryableFetchException;

enum NoticeKind { saved, removed, offline, failed }

/// מה קרה, ובאיזו רשימה.
class Notice {
  Notice(this.kind, this.listName);
  final NoticeKind kind;
  final String listName;
}

class NoticeNotifier extends Notifier<Notice?> {
  @override
  Notice? build() => null;

  /// כל קריאה יוצרת הודעה חדשה, ולכן גם שתי הודעות זהות ברצף יוצגו.
  void show(NoticeKind kind, String listName) {
    state = Notice(kind, listName);
  }

  /// שמירה נכשלה. בודקים אם הבקשה בכלל לא הגיעה לשרת, או שהשרת סירב.
  void showError(Object error, String listName) {
    final isOffline =
        error is ClientException ||
        // חידוש ההתחברות נכשל. בלי קוד תשובה פירושו שלא הייתה תשובה מהשרת.
        (error is AuthRetryableFetchException && error.statusCode == null);
    show(isOffline ? NoticeKind.offline : NoticeKind.failed, listName);
  }
}

final noticeProvider = NotifierProvider<NoticeNotifier, Notice?>(
  NoticeNotifier.new,
);
