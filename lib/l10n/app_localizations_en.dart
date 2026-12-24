// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Movie App';

  @override
  String get home => 'Home';

  @override
  String get favorites => 'Favorites';

  @override
  String get watchlist => 'Watchlist';

  @override
  String get watched => 'Watched';

  @override
  String get noFavorites => 'No favorites yet.';

  @override
  String get nothingToWatch => 'Nothing to watch yet.';

  @override
  String get nothingWatched => 'Nothing watched yet.';

  @override
  String get signOut => 'Sign out';

  @override
  String get language => 'Language';

  @override
  String get searchMovies => 'Search movies...';

  @override
  String get searchSeries => 'Search series...';

  @override
  String get movies => 'Movies';

  @override
  String get series => 'Series';

  @override
  String get all => 'All';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get signIn => 'Sign in';

  @override
  String get createAccount => 'Create account';

  @override
  String get more => 'More';

  @override
  String get less => 'Less';

  @override
  String get addToFavorites => 'Add to favorites';

  @override
  String get alreadySeen => 'Already seen';

  @override
  String get wantToWatch => 'Want to watch';

  @override
  String get onlyMarked => 'Only marked';

  @override
  String get showAll => 'Show all';

  @override
  String get seeMore => 'See more';

  @override
  String get showLess => 'Show less';

  @override
  String get search => 'Search';

  @override
  String get episodesShort => 'ep';

  @override
  String get loadError => 'Something went wrong';

  @override
  String get signInWithGoogle => 'Sign in with Google';

  @override
  String get popular => 'Popular';

  @override
  String get newest => 'New';

  @override
  String get forYou => 'For you';

  @override
  String get noRecommendations => 'Add favorites to get recommendations.';

  @override
  String savedTo(String list) {
    return 'Saved to $list';
  }

  @override
  String removedFrom(String list) {
    return 'Removed from $list';
  }

  @override
  String get offline => 'No internet connection';

  @override
  String get notSaved => 'Not saved';

  @override
  String get profile => 'Profile';
}
