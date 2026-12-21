import 'package:flutter/material.dart';

import '../models/chat_message.dart';
import '../models/chat_user.dart';
import '../theme/chat_theme.dart';
import 'chat_avatar.dart';
import 'chat_bubble.dart';
import 'chat_input_bar.dart';
import 'date_separator.dart';
import 'typing_indicator.dart';

/// Full chat screen: header, message list with date separators,
/// swipe-to-reply, typing indicator and input bar.
///
/// On wide (web/desktop) screens the content is constrained to a
/// single mobile-width page (max 480) centred on screen, instead of
/// stretching edge to edge.
class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.user,
    required this.currentUserId,
    required this.messages,
    required this.theme,
    this.onSend,
    this.isTyping = false,
  });

  final ChatUser user;
  final String currentUserId;
  final List<ChatMessage> messages;
  final ChatTheme theme;
  final void Function(String text, ChatMessage? replyTo)? onSend;
  final bool isTyping;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  ChatMessage? _replyTo;

  final ScrollController _scrollController = ScrollController();
  final FocusNode _inputFocusNode = FocusNode();

  /// Set when the current user sends, so the next message-list update
  /// scrolls to the bottom even if they had scrolled up to read old
  /// messages.
  bool _scrollOnNextUpdate = false;

  /// How close (in logical pixels) to the bottom counts as "near the
  /// bottom" for auto-scrolling on incoming messages. The list is
  /// reversed, so the bottom is scroll offset 0.
  static const double _nearBottomThreshold = 160;

  bool get _isNearBottom =>
      !_scrollController.hasClients ||
      _scrollController.position.pixels <= _nearBottomThreshold;

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  void didUpdateWidget(ChatScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldCount = oldWidget.messages.length;
    final newCount = widget.messages.length;
    // Only react to messages appended at the end (newest). Prepending
    // older history for pagination leaves the last message unchanged
    // and must not move the viewport.
    final appendedNewest = newCount > oldCount &&
        (oldCount == 0 ||
            widget.messages.last.id != oldWidget.messages.last.id);
    if (appendedNewest) {
      // Capture position before the new item is laid out.
      final wasNearBottom = _isNearBottom;
      final newMessages = widget.messages.sublist(oldCount);
      final sentByMe =
          newMessages.any((m) => m.isMine(widget.currentUserId));
      if (_scrollOnNextUpdate || sentByMe || wasNearBottom) {
        _scrollToBottom();
      }
      // If the user is scrolled up reading history and the message is
      // not theirs, leave the viewport where it is.
      _scrollOnNextUpdate = false;
    } else if (widget.isTyping && !oldWidget.isTyping && _isNearBottom) {
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final position = _scrollController.position;
      if (position.pixels <= 0) return; // Already at the bottom.
      _scrollController.animateTo(
        0, // Reversed list: offset 0 is the bottom (newest message).
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _inputFocusNode.dispose();
    super.dispose();
  }

  void _startReply(ChatMessage message) {
    setState(() => _replyTo = message);
    // Move keyboard/cursor into the input once the reply preview
    // is in the tree (post-frame, works on web and mobile).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _inputFocusNode.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final messages = widget.messages;
    final statusText = widget.isTyping
        ? 'typing…'
        : (widget.user.isOnline ? 'online' : 'offline');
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
              backgroundColor: theme.backgroundColor,
              appBar: AppBar(
                backgroundColor: theme.headerColor,
                foregroundColor: theme.headerTextColor,
                elevation: 0,
                scrolledUnderElevation: 0,
                titleSpacing: 0,
                toolbarHeight: 66,
                shape: Border(
                  bottom: BorderSide(
                    color: theme.isDark
                        ? Colors.white.withValues(alpha: 0.06)
                        : Colors.black.withValues(alpha: 0.06),
                    width: 0.7,
                  ),
                ),
                title: Row(
                  children: [
                    ChatAvatar(
                      user: widget.user,
                      theme: theme,
                      size: 42,
                      showOnlineDot: false,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.user.name,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textStyle(context, 
                              color: theme.headerTextColor,
                              fontSize: 16.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.2,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            statusText,
                            style: theme.textStyle(context, 
                              color: widget.isTyping
                                  ? theme.accentColor
                                  : theme.headerSubTextColor,
                              fontSize: 12.5,
                              fontWeight: widget.isTyping
                                  ? FontWeight.w500
                                  : FontWeight.w400,
                              height: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              body: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      theme.backgroundColor,
                      Color.lerp(theme.backgroundColor,
                          theme.isDark ? Colors.black : Colors.white, 0.18)!,
                    ],
                  ),
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        controller: _scrollController,
                        reverse: true,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        itemCount:
                            messages.length + (widget.isTyping ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (widget.isTyping && index == 0) {
                            return TypingIndicator(theme: theme);
                          }
                          final i = messages.length -
                              1 -
                              (index - (widget.isTyping ? 1 : 0));
                          final message = messages[i];
                          final showDate = i == 0 ||
                              !_sameDay(messages[i - 1].createdAt,
                                  message.createdAt);
                          return Column(
                            children: [
                              if (showDate)
                                DateSeparator(
                                    date: message.createdAt, theme: theme),
                              _SwipeToReply(
                                key: ValueKey(message.id),
                                theme: theme,
                                onReply: () => _startReply(message),
                                child: ChatBubble(
                                  message: message,
                                  isMe: message
                                      .isMine(widget.currentUserId),
                                  theme: theme,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    ChatInputBar(
                      theme: theme,
                      focusNode: _inputFocusNode,
                      replyToText: _replyTo?.previewLabel,
                      replyToIcon: switch (_replyTo?.type) {
                        ChatMessageType.voice => Icons.mic_rounded,
                        ChatMessageType.file =>
                          Icons.insert_drive_file_rounded,
                        ChatMessageType.image => Icons.image_rounded,
                        _ => null,
                      },
                      onCancelReply: () =>
                          setState(() => _replyTo = null),
                      onSend: (text) {
                        // Always land on the newest message after
                        // sending, even if scrolled up reading history.
                        _scrollOnNextUpdate = true;
                        widget.onSend?.call(text, _replyTo);
                        setState(() => _replyTo = null);
                        // Covers parents that add the message
                        // synchronously in onSend (e.g. the example).
                        _scrollToBottom();
                      },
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


/// WhatsApp-style swipe-to-reply.
///
/// Custom drag (not [Dismissible], whose background/child compositing
/// left a ghost copy of the bubble while swiping): the single bubble
/// translates with the finger, a reply icon fades/scales in behind it,
/// and on release it springs back. Crossing [_threshold] triggers
/// [onReply]. Drags towards the inline-end, so it flips in RTL.
class _SwipeToReply extends StatefulWidget {
  const _SwipeToReply({
    super.key,
    required this.theme,
    required this.onReply,
    required this.child,
  });

  final ChatTheme theme;
  final VoidCallback onReply;
  final Widget child;

  @override
  State<_SwipeToReply> createState() => _SwipeToReplyState();
}

class _SwipeToReplyState extends State<_SwipeToReply>
    with SingleTickerProviderStateMixin {
  static const double _threshold = 56;
  static const double _maxDrag = 88;

  late final AnimationController _controller;
  bool _triggered = false;

  double get _offset => _controller.value;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
      lowerBound: 0,
      upperBound: _maxDrag,
    )..addListener(() {
        if (mounted) setState(() {});
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDragUpdate(DragUpdateDetails details, double sign) {
    _controller.stop();
    var next = _offset + details.delta.dx * sign;
    // Resistance past the trigger point, like WhatsApp.
    if (next > _threshold) {
      next = _threshold + (next - _threshold) * 0.45;
    }
    _controller.value = next.clamp(0, _maxDrag);
  }

  void _springBack({bool cancelled = false}) {
    if (!cancelled && !_triggered && _offset >= _threshold) {
      _triggered = true;
      widget.onReply();
    }
    _triggered = false;
    _controller.animateTo(
      0,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutBack,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final sign = isRtl ? -1.0 : 1.0;
    final progress = (_offset / _threshold).clamp(0.0, 1.0);
    final theme = widget.theme;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragUpdate: (d) => _onDragUpdate(d, sign),
      onHorizontalDragEnd: (_) => _springBack(),
      onHorizontalDragCancel: () => _springBack(cancelled: true),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // Reply icon revealed behind the bubble as it moves.
          PositionedDirectional(
            start: 14,
            child: Opacity(
              opacity: progress,
              child: Transform.scale(
                scale: 0.55 + 0.45 * progress,
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: theme.accentColor
                        .withValues(alpha: 0.16 * progress + 0.02),
                  ),
                  child: Icon(
                    Icons.reply_rounded,
                    size: 19,
                    color: theme.accentColor,
                  ),
                ),
              ),
            ),
          ),
          // The one and only bubble, translated with the drag.
          Transform.translate(
            offset: Offset(sign * _offset, 0),
            child: widget.child,
          ),
        ],
      ),
    );
  }
}
