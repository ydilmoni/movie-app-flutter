// ─── פרטי המשתמש המחובר ──────────────────────────────────────────────────────

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/marks_repository.dart';

typedef Profile = ({String name, String email, String? photoUrl});

/// ריק כשאין משתמש מחובר.
final profileProvider = Provider<Profile?>((ref) {
  // בכניסה או ביציאה של משתמש הפרטים נבנים מחדש.
  ref.watch(userIdProvider);
  final user = Supabase.instance.client.auth.currentUser;
  if (user == null) return null;
  final email = user.email ?? '';
  // מה שגוגל שלח בהתחברות. בכניסה עם מייל וסיסמה אין כאן שם ותמונה,
  // ולכן השם הוא מה שלפני הכרוכית במייל.
  final google = user.userMetadata ?? {};
  return (
    name: google['full_name'] ?? email.split('@').first,
    email: email,
    photoUrl: google['avatar_url'],
  );
});