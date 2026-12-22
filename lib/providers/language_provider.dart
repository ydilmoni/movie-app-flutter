// ─── השפה שנבחרה ─────────────────────────────────────────────────────────────
// קובעת את הטקסטים, את כיוון המסך ואת שפת הנתונים מהמאגר.

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// זוכר את השפה. האפליקציה נפתחת בעברית.
class LanguageNotifier extends Notifier<String> {
  @override
  String build() => 'he-IL';


  void setLanguage(String language){
    state = language;
  }

  void toggleLanguage() {
    state = state == 'he-IL' ? 'en-US' : 'he-IL';
  }
}

final languageProvider = NotifierProvider<LanguageNotifier, String>(
  LanguageNotifier.new,
);