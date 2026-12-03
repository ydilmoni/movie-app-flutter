import 'package:flutter/material.dart';

/// One line of text. If it is too long to fit, it slides every few
/// seconds to show the rest, then jumps back.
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

  Future<void> _loop() async {
    while (mounted) {
      await Future.delayed(pause);
      if (!mounted || !_controller.hasClients) return;
      final distance = _controller.position.maxScrollExtent;
      if (distance == 0) return; // the text fits, nothing to do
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
      physics: const NeverScrollableScrollPhysics(),
      child: Text(widget.text, style: widget.style, maxLines: 1),
    );
  }
}
