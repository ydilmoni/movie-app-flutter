// ─── טקסט ארוך עם כפתור "עוד" ────────────────────────────────────────────────

import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

/// מציג כמה שורות ראשונות. הכפתור מופיע רק אם הטקסט באמת לא נכנס בהן.
class ExpandableText extends StatefulWidget {
  final String text;
  final int maxLines;

  const ExpandableText({super.key, required this.text, this.maxLines = 4});

  @override
  State<ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<ExpandableText> {
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, constraints) {
        // מודדים את הטקסט ברוחב הקיים בלי לצייר אותו, כדי לדעת אם הוא חורג.
        final painter = TextPainter(
          text: TextSpan(text: widget.text, style: DefaultTextStyle.of(context).style),
          maxLines: widget.maxLines,
          textDirection: Directionality.of(context),
        )..layout(maxWidth: constraints.maxWidth);
        final isLong = painter.didExceedMaxLines;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.text,
              maxLines: isExpanded ? null : widget.maxLines,
              overflow: isExpanded ? null : TextOverflow.ellipsis,
            ),
            if (isLong)
              TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                onPressed: () => setState(() => isExpanded = !isExpanded),
                child: Text(isExpanded ? l10n.less : l10n.more),
              ),
          ],
        );
      },
    );
  }
}