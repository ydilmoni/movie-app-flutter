import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:movie_app/models/movie.dart';
import 'package:movie_app/models/part_mark.dart';
import 'package:movie_app/providers/for_you_provider.dart';
import 'package:movie_app/providers/language_provider.dart';
import 'package:movie_app/providers/movie_lists_provider.dart';
import 'package:movie_app/providers/part_marks_provider.dart';
import 'package:movie_app/providers/search_provider.dart';
import 'package:movie_app/services/movie_api.dart';

Movie m(int id, [String t = 'movie']) =>
    Movie(id: id, title: '$id', releaseDate: '', mediaType: t);

class FakeApi extends MovieApi {
  int calls = 0;
  @override
  Future<List<Movie>> getRecommendations(int id, String t, String l) async {
    calls++;
    return id == 1 ? [m(2), m(10), m(11), m(12)] : [m(13), m(11), m(3)];
  }
}

class FakeList extends MovieListNotifier {
  FakeList(super.n, this.init);
  final List<Movie> init;
  @override
  List<Movie> build() => init;
  void set(List<Movie> v) => state = v;
}

class FakeParts extends PartMarksNotifier {
  FakeParts(super.n);
  @override
  List<PartMark> build() => [];
}

class Lang extends LanguageNotifier {
  @override
  String build() => 'en-US';
}

void main() {
  test('repeated title first, known titles excluded', () {
    final r = rankRecommendations(
      [
        [m(2), m(10), m(11)],
        [m(13), m(11)],
      ],
      {2},
    );
    expect(r.map((x) => x.id), [11, 13, 10]);
  });
  test('provider: only this media type, reuses cached lists', () async {
    final api = FakeApi();
    final c = ProviderContainer(
      overrides: [
        movieApiProvider.overrideWithValue(api),
        languageProvider.overrideWith(Lang.new),
        favoritesProvider.overrideWith(
          () => FakeList('favorites', [m(1), m(2), m(99, 'tv')]),
        ),
        watchedProvider.overrideWith(() => FakeList('watched', [m(3)])),
        watchlistProvider.overrideWith(() => FakeList('watchlist', [])),
        for (final p in [
          favoritePartsProvider,
          watchedPartsProvider,
          watchlistPartsProvider,
        ])
          p.overrideWith(() => FakeParts('x')),
      ],
    );
    addTearDown(c.dispose);
    c.listen(forYouProvider, (_, _) {});
    expect((await c.read(forYouProvider.future)).map((x) => x.id), [
      11,
      13,
      10,
      12,
    ]);
    expect(api.calls, 2);
    (c.read(watchedProvider.notifier) as FakeList).set([m(3), m(13)]);
    expect((await c.read(forYouProvider.future)).map((x) => x.id), [
      11,
      10,
      12,
    ]);
    expect(api.calls, 2);
  });
}
