import 'package:flutter/material.dart';

import '../models/chat_user.dart';
import '../theme/chat_theme.dart';
import 'chat_list_tile.dart';

/// Full chat list screen with a WhatsApp-standard search field.
///
/// On wide (web/desktop) screens the content is constrained to a
/// single mobile-width page (max 480) centred on screen, instead of
/// stretching edge to edge.
class ChatListScreen extends StatefulWidget {
  const ChatListScreen({
    super.key,
    required this.users,
    required this.theme,
    this.title = 'Chats',
    this.onUserTap,
  });

  final List<ChatUser> users;
  final ChatTheme theme;
  final String title;
  final void Function(ChatUser user)? onUserTap;

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final filtered = widget.users
        .where((u) =>
            u.name.toLowerCase().contains(_query.toLowerCase()) ||
            (u.lastMessage ?? '')
                .toLowerCase()
                .contains(_query.toLowerCase()))
        .toList();

    return ColoredBox(
      color: theme.pageBackdropColor,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: DecoratedBox(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 32,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Scaffold(
              backgroundColor: theme.surfaceColor,
              appBar: AppBar(
                backgroundColor: theme.surfaceColor,
                foregroundColor: theme.onSurfaceColor,
                elevation: 0,
                scrolledUnderElevation: 0.5,
                shadowColor: theme.shadowColor,
                centerTitle: false,
                titleSpacing: 20,
                toolbarHeight: 64,
                title: Text(
                  widget.title,
                  style: theme.textStyle(context, 
                    color: theme.style == ChatStyle.whatsapp &&
                            !theme.isDark
                        ? theme.accentColor
                        : theme.onSurfaceColor,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                  ),
                ),
              ),
              body: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 14),
                    child: SizedBox(
                      height: 44,
                      child: TextField(
                        onChanged: (v) => setState(() => _query = v),
                        textAlignVertical: TextAlignVertical.center,
                        cursorColor: theme.accentColor,
                        style: theme.textStyle(context, 
                          color: theme.onSurfaceColor,
                          fontSize: 15.5,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Search',
                          hintStyle: theme.textStyle(context, 
                            color: theme.secondaryTextColor,
                            fontSize: 15.5,
                          ),
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            size: 21,
                            color: theme.secondaryTextColor,
                          ),
                          prefixIconConstraints: const BoxConstraints(
                            minWidth: 46,
                            minHeight: 44,
                          ),
                          filled: true,
                          fillColor: theme.searchFillColor,
                          isDense: true,
                          contentPadding:
                              const EdgeInsetsDirectional.only(end: 16),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(22),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(22),
                            borderSide: BorderSide(
                              color: theme.dividerColor
                                  .withValues(alpha: 0.6),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(22),
                            borderSide: BorderSide(
                              color: theme.accentColor
                                  .withValues(alpha: 0.55),
                              width: 1.4,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: filtered.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.chat_bubble_outline_rounded,
                                  size: 44,
                                  color: theme.secondaryTextColor
                                      .withValues(alpha: 0.5),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'No chats',
                                  style: theme.textStyle(context, 
                                    color: theme.secondaryTextColor,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.only(bottom: 12),
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) => Divider(
                              height: 1,
                              thickness: 0.6,
                              indent: 84,
                              endIndent: 16,
                              color: theme.dividerColor,
                            ),
                            itemBuilder: (context, i) => ChatListTile(
                              user: filtered[i],
                              theme: theme,
                              onTap: () =>
                                  widget.onUserTap?.call(filtered[i]),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
