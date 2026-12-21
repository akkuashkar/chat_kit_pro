import 'package:flutter/material.dart';

import '../theme/chat_theme.dart';

/// "Today" / "Yesterday" / date pill between message groups.
class DateSeparator extends StatelessWidget {
  const DateSeparator({super.key, required this.date, required this.theme});

  final DateTime date;
  final ChatTheme theme;

  String get label {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 12),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
        decoration: BoxDecoration(
          color: theme.isDark
              ? const Color(0xFF182229)
              : Colors.white.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(9),
          boxShadow: [
            BoxShadow(
              color: theme.shadowColor,
              blurRadius: 5,
              offset: const Offset(0, 1.5),
            ),
          ],
        ),
        child: Text(
          label,
          style: theme.textStyle(context, 
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
            color: theme.secondaryTextColor,
          ),
        ),
      ),
    );
  }
}
