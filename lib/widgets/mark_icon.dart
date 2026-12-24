// ─── אייקון של סימון ─────────────────────────────────────────────────────────
// לב, כרטיס קולנוע או סימנייה. הציורים עצמם הם קבצים בתיקיית האייקונים,
// ולכן כדי להחליף אייקון מחליפים קובץ ולא נוגעים בקוד.

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// שלושת הסימונים. השמות זהים לתחילת שמות הקבצים.
enum MarkKind { favorite, watched, watchlist }

class MarkIcon extends StatelessWidget {
  /// מסומן: ירוק מלא. לא מסומן: קו מתאר אפור.
  const MarkIcon(this.kind, {super.key, required bool isOn})
    : _state = isOn ? 'on' : 'off';

  /// קו מתאר ירוק. מופיע רק בהודעה על סימון שהוסר.
  const MarkIcon.removed(this.kind, {super.key}) : _state = 'removed';

  final MarkKind kind;
  final String _state;

  @override
  Widget build(BuildContext context) {
    // הגודל מגיע מהכפתור שהאייקון נמצא בו, כמו באייקונים הרגילים.
    final size = IconTheme.of(context).size;
    return SvgPicture.asset(
      'assets/icons/${kind.name}_$_state.svg',
      width: size,
      height: size,
    );
  }
}
