import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/part_mark.dart';
import '../services/marks_repository.dart';
import 'package:flutter/foundation.dart';

class PartMarksNotifier extends Notifier<List<PartMark>> {
  PartMarksNotifier(this.listName);
  final String listName;

  @override
  List<PartMark> build() {
    final userId = ref.watch(userIdProvider).value;
    if (userId == null) return [];
    _load();
    return [];
  }

  Future<void> _load() async {
    final rows = await ref.read(marksRepositoryProvider).fetch(listName);
    if (!ref.mounted) return;
    state = [
      for (final r in rows)
        if (r.part != '') PartMark(series: r.movie, part: r.part),
    ];
  }

  bool contains(PartMark mark) => state.any((m) => m.isSame(mark));

  Future<void> toggle(PartMark mark) => setAll([mark], !contains(mark));

  // ponytail: assumes all marks belong to one series (true for every caller today)
  Future<void> setAll(List<PartMark> marks, bool isOn) async {
    if (marks.isEmpty) return;
    final others = state.where((m) => !marks.any((x) => x.isSame(m))).toList();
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
    } catch (e) {
      debugPrint('save failed: $e');
      await _load();
    }
  }
}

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

typedef PartsProvider = NotifierProvider<PartMarksNotifier, List<PartMark>>;