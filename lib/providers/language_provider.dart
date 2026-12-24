// ─── השפה שנבחרה ─────────────────────────────────────────────────────────────
// קובעת את הטקסטים, את כיוון המסך ואת שפת הנתונים מהמאגר.

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// השפות שאפשר לבחור. השמות לא מתורגמים, כדי שכל אחד ימצא את שלו.
/// כדי להוסיף שפה מוסיפים כאן שורה, וקובץ טקסטים בתיקיית התרגומים.
const languages = {'he-IL': 'עברית', 'en-US': 'English'};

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