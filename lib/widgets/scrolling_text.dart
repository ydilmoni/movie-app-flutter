// ─── שם ארוך שזז ─────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';

/// שורה אחת של טקסט. אם היא לא נכנסת, היא זזה לאט כדי להציג את ההמשך,
/// וקופצת חזרה להתחלה.
class ScrollingText extends StatefulWidget {
  final String text;
  final TextStyle? style;

  const ScrollingText(this.text, {super.key, this.style});

  @override
  State<ScrollingText> createState() => _ScrollingTextState();
}

class _ScrollingTextState extends State<ScrollingText> {
  final _controller = ScrollController();
  static const pause = Duration(seconds: 2);
  static const pixelsPerSecond = 40;

  @override
  void initState() {
    super.initState();
    _loop();
  }

  /// חוזרת על עצמה כל עוד הרכיב על המסך. אחרי כל המתנה בודקים שהוא עוד שם.
  Future<void> _loop() async {
    while (mounted) {
      await Future.delayed(pause);
      if (!mounted || !_controller.hasClients) return;
      final distance = _controller.position.maxScrollExtent;
      if (distance == 0) return; // הטקסט נכנס, אין מה להזיז
      await _controller.animateTo(
        distance,
        duration: Duration(milliseconds: (distance / pixelsPerSecond * 1000).round()),
        curve: Curves.linear,
      );
      await Future.delayed(pause);
      if (!mounted) return;
      _controller.jumpTo(0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: _controller,
      scrollDirection: Axis.horizontal,
      // רק הלולאה מזיזה את הטקסט, לא האצבע.
      physics: const NeverScrollableScrollPhysics(),
      child: Text(widget.text, style: widget.style, maxLines: 1),
    );
  }
}
