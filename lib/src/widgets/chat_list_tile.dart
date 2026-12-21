import 'package:flutter/material.dart';

import '../models/chat_user.dart';
import '../theme/chat_theme.dart';
import 'chat_avatar.dart';

String _timeLabel(DateTime? t) {
  if (t == null) return '';
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(t.year, t.month, t.day);
  final diff = today.difference(day).inDays;
  if (diff == 0) {
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m ${t.hour < 12 ? 'AM' : 'PM'}';
  }
  if (diff == 1) return 'Yesterday';
  return '${t.day}/${t.month}/${t.year}';
}

/// One row in the chat list: gradient avatar with online dot, name,
/// last message, time and a polished unread badge.
class ChatListTile extends StatelessWidget {
  const ChatListTile({
    super.key,
    required this.user,
    required this.theme,
    this.onTap,
  });

  final ChatUser user;
  final ChatTheme theme;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final unread = user.unreadCount > 0;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        splashColor: theme.accentColor.withValues(alpha: 0.06),
        highlightColor: theme.accentColor.withValues(alpha: 0.04),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              ChatAvatar(user: user, theme: theme, size: 54),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            user.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textStyle(context, 
                              color: theme.onSurfaceColor,
                              fontSize: 16.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.2,
                              height: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _timeLabel(user.lastMessageTime),
                          style: theme.textStyle(context, 
                            fontSize: 12,
                            fontWeight:
                                unread ? FontWeight.w600 : FontWeight.w400,
                            color: unread
                                ? theme.accentColor
                                : theme.secondaryTextColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            user.isTyping
                                ? 'typing…'
                                : (user.lastMessage ?? ''),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textStyle(context, 
                              fontSize: 14,
                              height: 1.25,
                              fontWeight:
                                  unread ? FontWeight.w500 : FontWeight.w400,
                              color: user.isTyping
                                  ? theme.accentColor
                                  : unread
                                      ? theme.onSurfaceColor
                                          .withValues(alpha: 0.85)
                                      : theme.secondaryTextColor,
                            ),
                          ),
                        ),
                        if (unread) ...[
                          const SizedBox(width: 8),
                          Container(
                            constraints: const BoxConstraints(minWidth: 20),
                            height: 20,
                            padding:
                                const EdgeInsets.symmetric(horizontal: 6),
                            decoration: BoxDecoration(
                              color: theme.accentColor,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: [
                                BoxShadow(
                                  color: theme.accentColor
                                      .withValues(alpha: 0.4),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              user.unreadCount > 99
                                  ? '99+'
                                  : '${user.unreadCount}',
                              style: theme.textStyle(context, 
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                height: 1,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
