// ─── כניסה לחשבון ────────────────────────────────────────────────────────────
// השומר שמחליט מי רואה את האפליקציה, ומסך הכניסה עצמו.

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../l10n/app_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';

/// עוטף את האפליקציה כולה. אין משתמש מחובר: מוצג מסך הכניסה במקומה.
class AuthGate extends StatelessWidget {
  final Widget child;

  const AuthGate({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final auth = Supabase.instance.client.auth;
    // מאזין לכניסות וליציאות, ולכן המעבר בין המסכים קורה לבד.
    return StreamBuilder<AuthState>(
      stream: auth.onAuthStateChange,
      builder: (context, snapshot) {
        if (auth.currentSession == null) return const LoginScreen();
        return child;
      },
    );
  }
}

/// כניסה עם מייל וסיסמה, יצירת חשבון, או כניסה עם גוגל.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // מחזיקים את הטקסט שהמשתמש מקליד בשני השדות.
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool isLoading = false;

  @override
  void dispose() {
    // משחררים אותם מהזיכרון כשהמסך נסגר.
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  /// משמשת את שני הכפתורים, כניסה ויצירת חשבון. ההבדל הוא רק בפנייה לשרת.
  /// אחרי הצלחה לא צריך לעבור מסך, כי השומר שלמעלה עושה את זה.
  Future<void> _submit({required bool isSignUp}) async {
    setState(() => isLoading = true);
    final auth = Supabase.instance.client.auth;
    final email = emailController.text.trim();
    final password = passwordController.text;
    try {
      if (isSignUp) {
        await auth.signUp(email: email, password: password);
      } else {
        await auth.signInWithPassword(email: email, password: password);
      }
    } on AuthException catch (e) {
      // ייתכן שהמסך נסגר בזמן ההמתנה, ואז אסור לגעת בו.
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      // רץ גם בהצלחה וגם בכישלון, כדי שהכפתורים תמיד יחזרו.
      if (mounted) setState(() => isLoading = false);
    }
  }
  /// פותחת את דף הכניסה של גוגל. משם חוזרים לאפליקציה כשכבר מחוברים.
  Future<void> _signInWithGoogle() async {
    try {
      await Supabase.instance.client.auth.signInWithOAuth(
        OAuthProvider.google,
        // לאן לחזור: בדפדפן לכתובת הנוכחית, ובטלפון לכתובת מיוחדת שפותחת את האפליקציה.
        // שתי הכתובות חייבות להיות מאושרות מראש בהגדרות השרת.
        redirectTo: kIsWeb
            ? Uri.base.origin
            : 'io.supabase.movieapp://login-callback',
      );
    } on AuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          // שלא יימתח לכל הרוחב במסך מחשב.
          constraints: const BoxConstraints(maxWidth: 360),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(labelText: l10n.email),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: InputDecoration(labelText: l10n.password),
                ),
                const SizedBox(height: AppSpacing.xl),
                // בזמן ההמתנה הכפתורים מוחלפים בעיגול טעינה, כדי שלא ילחצו פעמיים.
                if (isLoading)
                  const CircularProgressIndicator()
                else ...[
                  FilledButton(
                    onPressed: () => _submit(isSignUp: false),
                    child: Text(l10n.signIn),
                  ),
                  TextButton(
                    onPressed: () => _submit(isSignUp: true),
                    child: Text(l10n.createAccount),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  OutlinedButton.icon(
                    onPressed: _signInWithGoogle,
                    icon: const Icon(Icons.login),
                    label: Text(l10n.signInWithGoogle),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}