// ─── הודעה קטנה בתחתית המסך ──────────────────────────────────────────────────
// קפסולה שמופיעה לשתי שניות אחרי כל סימון, או כשהשמירה נכשלה.

import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../l10n/app_localizations.dart';
import '../providers/notice_provider.dart';
import '../theme/app_theme.dart';
import 'mark_icon.dart';

/// מאזינה להודעות ומציגה את האחרונה. יושבת בשכבה מעל כל האפליקציה.
class NoticeCapsule extends ConsumerStatefulWidget {
  const NoticeCapsule({super.key});

  @override
  ConsumerState<NoticeCapsule> createState() => _NoticeCapsuleState();
}

class _NoticeCapsuleState extends ConsumerState<NoticeCapsule> {
  Notice? notice;
  bool isVisible = false;
  Timer? timer;

  void show(Notice newNotice) {
    // הודעה חדשה מתחילה את הספירה מחדש.
    timer?.cancel();
    setState(() {
      notice = newNotice;
      isVisible = true;
    });
    timer = Timer(
      const Duration(seconds: 2),
      () => setState(() => isVisible = false),
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  String textOf(Notice notice, AppLocalizations l10n) {
    final list = switch (notice.listName) {
      'favorites' => l10n.favorites,
      'watched' => l10n.watched,
      _ => l10n.watchlist,
    };
    return switch (notice.kind) {
      NoticeKind.saved => l10n.savedTo(list),
      NoticeKind.removed => l10n.removedFrom(list),
      NoticeKind.offline => l10n.offline,
      NoticeKind.failed => l10n.notSaved,
    };
  }

  /// הסמל של הרשימה שהשתנתה, או סמל אדום כשהשמירה נכשלה.
  Widget signOf(Notice notice) {
    final mark = switch (notice.listName) {
      'favorites' => MarkKind.favorite,
      'watched' => MarkKind.watched,
      _ => MarkKind.watchlist,
    };
    return switch (notice.kind) {
      NoticeKind.saved => MarkIcon(mark, isOn: true),
      NoticeKind.removed => MarkIcon.removed(mark),
      NoticeKind.offline => const Icon(Icons.wifi_off, color: AppColors.error),
      NoticeKind.failed => const Icon(Icons.cancel, color: AppColors.error),
    };
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(noticeProvider, (previous, next) {
      if (next != null) show(next);
    });
    final notice = this.notice;
    if (notice == null) return const SizedBox.shrink();
    final screen = MediaQuery.of(context);
    final navBar = kBottomNavigationBarHeight + screen.padding.bottom;
    // מעל תפריט הניווט, או מעל המקלדת אם היא פתוחה.
    return Positioned(
      left: AppSpacing.lg,
      right: AppSpacing.lg,
      bottom: max(navBar, screen.viewInsets.bottom) + AppSpacing.md,
      // לחיצות עוברות דרך הקפסולה למה שמתחתיה.
      child: IgnorePointer(
        child: AnimatedOpacity(
          opacity: isVisible ? 1 : 0,
          duration: const Duration(milliseconds: 200),
          child: Center(
            child: Material(
              color: AppColors.surfaceHigh,
              elevation: 8,
              shape: const StadiumBorder(
                side: BorderSide(color: Color(0xFF454545)),
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(10, 10, 22, 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconTheme(
                      data: const IconThemeData(size: AppSizes.iconLg),
                      child: signOf(notice),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Flexible(
                      child: Text(
                        textOf(notice, AppLocalizations.of(context)!),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
