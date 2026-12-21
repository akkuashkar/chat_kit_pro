import 'package:flutter/material.dart';

import '../theme/chat_theme.dart';

/// Animated three-dot typing bubble.
class TypingIndicator extends StatefulWidget {
  const TypingIndicator({super.key, required this.theme});

  final ChatTheme theme;

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1100))
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final r = theme.bubbleRadius;
    return Align(
      alignment: isRtl ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
        decoration: BoxDecoration(
          color: theme.otherBubbleColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(r),
            topRight: Radius.circular(r),
            bottomLeft: Radius.circular(isRtl ? r : 4),
            bottomRight: Radius.circular(isRtl ? 4 : r),
          ),
          boxShadow: [
            BoxShadow(
              color: theme.shadowColor,
              blurRadius: 5,
              offset: const Offset(0, 1.5),
            ),
          ],
        ),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(3, (i) {
                final phase = (_controller.value + i * 0.18) % 1.0;
                final wave = 1 - (phase - 0.5).abs() * 2;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2.5),
                  child: Transform.translate(
                    offset: Offset(0, -2.5 * wave.clamp(0.0, 1.0)),
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: theme.secondaryTextColor
                            .withValues(alpha: 0.45 + 0.45 * wave),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                );
              }),
            );
          },
        ),
      ),
    );
  }
}
