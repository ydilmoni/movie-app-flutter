// ─── שמירת הסימונים בענן ─────────────────────────────────────────────────────
// המקום היחיד שקורא וכותב את הרשימות של המשתמש בשרת.
// כל הסימונים נמצאים בטבלה אחת. עמודה אחת אומרת לאיזו רשימה הסימון שייך,
// ועמודה אחרת אומרת איזה חלק סומן: עונה, פרק, או ריק כשסומן הכותר כולו.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/movie.dart';

/// מקבל את החיבור לשרת מבחוץ, כדי שאפשר יהיה להחליף אותו בבדיקות.
class MarksRepository {
  MarksRepository(this.client);
  final SupabaseClient client;

  /// כל הסימונים ברשימה אחת, מהישן לחדש.
  /// אין כאן סינון לפי משתמש, כי השרת עצמו מחזיר לכל אחד רק את השורות שלו.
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

  /// שומר סימון אחד או כמה בבקשה אחת, למשל את כל הפרקים של עונה.
  Future<void> add(String list, Movie movie, List<String> parts) async {
    await client
        .from('marks')
        // סימון שכבר קיים לא נשמר פעמיים ולא נחשב שגיאה.
        .upsert(
          [
            for (final part in parts)
              {
                'list': list,
                'media_type': movie.mediaType,
                'media_id': movie.id,
                'part': part,
                // שומרים גם את השם והפוסטר, כדי להציג את הרשימה בלי לפנות למאגר הסרטים.
                'movie': movie.toJson(),
              },
          ],
          onConflict: 'user_id,list,media_type,media_id,part',
          ignoreDuplicates: true,
        );
  }

  /// מוחק סימון אחד או כמה. כל התנאים יחד מוודאים שנמחק רק מה שביקשנו.
  Future<void> remove(String list, Movie movie, List<String> parts) async {
    final base = client
        .from('marks')
        .delete()
        .eq('list', list)
        .eq('media_type', movie.mediaType)
        .eq('media_id', movie.id);
    // חלק אחד: השוואה רגילה. כמה חלקים: כל מי שנמצא ברשימה.
    final query = parts.length == 1
        ? base.eq('part', parts.single)
        : base.inFilter('part', parts);
    await query;
  }
}

/// ספקי הרשימות מקבלים מכאן את השמירה בענן.
final marksRepositoryProvider = Provider<MarksRepository>(
  (ref) => MarksRepository(Supabase.instance.client),
);

/// המשתמש המחובר עכשיו, או ריק. מתעדכן לבד בכניסה וביציאה.
final userIdProvider = StreamProvider<String?>((ref) {
  return Supabase.instance.client.auth.onAuthStateChange.map(
    (event) => event.session?.user.id,
  );
});
