import 'package:flutter/material.dart';

import '../models/chat_user.dart';
import '../theme/chat_theme.dart';

/// Premium contact avatar: photo when available, otherwise a rich
/// deterministic gradient with initials. Optional online dot with a
/// surface-coloured ring so it sits cleanly over any background.
class ChatAvatar extends StatelessWidget {
  const ChatAvatar({
    super.key,
    required this.user,
    required this.theme,
    this.size = 54,
    this.showOnlineDot = true,
  });

  final ChatUser user;
  final ChatTheme theme;
  final double size;
  final bool showOnlineDot;

  @override
  Widget build(BuildContext context) {
    final gradient = theme.avatarGradient(user.id + user.name);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: user.avatarUrl == null
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: gradient,
                  )
                : null,
            image: user.avatarUrl != null
                ? DecorationImage(
                    image: NetworkImage(user.avatarUrl!),
                    fit: BoxFit.cover,
                  )
                : null,
            boxShadow: [
              BoxShadow(
                color: gradient.last.withValues(alpha: 0.35),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: user.avatarUrl == null
              ? Text(
                  user.initials,
                  style: theme.textStyle(context, 
                    color: Colors.white,
                    fontSize: size * 0.36,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                  ),
                )
              : null,
        ),
        if (showOnlineDot && user.isOnline)
          PositionedDirectional(
            end: 1,
            bottom: 1,
            child: Container(
              width: size * 0.26,
              height: size * 0.26,
              decoration: BoxDecoration(
                color: const Color(0xFF25D366),
                shape: BoxShape.circle,
                border: Border.all(color: theme.surfaceColor, width: 2.5),
              ),
            ),
          ),
      ],
    );
  }
}
