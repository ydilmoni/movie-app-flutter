import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' show ClientException;
import 'package:movie_app/models/movie.dart';
import 'package:movie_app/models/part_mark.dart';
import 'package:movie_app/providers/movie_lists_provider.dart';
import 'package:movie_app/providers/notice_provider.dart';
import 'package:movie_app/providers/part_marks_provider.dart';
import 'package:movie_app/services/marks_repository.dart';

// שרת מדומה: כשאין אינטרנט, כל פנייה אליו נכשלת.
class FakeRepo implements MarksRepository {
  bool offline = false;
  Exception error = ClientException('offline');

  @override
  Future<List<({Movie movie, String part})>> fetch(String list) async {
    if (offline) throw error;
    return [];
  }

  @override
  Future<void> add(String list, Movie movie, List<String> parts) async {
    if (offline) throw error;
  }

  @override
  Future<void> remove(String list, Movie movie, List<String> parts) async {
    if (offline) throw error;
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  late FakeRepo repo;
  late ProviderContainer container;
  final movie = Movie.fromJson({
    'id': 1, 'title': 'A', 'name': 'A', 'media_type': 'movie', 'mediaType': 'movie',
    'release_date': '2020-01-01', 'poster_path': '/a.jpg', 'vote_average': 7.0, 'overview': '',
  });

  setUp(() async {
    repo = FakeRepo();
    container = ProviderContainer(overrides: [
      marksRepositoryProvider.overrideWithValue(repo),
      userIdProvider.overrideWith((ref) => Stream.value('u')),
    ]);
    addTearDown(container.dispose);
    container.listen(favoritesProvider, (_, _) {});
    container.listen(watchedPartsProvider, (_, _) {});
    await pumpEventQueue();
  });

  test('a failed add is undone', () async {
    repo.offline = true;
    await container.read(favoritesProvider.notifier).toggle(movie);
    expect(container.read(favoritesProvider), isEmpty);
  });

  test('a failed remove is undone', () async {
    await container.read(favoritesProvider.notifier).toggle(movie);
    repo.offline = true;
    await container.read(favoritesProvider.notifier).toggle(movie);
    expect(container.read(favoritesProvider), hasLength(1));
  });

  test('a failed season mark keeps only what was marked before', () async {
    final marks = [for (final p in ['s1e1', 's1e2', 's1e3']) PartMark(series: movie, part: p)];
    final notifier = container.read(watchedPartsProvider.notifier);
    await notifier.setAll([marks.first], true);
    repo.offline = true;
    await notifier.setAll(marks, true);
    expect(container.read(watchedPartsProvider).map((m) => m.part), ['s1e1']);
  });

  test('each result shows its own notice', () async {
    final seen = <NoticeKind>[];
    container.listen(noticeProvider, (_, next) => seen.add(next!.kind));
    final favorites = container.read(favoritesProvider.notifier);
    await favorites.toggle(movie);
    await favorites.toggle(movie);
    repo.offline = true;
    await favorites.toggle(movie);
    repo.error = Exception('server refused');
    await favorites.toggle(movie);
    await pumpEventQueue();
    expect(seen, [
      NoticeKind.saved,
      NoticeKind.removed,
      NoticeKind.offline,
      NoticeKind.failed,
    ]);
  });
}
