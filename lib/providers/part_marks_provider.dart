// ─── סימון של עונות ופרקים ───────────────────────────────────────────────────
// אותן שלוש רשימות, אבל לחלקים של סדרה ולא לכותר שלם.
// בנוי כמו הקובץ של הכותרים השלמים, ובנוסף יודע לסמן הרבה פרקים בבת אחת.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/part_mark.dart';
import '../services/marks_repository.dart';
import 'package:flutter/foundation.dart';
import 'notice_provider.dart';

/// מחזיק את החלקים המסומנים ברשימה אחת, מכל הסדרות יחד.
class PartMarksNotifier extends Notifier<List<PartMark>> {
  PartMarksNotifier(this.listName);
  final String listName;

  @override
  List<PartMark> build() {
    final userId = ref.watch(userIdProvider).value;
    if (userId == null) return [];
    // מתחילים מרשימה ריקה. כשהנתונים מגיעים מהענן, היא מתמלאת לבד.
    _load();
    return [];
  }

  Future<void> _load() async {
    final rows = await ref.read(marksRepositoryProvider).fetch(listName);
    if (!ref.mounted) return;
    state = [
      for (final r in rows)
        // רק חלקים של סדרה. חלק ריק הוא כותר שלם, והוא שייך לקובץ השני.
        if (r.part != '') PartMark(series: r.movie, part: r.part),
    ];
  }

  bool contains(PartMark mark) => state.any((m) => m.isSame(mark));

  /// סימון או ביטול של חלק אחד. משתמשת בפונקציה שמתחתיה, כדי לא לכפול קוד.
  Future<void> toggle(PartMark mark) => setAll([mark], !contains(mark));

  /// מסמנת או מבטלת כמה חלקים יחד, למשל עונה שלמה.
  /// מגבלה: כל החלקים חייבים להיות מאותה סדרה. היום כל מי שקורא לה מקיים את זה.
  Future<void> setAll(List<PartMark> marks, bool isOn) async {
    if (marks.isEmpty) return;
    // מוציאים קודם את החלקים האלה מהרשימה, כדי שסימון חוזר לא ייצור כפילות.
    final others = state.where((m) => !marks.any((x) => x.isSame(m))).toList();
    // זוכרים אילו מהם כבר היו מסומנים, למקרה שהשמירה תיכשל.
    final before = state.where((m) => marks.any((x) => x.isSame(m))).toList();
    state = isOn ? [...others, ...marks] : others;
    final repo = ref.read(marksRepositoryProvider);
    final series = marks.first.series;
    final parts = [for (final m in marks) m.part];
    try {
      if (isOn) {
        await repo.add(listName, series, parts);
      } else {
        await repo.remove(listName, series, parts);
      }
      if (!ref.mounted) return;
      // מודיעים רק אחרי שהענן אישר.
      ref
          .read(noticeProvider.notifier)
          .show(isOn ? NoticeKind.saved : NoticeKind.removed, listName);
    } catch (e) {
      // השמירה נכשלה: מחזירים את החלקים האלה בדיוק למצב שהיו בו לפני הלחיצה.
      debugPrint('save failed: $e');
      if (!ref.mounted) return;
      ref.read(noticeProvider.notifier).showError(e, listName);      
      state = [
        ...state.where((m) => !marks.any((x) => x.isSame(m))),
        ...before,
      ];
    }
  }
}

// אותה מחלקה שלוש פעמים, פעם אחת לכל רשימה בענן.
final favoritePartsProvider =
    NotifierProvider<PartMarksNotifier, List<PartMark>>(
  () => PartMarksNotifier('favorites'),
);

final watchedPartsProvider =
    NotifierProvider<PartMarksNotifier, List<PartMark>>(
  () => PartMarksNotifier('watched'),
);

final watchlistPartsProvider =
    NotifierProvider<PartMarksNotifier, List<PartMark>>(
  () => PartMarksNotifier('watchlist'),
);

/// שם קצר לסוג של שלושת הספקים. משמש כשמעבירים למסך הסדרה לפי איזו רשימה לסנן.
typedef PartsProvider = NotifierProvider<PartMarksNotifier, List<PartMark>>;