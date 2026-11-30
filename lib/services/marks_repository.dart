import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/movie.dart';

class MarksRepository {
  MarksRepository(this.client);
  final SupabaseClient client;

  Future<List<({Movie movie, String part})>> fetch(String list) async {
    final rows = await client
        .from('marks')
        .select('movie, part')
        .eq('list', list)
        .order('created_at');
    return [
      for (final row in rows)
        (movie: Movie.fromJson(row['movie']), part: row['part'] as String),
    ];
  }

  Future<void> add(String list, Movie movie, List<String> parts) async {
    await client
        .from('marks')
        .upsert(
          [
            for (final part in parts)
              {
                'list': list,
                'media_type': movie.mediaType,
                'media_id': movie.id,
                'part': part,
                'movie': movie.toJson(),
              },
          ],
          onConflict: 'user_id,list,media_type,media_id,part',
          ignoreDuplicates: true,
        );
  }

  Future<void> remove(String list, Movie movie, List<String> parts) async {
    final base = client
        .from('marks')
        .delete()
        .eq('list', list)
        .eq('media_type', movie.mediaType)
        .eq('media_id', movie.id);
    final query = parts.length == 1
        ? base.eq('part', parts.single)
        : base.inFilter('part', parts);
    await query;
  }
}

final marksRepositoryProvider = Provider<MarksRepository>(
  (ref) => MarksRepository(Supabase.instance.client),
);

final userIdProvider = StreamProvider<String?>((ref) {
  return Supabase.instance.client.auth.onAuthStateChange.map(
    (event) => event.session?.user.id,
  );
});
