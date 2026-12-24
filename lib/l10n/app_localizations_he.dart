// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hebrew (`he`).
class AppLocalizationsHe extends AppLocalizations {
  AppLocalizationsHe([String locale = 'he']) : super(locale);

  @override
  String get appTitle => 'אפליקציית סרטים';

  @override
  String get home => 'בית';

  @override
  String get favorites => 'מועדפים';

  @override
  String get watchlist => 'רוצה לצפות';

  @override
  String get watched => 'צפיתי';

  @override
  String get noFavorites => 'עוד אין מועדפים.';

  @override
  String get nothingToWatch => 'עוד לא הוספת מה לראות.';

  @override
  String get nothingWatched => 'עוד לא צפית בכלום.';

  @override
  String get signOut => 'התנתקות';

  @override
  String get language => 'שפה';

  @override
  String get searchMovies => 'חפש סרט...';

  @override
  String get searchSeries => 'חפש סדרה...';

  @override
  String get movies => 'סרטים';

  @override
  String get series => 'סדרות';

  @override
  String get all => 'הכל';

  @override
  String get email => 'אימייל';

  @override
  String get password => 'סיסמה';

  @override
  String get signIn => 'התחברות';

  @override
  String get createAccount => 'יצירת חשבון';

  @override
  String get more => 'עוד';

  @override
  String get less => 'פחות';

  @override
  String get addToFavorites => 'הוספה למועדפים';

  @override
  String get alreadySeen => 'צפיתי';

  @override
  String get wantToWatch => 'רוצה לצפות';

  @override
  String get onlyMarked => 'רק מה שסימנתי';

  @override
  String get showAll => 'הצג הכל';

  @override
  String get seeMore => 'ראה עוד';

  @override
  String get showLess => 'הצג פחות';

  @override
  String get search => 'חיפוש';

  @override
  String get episodesShort => 'פרקים';

  @override
  String get loadError => 'משהו השתבש';

  @override
  String get signInWithGoogle => 'התחברות עם גוגל';

  @override
  String get popular => 'פופולרי';

  @override
  String get newest => 'חדש';

  @override
  String get forYou => 'בשבילי';

  @override
  String get noRecommendations => 'כדי לקבל המלצות, מוסיפים כותרים למועדפים.';

  @override
  String savedTo(String list) {
    return 'נשמר ב$list';
  }

  @override
  String removedFrom(String list) {
    return 'הוסר מ$list';
  }

  @override
  String get offline => 'שגיאה בחיבור לאינטרנט';

  @override
  String get notSaved => 'לא נשמר';

  @override
  String get profile => 'פרופיל';
}
